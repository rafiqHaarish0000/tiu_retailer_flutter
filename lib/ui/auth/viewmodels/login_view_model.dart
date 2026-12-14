import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._repository);

  final AuthRepository _repository;
  bool _loading = false;
  bool _disposed = false;
  bool get loading => _loading;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<LoginResponse> signIn(String username, String password) async {
    if (_loading) throw const AuthException('Sign-in is already in progress.');
    _loading = true;
    notifyListeners();
    try {
      return await _repository.authenticate(username, password);
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  static String errorMessage(Object error) => switch (error) {
    AuthException(:final message) => message,
    SocketException(:final message) => 'Network error: $message',
    HandshakeException(:final message) => 'Secure connection error: $message',
    TimeoutException() => 'The login server did not respond in time.',
    FormatException() => 'The login server returned an invalid response.',
    _ => 'Login request failed: $error',
  };
}
