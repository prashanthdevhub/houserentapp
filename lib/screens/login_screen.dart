import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rentledg/screens/signin_screen.dart';
import 'package:rentledg/services/auth_service.dart';
import 'package:rentledg/services/token_storage.dart';

class LoginScreen extends StatefulWidget {
  final void Function(String jwt) onLogin;
  final AuthService? authService;

  const LoginScreen({super.key, required this.onLogin, this.authService});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final AuthService _authService;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
  }

  Future<void> _handleGoogleLogin() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    final authResult = await _authService.signInWithGoogle();

    if (!mounted) return;

    if (authResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google sign-in failed. Please try again.')),
      );
    } else if (authResult.isUserExisting) {
      final jwt = authResult.jwt;
      if (jwt != null && jwt.isNotEmpty) {
        // MyApp owns the logged-in state; flipping it swaps the home route,
        // so no manual navigation is needed here.
        widget.onLogin(jwt);
        await TokenStorage.instance.saveJwt(jwt);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sign-in succeeded but no session token was returned.')),
        );
      }
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => SignInScreen(
            userName: authResult.userName,
            email: authResult.email,
            sub: authResult.sub,
            onContinue: (signupJwt) => _completeSignup(signupJwt, authResult),
          ),
        ),
      );
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _completeSignup(String? signupJwt, AuthResult authResult) async {
    if (!mounted) return;

    // Return to the login route (the Navigator's first route) so that when
    // MyApp swaps the home route to RentLedgeHome nothing is stacked on top.
    Navigator.of(context).popUntil((route) => route.isFirst);

    final jwt = (signupJwt != null && signupJwt.isNotEmpty)
        ? signupJwt
        : authResult.jwt;

    if (jwt != null && jwt.isNotEmpty) {
      widget.onLogin(jwt);
      await TokenStorage.instance.saveJwt(jwt);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created. Please sign in with Google to continue.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(alpha: 0.18),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: SvgPicture.asset(
                      'assets/images/dummy_logo.svg',
                      colorFilter: ColorFilter.mode(
                        theme.colorScheme.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'RentLedge',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _handleGoogleLogin,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.g_mobiledata_rounded),
                    label: Text(_isLoading ? 'Signing in...' : 'Login with Google'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
