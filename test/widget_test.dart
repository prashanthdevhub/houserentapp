// This is a basic Flutter widget test for RentLedge.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rentledg/screens/login_screen.dart';
import 'package:rentledg/services/auth_service.dart';

class FakeAuthService extends AuthService {
  FakeAuthService() : super(signInWithGoogleOverride: () async => 'fake-jwt');
}

void main() {
  testWidgets('login screen calls the callback after successful sign-in', (WidgetTester tester) async {
    String? receivedJwt;

    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          onLogin: (jwt) => receivedJwt = jwt,
          authService: FakeAuthService(),
        ),
      ),
    );

    expect(find.text('RentLedge'), findsOneWidget);
    expect(find.text('Login with Google'), findsOneWidget);

    await tester.tap(find.text('Login with Google'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(receivedJwt, 'fake-jwt');
  });
}

