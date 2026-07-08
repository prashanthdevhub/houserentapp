import 'dart:convert';

/// Lightweight JWT claim helpers. These never verify the signature — that is
/// the backend's job — they only read claims the client needs for UX
/// decisions such as skipping the login screen.
class JwtUtils {
  JwtUtils._();

  /// Returns true when [jwt] carries an `exp` claim that is in the past.
  ///
  /// Opaque or malformed tokens return false so the backend remains the
  /// authority on their validity.
  static bool isExpired(String jwt) {
    try {
      final parts = jwt.split('.');
      if (parts.length != 3) return false;

      final payload = json.decode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      if (payload is! Map<String, dynamic>) return false;

      final exp = payload['exp'];
      if (exp is! num) return false;

      final expiry =
          DateTime.fromMillisecondsSinceEpoch((exp * 1000).toInt(), isUtc: true);
      return DateTime.now().toUtc().isAfter(expiry);
    } on FormatException {
      return false;
    }
  }
}
