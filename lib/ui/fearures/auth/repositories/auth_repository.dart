import 'package:day37/data/remote/api_client.dart';
import 'package:day37/data/remote/api_endpoints.dart';
import 'package:day37/data/remote/api_exceptions.dart';
import 'package:day37/data/storage/auth_storage.dart';
import 'package:dio/dio.dart';



import '../models/user.dart';
import '../models/auth_tokens.dart';

class AuthRepository {

  final ApiClient _client;

  AuthRepository({ApiClient? client})
      : _client = client ?? ApiClient.instance;

  // ==========================
  // LOGIN
  // ==========================

  Future<User> login(
      String username,
      String password,
      ) async {

    try {

      final response =
      await _client.post<Map<String, dynamic>>(
        ApiEndpoints.login,

        data: {
          "username": username,
          "password": password,
          "expiresInMins": 30,
        },
      );

      final data = response.data!;

      final tokens = AuthTokens.fromJson(data);
      final user = User.fromJson(data);

      _client.authInterceptor.invalidateSession();

      await AuthStorage.saveTokens(
        tokens.accessToken,
        tokens.refreshToken,
      );

      return user;

    } on DioException catch (e) {

      if (e.response?.statusCode == 400 ||
          e.response?.statusCode == 401) {

        throw const ApiException(
          "Invalid username or password",
        );
      }

      throw ApiException.fromDio(e);
    }
  }

  // ==========================
  // GET CURRENT USER
  // ==========================

  Future<User> getCurrentUser() async {

    try {

      final response =
      await _client.get<Map<String, dynamic>>(
        ApiEndpoints.me,
      );

      return User.fromJson(response.data!);

    } on DioException catch (e) {

      throw ApiException.fromDio(e);
    }
  }

  // ==========================
  // CHECK STORED SESSION
  // ==========================

  Future<bool> hasSession() {

    return AuthStorage.hasTokens();
  }

  // ==========================
  // LOGOUT
  // ==========================

  Future<void> logout() async {

    _client.authInterceptor.invalidateSession();

    await AuthStorage.logout();
  }
}