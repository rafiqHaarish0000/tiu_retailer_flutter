import 'dart:convert';
import 'dart:io';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';

class LoginResponse {
  const LoginResponse({required this.rawText, required this.data});

  final String rawText;
  final Map<String, dynamic> data;
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
}

abstract class AuthRepository {
  Future<LoginResponse> authenticate(String username, String password);
}

class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._client);

  final ApiClient _client;

  @override
  Future<LoginResponse> authenticate(String username, String password) async {
    final response = await _client.request(
      path: ApiConfig.authenticatePath,
      method: ApiMethod.post,
      formFields: {'username': username.trim(), 'password': password},
    );
    Map<String, dynamic> payload;
    try {
      payload = _parseResponse(response.body);
    } on FormatException {
      throw AuthException(
        'Login server returned HTTP ${response.statusCode} '
        '(${response.contentType ?? 'unknown content type'}) with an invalid response.',
      );
    }
    if (response.statusCode != HttpStatus.ok ||
        payload['status'] != 'success') {
      final message = payload['message'];
      throw AuthException(
        message is String && message.isNotEmpty
            ? message
            : 'Sign in failed (HTTP ${response.statusCode}). Please check your details.',
      );
    }
    return LoginResponse(rawText: response.body, data: payload);
  }

  Map<String, dynamic> _parseResponse(String body) {
    Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      // The current endpoint sends its JWT as an unquoted JSON value.
      final tokenField = RegExp(r'("token"\s*:\s*)([^",}\s][^,}\s]*)');
      final corrected = body.replaceFirstMapped(
        tokenField,
        (match) => '${match.group(1)}${jsonEncode(match.group(2))}',
      );
      decoded = jsonDecode(corrected);
    }
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object');
    }
    return decoded;
  }
}
