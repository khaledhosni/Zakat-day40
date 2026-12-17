import 'package:day37/data/remote/api_exceptions.dart';
import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../repositories/auth_repository.dart';



enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  sessionError,
}

class AuthViewModel extends ChangeNotifier {

  final AuthRepository _repository;

  AuthViewModel({
    required AuthRepository repository,
  }) : _repository = repository;

  AuthStatus _status = AuthStatus.initial;

  User? _user;

  String? _error;

  // GETTERS

  AuthStatus get status => _status;

  User? get user => _user;

  String? get error => _error;

  bool get isLoading =>
      _status == AuthStatus.loading;

  bool get isAuthenticated =>
      _status == AuthStatus.authenticated;

  // ==========================
  // RESTORE SESSION
  // ==========================

  Future<void> restoreSession() async {

    if (isLoading) return;

    _status = AuthStatus.loading;
    _error = null;

    notifyListeners();

    try {

      final hasSession =
      await _repository.hasSession();

      if (!hasSession) {

        _user = null;

        _status = AuthStatus.unauthenticated;

        return;
      }

      // Interceptor refreshes expired access token.

      final currentUser =
      await _repository.getCurrentUser();

      _user = currentUser;

      _status = AuthStatus.authenticated;

    } on ApiException catch (e) {

      final hasSession =
      await _repository.hasSession();

      _user = null;

      if (!hasSession) {

        _status = AuthStatus.unauthenticated;

      } else {

        _error = e.message;

        _status = AuthStatus.sessionError;
      }

    } catch (e) {

      _error = "Unable to restore session";

      _status = AuthStatus.sessionError;

    } finally {

      notifyListeners();
    }
  }

  // ==========================
  // LOGIN
  // ==========================

  Future<void> login(
      String username,
      String password,
      ) async {

    if (isLoading) return;

    _status = AuthStatus.loading;
    _error = null;

    notifyListeners();

    try {

      _user = await _repository.login(
        username,
        password,
      );

      _status = AuthStatus.authenticated;

    } on ApiException catch (e) {

      _error = e.message;

      _status = AuthStatus.unauthenticated;

    } catch (e) {

      _error = "Login failed. Please try again.";

      _status = AuthStatus.unauthenticated;

    } finally {

      notifyListeners();
    }
  }

  // ==========================
  // LOGOUT
  // ==========================

  Future<void> logout() async {

    try {

      await _repository.logout();

      _error = null;

    } catch (e) {

      _error = "Unable to clear saved session";

    } finally {

      _user = null;

      _status = AuthStatus.unauthenticated;

      notifyListeners();
    }
  }

  // ==========================
  // SESSION EXPIRED
  // ==========================

  Future<void> sessionExpired() async {

    await logout();

    _error = "Session expired. Please log in again.";

    notifyListeners();
  }
}