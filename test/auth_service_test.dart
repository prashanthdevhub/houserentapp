import 'package:flutter_test/flutter_test.dart';
import 'package:rentledg/services/auth_service.dart';

void main() {
  group('AuthResult', () {
    test('parses a new user response', () {
      final result = AuthResult.fromJson({
        'isUserExisting': false,
        'userName': 'praoo',
        'email': 'praootech@gmail.com',
        'sub': '102498221032916744789',
      });

      expect(result.isUserExisting, isFalse);
      expect(result.userName, 'praoo');
      expect(result.email, 'praootech@gmail.com');
      expect(result.sub, '102498221032916744789');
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
