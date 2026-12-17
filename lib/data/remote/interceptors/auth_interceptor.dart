
import 'package:dio/dio.dart';

import '../../storage/auth_storage.dart';
import '../api_endpoints.dart';

/// Authentication interceptor responsible for managing
/// JWT authentication across all HTTP requests.
///
/// Responsibilities:
///
/// 1. Attach the access token to outgoing requests.
/// 2. Detect expired access tokens (401 Unauthorized).
/// 3. Request new tokens using the refresh token.
/// 4. Save new tokens in secure storage.
/// 5. Retry the original failed request.
/// 6. Prevent multiple simultaneous refresh requests.
/// 7. Prevent infinite refresh/retry loops.
/// 8. Notify the application when the session expires.
///
/// This interceptor centralizes authentication logic
/// so repositories and ViewModels do not need to
/// manage JWT tokens manually.
class AuthInterceptor extends Interceptor {

  /// Main Dio instance used for normal API requests.
  ///
  /// Also used to retry the original request after
  /// successfully refreshing the access token.
  final Dio dio;

  /// Independent Dio instance used exclusively
  /// for refreshing authentication tokens.
  ///
  /// It must NOT contain this AuthInterceptor.
  ///
  /// Otherwise, if the refresh endpoint returns 401,
  /// the interceptor could attempt another refresh,
  /// creating an infinite loop.
  final Dio refreshDio;

  /// Callback executed when the session is no
  /// longer valid.
  ///
  /// Usually connected to AuthViewModel.sessionExpired().
  ///
  /// Responsibilities of the callback:
  /// - Delete saved tokens.
  /// - Update authentication state.
  /// - Return the user to the login screen.
  ///
  /// This callback keeps the interceptor independent
  /// of UI, navigation and BuildContext.
  final Future<void> Function() onSessionExpired;

  /// Holds the currently running refresh operation.
  ///
  /// If multiple requests receive 401 simultaneously,
  /// they share this Future instead of creating
  /// multiple refresh requests.
  ///
  /// This technique is called Single-Flight.
  ///
  /// null     = No refresh operation is running.
  /// Future   = A refresh operation is in progress.
  Future<String?>? _refreshFuture;

  /// Identifies the current authentication session.
  ///
  /// Incremented whenever the user logs in or logs out.
  ///
  /// Example:
  ///
  /// Session 0: Initial application session.
  /// Session 1: User logs in.
  /// Session 2: User logs out.
  /// Session 3: Another user logs in.
  ///
  /// Prevents outdated asynchronous operations from
  /// continuing after the authentication session changes.
  int _sessionVersion = 0;

  /// Constructor injection.
  ///
  /// All required dependencies are supplied externally.
  AuthInterceptor({
    required this.dio,
    required this.refreshDio,
    required this.onSessionExpired,
  });

  /// Invalidates the current authentication session.
  ///
  /// Called during login and logout.
  ///
  /// Incrementing the session version allows existing
  /// asynchronous operations to detect that they belong
  /// to an outdated session.
  ///
  /// Clearing _refreshFuture allows a new session to
  /// start its own refresh operation.
  ///
  /// Note:
  /// This does not physically cancel an existing
  /// HTTP request or secure storage operation.
  void invalidateSession() {

    _sessionVersion++;

    _refreshFuture = null;
  }

  /// Determines whether an endpoint should bypass
  /// the authentication interceptor's token handling.
  ///
  /// Login does not require an access token.
  ///
  /// Refresh uses the refresh token instead of the
  /// access token.
  bool isPublicAuthEndpoint(String path) {

    return path == ApiEndpoints.login ||
        path == ApiEndpoints.refresh;
  }

  // ==================================================
  // ON REQUEST
  // ==================================================

  /// Executed before an HTTP request is sent.
  ///
  /// Automatically retrieves the stored access token
  /// and attaches it to the Authorization header.
  ///
  /// Example:
  ///
  /// Authorization: Bearer eyJhbGciOiJIUzI1NiIs...
  ///
  /// This eliminates the need to manually attach
  /// authentication headers inside every repository.
  @override
  void onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {

    // Login and refresh endpoints do not require
    // automatic access token injection.

    if (isPublicAuthEndpoint(options.path)) {

      // Continue the original request without changes.
      handler.next(options);

      return;
    }

    try {

      // Capture the session version before starting
      // the asynchronous secure storage operation.

      final version = _sessionVersion;

      // Retrieve the access token from encrypted
      // local storage.

      final token = await AuthStorage.getAccessToken();

      // The user might have logged out while secure
      // storage was reading the token.
      //
      // If the session changed, cancel this request
      // instead of sending credentials belonging
      // to an outdated session.

      if (version != _sessionVersion) {

        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.cancel,
          ),
        );

        return;
      }

      // Store the session version inside request
      // metadata.
      //
      // RequestOptions.extra is local metadata used
      // by Dio interceptors.
      //
      // It is not sent as an HTTP header or body.

      options.extra["sessionVersion"] = version;

