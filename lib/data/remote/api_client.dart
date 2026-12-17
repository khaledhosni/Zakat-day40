
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_endpoints.dart';
import 'interceptors/auth_interceptor.dart';

class ApiClient {

  ApiClient._();

  static final ApiClient instance = ApiClient._();

  late final Dio dio;

  late final Dio refreshDio;

  late final AuthInterceptor authInterceptor;

  bool _initialized = false;

  BaseOptions createOptions() {

    return BaseOptions(

      baseUrl: ApiEndpoints.baseUrl,

      connectTimeout: const Duration(seconds: 15),

      receiveTimeout: const Duration(seconds: 15),

      sendTimeout: const Duration(seconds: 15),

      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
    );
  }

  void initialize({
    required Future<void> Function() onSessionExpired,
  }) {

    if (_initialized) return;

    dio = Dio(createOptions());

    refreshDio = Dio(createOptions());

    authInterceptor = AuthInterceptor(
      dio: dio,
      refreshDio: refreshDio,
      onSessionExpired: onSessionExpired,
    );

    dio.interceptors.add(authInterceptor);

    if (kDebugMode) {

      // Do not log authentication headers or tokens.

      dio.interceptors.add(
        LogInterceptor(
          request: false,
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
          error: false,
        ),
      );
    }

    _initialized = true;
  }

  // GET

  Future<Response<T>> get<T>(
      String path, {
        Map<String, dynamic>? queryParameters,
        CancelToken? cancelToken,
      }) {

    return dio.get<T>(
      path,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    );
  }

  // POST

  Future<Response<T>> post<T>(
      String path, {
        dynamic data,
      }) {

    return dio.post<T>(
      path,
      data: data,
    );
  }

  // PUT

  Future<Response<T>> put<T>(
      String path, {
        dynamic data,
      }) {

    return dio.put<T>(
      path,
      data: data,
    );
  }

  // PATCH

  Future<Response<T>> patch<T>(
      String path, {
        dynamic data,
      }) {

    return dio.patch<T>(
      path,
      data: data,
    );
  }

  // DELETE

  Future<Response<T>> delete<T>(
      String path,
      ) {

    return dio.delete<T>(path);
  }
}
