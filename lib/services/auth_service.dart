import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:rentledg/config/app_config.dart';

class AuthResult {
  const AuthResult({
    required this.isUserExisting,
    this.jwt,
    this.userName,
    this.email,
    this.sub,
    this.tokenType,
  });

  final bool isUserExisting;
  final String? jwt;
  final String? userName;
  final String? email;
  final String? sub;
  final String? tokenType;

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    final token = json['token']?.toString();
    final accessToken = json['access_token']?.toString();

    return AuthResult(
      isUserExisting: json['isUserExisting'] == true,
      jwt: token ?? accessToken,
      userName: json['userName']?.toString(),
      email: json['email']?.toString(),
      sub: json['sub']?.toString(),
      tokenType: json['tokenType']?.toString(),
    );
  }
}

class AuthService {
  AuthService({Future<String?> Function()? signInWithGoogleOverride})
      : _signInWithGoogleOverride = signInWithGoogleOverride;

  static final Uri _backendUri = Uri.parse('${AppConfig.baseUrl}/login/g_login');
  final Future<String?> Function()? _signInWithGoogleOverride;

  Future<AuthResult?> signInWithGoogle() async {
    if (_signInWithGoogleOverride != null) {
      final jwt = await _signInWithGoogleOverride!();
      return AuthResult(isUserExisting: jwt != null && jwt.isNotEmpty, jwt: jwt);
    }

    try {
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
  debugPrint('T: ${account.authentication.idToken}');
      if (idToken != null && idToken.isNotEmpty) {
        await Clipboard.setData(ClipboardData(text: idToken));
  debugPrint('Token copied to clipboard. Length: ${idToken.length}');
      }

      if (idToken == null || idToken.isEmpty) {
        debugPrint('Google sign-in completed but no idToken was returned.');
        return null;
      }

      debugPrint('Google ID token received: $idToken');

      final response = await http.post(
        _backendUri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'g_token': idToken}),
      );
      
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        return AuthResult.fromJson(decoded);
      } else {
        debugPrint('Backend auth failed with status ${response.statusCode}: ${response.body}');
      }

      return AuthResult(isUserExisting: false, jwt: idToken);
    } on GoogleSignInException catch (error) {
      debugPrint('Google sign-in failed: $error');
      if (error.code == GoogleSignInExceptionCode.canceled) {
        debugPrint('Google sign-in was canceled by the user.');
      } else if (error.code == GoogleSignInExceptionCode.unknownError) {
        debugPrint(
          'Google sign-in could not complete because no usable Google account or credential is available on this device/emulator.',
        );
      } else {
        debugPrint(
          'Google sign-in configuration may be incomplete. Verify the OAuth client setup and the device/emulator account state.',
        );
      }
      return null;
    } on PlatformException catch (error) {
      debugPrint('Google sign-in platform error: $error');
      return null;
    } on SocketException catch (error) {
      debugPrint('Network error during Google sign-in: $error');
      return null;
    } on HttpException catch (error) {
      debugPrint('HTTP error during Google sign-in: $error');
      return null;
    } catch (error) {
      debugPrint('Unexpected error during Google sign-in: $error');
      return null;
    }
  }
}