      // Attach the access token if one exists.

      if (token != null) {

        options.headers["Authorization"] =
        "Bearer $token";
      }

      // Continue the request through Dio's interceptor
      // pipeline and eventually send it to the server.

      handler.next(options);

    } catch (e) {

      // If secure storage fails, reject the request.
      //
      // This prevents silently continuing with an
      // unexpected authentication storage failure.

      handler.reject(
        DioException(
          requestOptions: options,
          error: e,
        ),
      );
    }
  }

  // ==================================================
  // ON ERROR
  // ==================================================

  /// Executed when Dio receives an HTTP error
  /// or encounters a network exception.
  ///
  /// For authentication, we are interested primarily
  /// in HTTP 401 Unauthorized.
  ///
  /// A 401 may indicate:
  /// - Expired access token.
  /// - Invalid access token.
  /// - Missing authentication credentials.
  ///
  /// When appropriate, the interceptor refreshes the
  /// tokens and retries the original request.
  @override
  void onError(
      DioException err,
      ErrorInterceptorHandler handler,
      ) async {

    // Retrieve the original failed request.
    //
    // Contains:
    // - URL
    // - HTTP method
    // - Headers
    // - Request body
    // - Query parameters
    // - Extra metadata

    final request = err.requestOptions;

    // Do not refresh when:
    //
    // 1. The HTTP status is not 401.
    // 2. The failed request is login or refresh.
    // 3. The request has already been retried.
    //
    // The third condition prevents infinite retry loops.

    if (err.response?.statusCode != 401 ||
        isPublicAuthEndpoint(request.path) ||
        request.extra["retried"] == true) {

      // Pass the error to the next interceptor or
      // return it to the original caller.

      handler.next(err);

      return;
    }

    // Retrieve the session version associated with
    // the original request.

    final version = request.extra["sessionVersion"];

    // Ignore errors from outdated authentication
    // sessions.
    //
    // For example, a request sent before logout
    // might receive its response after another
    // user has logged in.

    if (version != _sessionVersion) {

      handler.next(err);

      return;
    }

    try {

      // Read the latest access token from storage.
      //
      // Another concurrent request might have already
      // refreshed the token successfully.

      final currentToken =
      await AuthStorage.getAccessToken();

      // Verify that the session is still valid
      // after the asynchronous storage operation.

      if (version != _sessionVersion) {

        handler.next(err);

        return;
      }

      // Retrieve the Authorization header that was
      // used by the original failed request.

      final oldAuthorization =
      request.headers["Authorization"];

      // Variable that will contain the access token
      // used to retry the request.

      String? newAccessToken;

      // Compare the old access token with the latest
      // access token saved in secure storage.
      //
      // If they are different, another request may
      // have already completed the refresh operation.
      //
      // In that case, reuse the latest token instead
      // of unnecessarily calling the refresh API.

      if (currentToken != null &&
          oldAuthorization != null &&
          oldAuthorization != "Bearer $currentToken") {

        newAccessToken = currentToken;

      } else {

        // The token has not changed.
        //
        // Start a new refresh operation or wait for
        // an existing one to complete.

        newAccessToken = await refreshOnce();
      }

      // Do not retry when:
      //
      // 1. Refresh did not produce a valid token.
      // 2. The authentication session changed while
      //    waiting for the refresh operation.

      if (newAccessToken == null ||
          version != _sessionVersion) {

        handler.next(err);

        return;
      }

      // Mark this request as already retried.
      //
      // If the retried request returns another 401,
      // the interceptor will not refresh it again.
      //
      // This prevents infinite retry loops.

      request.extra["retried"] = true;

      // Replace the expired Authorization header
      // with the newly obtained access token.

      request.headers["Authorization"] =
      "Bearer $newAccessToken";

      // Retry the original request using its
      // existing RequestOptions.
      //
      // The original HTTP method, URL, query
      // parameters and request body are preserved.
      //
      // Note:
      // Streaming bodies and multipart uploads may
      // require reconstruction before retrying.

      final response = await dio.fetch(request);

      // Return the successful retry response to
      // the original caller.
      //
      // The repository receives a normal response
      // without needing to know that authentication
      // failed and was recovered automatically.

      handler.resolve(response);

    } on DioException catch (e) {

      // Forward any Dio exception produced during
      // token refresh or request retry.

      handler.next(e);

    } catch (e) {

      // Convert other unexpected exceptions into
      // DioException to keep error handling consistent.

      handler.next(
        DioException(
          requestOptions: request,
          error: e,
        ),
      );
    }
  }

  // ==================================================
  // SINGLE-FLIGHT REFRESH
  // ==================================================

  /// Ensures that only one refresh operation is
  /// running at a time within the current session.
  ///
  /// Example:
  ///
  /// Request A receives 401.
  /// Request B receives 401.
  /// Request C receives 401.
  ///
  /// Request A starts the refresh operation.
  /// Requests B and C wait for the same Future.
  ///
  /// Result: Only one refresh API call is made.
  ///
  /// This is particularly important when the backend
  /// rotates refresh tokens.
  Future<String?> refreshOnce() async {

    // Check whether another request has already
    // started refreshing the access token.

    final existing = _refreshFuture;

    if (existing != null) {

      // Reuse the existing refresh Future.
      //
      // No additional HTTP request is created.

      return existing;
    }

    // No refresh operation currently exists.
    //
    // Start a new operation associated with the
    // current authentication session.

    final future = refreshAccessToken(
      _sessionVersion,
    );

    // Store the Future so concurrent requests
    // can wait for the same operation.

    _refreshFuture = future;

    try {

      // Wait for the refresh operation to finish
      // and return the new access token.

      return await future;

    } finally {

      // The finally block executes whether the
      // refresh succeeds or fails.
      //
      // Clear the stored Future only if it still
      // represents this particular operation.
      //
      // A newer session might have already created
      // another refresh Future.

      if (identical(_refreshFuture, future)) {

        _refreshFuture = null;
      }
    }
  }

  // ==================================================
  // REFRESH ACCESS TOKEN
  // ==================================================

  /// Performs the actual token refresh HTTP request.
  ///
  /// Workflow:
  ///
  /// 1. Read the stored refresh token.
  /// 2. Verify the authentication session.
  /// 3. Call POST /auth/refresh.
  /// 4. Extract the new access and refresh tokens.
  /// 5. Save both tokens in secure storage.
  /// 6. Return the new access token.
  ///
  /// Returns null when the session is invalid or
  /// the refresh token has been rejected.
  ///
  /// Throws an exception for temporary network
  /// or server failures.
  Future<String?> refreshAccessToken(
      int version,
      ) async {

    try {

      // Retrieve the refresh token from encrypted
      // local storage.

      final refreshToken =
      await AuthStorage.getRefreshToken();

      // Stop if the user logged in or logged out
      // while reading the refresh token.

      if (version != _sessionVersion) {

        return null;
      }

      // Without a refresh token, the application
      // cannot recover the authentication session.

      if (refreshToken == null) {

        // Notify the application that the user
        // must authenticate again.

        await onSessionExpired();

        return null;
      }

      // Send the refresh request using the
      // independent Dio instance.
      //
      // This Dio instance does not contain
      // AuthInterceptor.
      //
      // Therefore, an authentication error from
      // /auth/refresh cannot recursively trigger
      // this interceptor.

      final response =
      await refreshDio.post<Map<String, dynamic>>(
        ApiEndpoints.refresh,

        data: {

          // Credential used to obtain new tokens.
          "refreshToken": refreshToken,

          // Requested access token lifetime.
          "expiresInMins": 30,
        },
      );

      // Extract the JSON response body.

      final data = response.data!;

      // Extract the newly generated access token.

      final accessToken =
      data["accessToken"] as String;

      // Extract the replacement refresh token.
      //
      // Some authentication systems implement
      // refresh-token rotation, meaning the old
      // refresh token may become invalid.

      final newRefreshToken =
      data["refreshToken"] as String;

      // The user may have logged out while the
      // refresh HTTP request was running.
      //
      // Do not intentionally save tokens belonging
      // to an outdated session.

      if (version != _sessionVersion) {

        return null;
      }

      // Persist both tokens in secure storage.
      //
      // Saving only the access token could cause
      // future refresh operations to fail if the
      // backend rotates refresh tokens.

      await AuthStorage.saveTokens(
        accessToken,
        newRefreshToken,
      );

      // Check the session again because saving
      // tokens is an asynchronous operation.
      //
      // This prevents returning the refreshed token
      // to an outdated session.
      //
      // Fully preventing concurrent storage writes
      // requires additional synchronization.

      if (version != _sessionVersion) {

        return null;
      }

      // Return the new access token.
      //
      // All requests waiting for refreshOnce()
      // receive the same result.

      return accessToken;

    } on DioException catch (e) {

      // Retrieve the HTTP status returned by
      // the refresh endpoint.

      final status = e.response?.statusCode;

      // Treat these status codes from the refresh
      // endpoint as rejection of the refresh session.
      //
      // 400: Invalid refresh request.
      // 401: Unauthorized.
      // 403: Forbidden.
      //
      // The exact interpretation should follow
      // the backend's authentication contract.

      if ([400, 401, 403].contains(status)) {

        // Only expire the session if this refresh
        // operation still belongs to the current user.

        if (version == _sessionVersion) {

          // Delete tokens and notify AuthViewModel.
          //
          // AuthGate will then display LoginScreen.

          await onSessionExpired();
        }

        return null;
      }

      // Other failures may be temporary:
      //
      // - Internet connection lost.
      // - Connection timeout.
      // - HTTP 500 Internal Server Error.
      // - HTTP 503 Service Unavailable.
      //
      // Do not automatically delete authentication
      // tokens because of temporary failures.
      //
      // Propagate the exception to the caller
      // for normal error handling.

      rethrow;
    }
  }
}
