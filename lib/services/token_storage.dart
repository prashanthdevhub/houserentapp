import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage._();

  static final TokenStorage instance = TokenStorage._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _jwtKey = 'auth_jwt';

  Future<void> saveJwt(String jwt) async {
    try {
      await _storage.write(key: _jwtKey, value: jwt);
    } catch (error) {
      debugPrint('Failed to save JWT: $error');
    }
  }

  Future<String?> readJwt() async {
    try {
      return _storage.read(key: _jwtKey);
    } catch (error) {
      debugPrint('Failed to read JWT: $error');
      return null;
    }
  }

  Future<void> clearJwt() async {
    try {
      await _storage.delete(key: _jwtKey);
    } catch (error) {
      debugPrint('Failed to clear JWT: $error');
    }
  }
}
