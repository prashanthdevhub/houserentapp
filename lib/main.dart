import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:rentledg/screens/home_screen.dart';
import 'package:rentledg/screens/login_screen.dart';
import 'package:rentledg/services/auth_service.dart';
import 'package:rentledg/services/jwt_utils.dart';
import 'package:rentledg/services/token_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const serverClientId =
      '965965453610-j77pi1nvhr0050r1fdp2nndmlliv67lb.apps.googleusercontent.com';

  try {
    await GoogleSignIn.instance.initialize(
      serverClientId: serverClientId,
    );
    debugPrint('GoogleSignIn initialized successfully.');
  } catch (error) {
    debugPrint('GoogleSignIn initialization failed: $error');
    debugPrint('Please configure your Google OAuth client IDs in Google Cloud Console.');
  }

  var storedJwt = await TokenStorage.instance.readJwt();
  if (storedJwt != null && JwtUtils.isExpired(storedJwt)) {
    await TokenStorage.instance.clearJwt();
    storedJwt = null;
  }

  runApp(MyApp(initialJwt: storedJwt));
}

class MyApp extends StatefulWidget {
  final String? initialJwt;
  final AuthService? authService;

  const MyApp({super.key, this.initialJwt, this.authService});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _isLoggedIn = widget.initialJwt != null && widget.initialJwt!.isNotEmpty;
  }

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  void _handleLogin(String jwt) {
    setState(() {
      _isLoggedIn = jwt.isNotEmpty;
    });
  }

  Future<void> _handleLogout() async {
    try {
      // For google_sign_in v7+ on Android, signOut clears the local session,
      // while disconnect is the stronger step that revokes the app's access
      // to the stored Credential Manager credential.
      await GoogleSignIn.instance.signOut();
      await GoogleSignIn.instance.disconnect();
    } catch (error) {
      debugPrint('Google logout cleanup failed: $error');
    }

    await TokenStorage.instance.clearJwt();
    if (!mounted) return;

    // There is no Navigator above MyApp, so navigation back to the login
    // screen is driven declaratively: flipping _isLoggedIn swaps the home
    // route. Callers inside the Navigator (e.g. ProfileScreen) must pop
    // their pushed routes before invoking this.
    setState(() {
      _isLoggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RentLedge',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1), // Premium Indigo
          brightness: Brightness.light,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shadowColor: Colors.black12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF818CF8),
          brightness: Brightness.dark,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      home: _isLoggedIn
          ? RentLedgeHome(
              onToggleTheme: _toggleTheme,
              currentThemeMode: _themeMode,
              onLogout: _handleLogout,
            )
          : LoginScreen(onLogin: _handleLogin, authService: widget.authService),
    );
  }
}

