import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorage {

  static const _storage = FlutterSecureStorage();

  static const _tokensKey = "auth_tokens";

  // SAVE BOTH TOKENS

  static Future<void> saveTokens(
      String accessToken,
      String refreshToken,
      ) async {

    await _storage.write(
      key: _tokensKey,
      value: jsonEncode({
        "accessToken": accessToken,
        "refreshToken": refreshToken,
      }),
    );
  }

  // READ BOTH TOKENS

  static Future<Map<String, dynamic>?> getTokens() async {

    final value = await _storage.read(
      key: _tokensKey,
    );

    if (value == null) return null;

    return jsonDecode(value) as Map<String, dynamic>;
  }

  // GET ACCESS TOKEN

  static Future<String?> getAccessToken() async {

    final tokens = await getTokens();

    return tokens?["accessToken"] as String?;
  }

  // GET REFRESH TOKEN

  static Future<String?> getRefreshToken() async {

    final tokens = await getTokens();

    return tokens?["refreshToken"] as String?;
  }

  // CHECK SESSION

  static Future<bool> hasTokens() async {

    final tokens = await getTokens();

    return tokens?["accessToken"] != null &&
        tokens?["refreshToken"] != null;
  }

  // LOGOUT

  static Future<void> logout() async {

    await _storage.delete(key: _tokensKey);

    // Remove keys from the previous implementation.
    await _storage.delete(key: "access_token");
    await _storage.delete(key: "refresh_token");
  }
}