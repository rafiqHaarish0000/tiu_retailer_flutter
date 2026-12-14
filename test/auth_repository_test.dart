import 'package:flutter_test/flutter_test.dart';
import 'package:tiu_retailer_flutter/core/network/api_client.dart';
import 'package:tiu_retailer_flutter/core/network/api_config.dart';
import 'package:tiu_retailer_flutter/ui/auth/data/auth_repository.dart';

class _FakeApiClient extends ApiClient {
  _FakeApiClient(this.response);

  final ApiResponse response;
  String? path;
  ApiMethod? method;
  Map<String, String>? fields;

  @override
  Future<ApiResponse> request({
    required String path,
    required ApiMethod method,
    Map<String, String>? formFields,
    Object? jsonBody,
    String? bearerToken,
  }) async {
    this.path = path;
    this.method = method;
    fields = formFields;
    return response;
  }
}

void main() {
  test(
    'login uses the shared POST endpoint and accepts the current token format',
    () async {
      const body =
          '{"status":"success","message":"Login successful",'
          '"data":{"token":abc.def.ghi,"user_id":356}}';
      final client = _FakeApiClient(
        const ApiResponse(
          statusCode: 200,
          body: body,
          contentType: 'application/json',
        ),
      );

      final result = await ApiAuthRepository(
        client,
      ).authenticate(' Retailer ', 'secret');

      expect(client.path, ApiConfig.authenticatePath);
      expect(client.method, ApiMethod.post);
      expect(client.fields, {'username': 'Retailer', 'password': 'secret'});
      expect(
        (result.data['data'] as Map<String, dynamic>)['token'],
        'abc.def.ghi',
      );
      expect(result.rawText, body);
    },
  );

  test('login shows the API error message', () async {
    final client = _FakeApiClient(
      const ApiResponse(
        statusCode: 200,
        body: '{"status":"error","message":"Invalid username or password"}',
        contentType: 'application/json',
      ),
    );

    await expectLater(
      ApiAuthRepository(client).authenticate('Retailer', 'wrong'),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          'Invalid username or password',
        ),
      ),
    );
  });
}
