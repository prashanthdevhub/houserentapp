import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService({Future<String?> Function()? signInWithGoogleOverride})
      : _signInWithGoogleOverride = signInWithGoogleOverride;

  static const String _backendUrl = 'https://your-backend.com/auth/google';
  final Future<String?> Function()? _signInWithGoogleOverride;

  Future<String?> signInWithGoogle() async {
    if (_signInWithGoogleOverride != null) {
      return _signInWithGoogleOverride!();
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

      // TODO: Replace this temporary token return with the backend API call once available.
      // final response = await http.post(
      //   Uri.parse(_backendUrl),
      //   headers: {'Content-Type': 'application/json'},
      //   body: jsonEncode({'id_token': idToken}),
      // );
      //
      // if (response.statusCode == 200) {
      //   final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      //   final jwt = decoded['access_token']?.toString();
      //   if (jwt != null && jwt.isNotEmpty) {
      //     return jwt;
      //   }
      // } else {
      //   debugPrint('Backend auth failed with status ${response.statusCode}: ${response.body}');
      // }

      return idToken;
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
