import 'package:flutter_test/flutter_test.dart';
import 'package:rentledg/services/auth_service.dart';

void main() {
  group('AuthResult', () {
    test('parses a new user response', () {
      final result = AuthResult.fromJson({
        'isUserExisting': false,
        'userName': 'testuser',
        'email': 'test@example.com',
        'sub': '1234567890',
      });

      expect(result.isUserExisting, isFalse);
      expect(result.userName, 'testuser');
      expect(result.email, 'test@example.com');
      expect(result.sub, '1234567890');
    });

    test('parses an existing user response', () {
      final result = AuthResult.fromJson({
        'isUserExisting': true,
        'access_token': 'jwt-token',
      });

      expect(result.isUserExisting, isTrue);
      expect(result.jwt, 'jwt-token');
    });
  });
}
