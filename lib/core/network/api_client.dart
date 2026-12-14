import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'api_config.dart';

enum ApiMethod { get, post, put, patch, delete }

class ApiResponse {
  const ApiResponse({
    required this.statusCode,
    required this.body,
    required this.contentType,
  });

  final int statusCode;
  final String body;
  final String? contentType;
}

/// Shared transport for all retailer API endpoints.
class ApiClient {
  const ApiClient();

  Future<ApiResponse> request({
    required String path,
    required ApiMethod method,
    Map<String, String>? formFields,
    Object? jsonBody,
    String? bearerToken,
  }) async {
    if (formFields != null && jsonBody != null) {
      throw ArgumentError('Use either formFields or jsonBody.');
    }
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final uri = Uri.parse(ApiConfig.baseUrl).resolve(path);
      final request = await client.openUrl(method.name.toUpperCase(), uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (bearerToken != null) {
        request.headers.set(
          HttpHeaders.authorizationHeader,
          'Bearer $bearerToken',
        );
      }
      if (formFields != null || jsonBody != null) {
        final body = formFields != null
            ? Uri(queryParameters: formFields).query
            : jsonEncode(jsonBody);
        request.headers.contentType = ContentType(
          'application',
          formFields != null ? 'x-www-form-urlencoded' : 'json',
          charset: 'utf-8',
        );
        final bytes = utf8.encode(body);
        request.contentLength = bytes.length;
        request.add(bytes);
      }
      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      return ApiResponse(
        statusCode: response.statusCode,
        body: await utf8.decoder.bind(response).join(),
        contentType: response.headers.contentType?.mimeType,
      );
    } finally {
      client.close(force: true);
    }
  }
}
