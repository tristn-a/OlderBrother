import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/services/auth_service.dart';
import 'auth_widgets.dart';
import 'signup.dart';

class LogIn extends StatefulWidget {
  const LogIn({super.key});

  @override
  State<LogIn> createState() => _LogInState();
}

class _LogInState extends State<LogIn> {
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleLogin() async {
    final input = _loginController.text.trim();
    final password = _passwordController.text;

    if (input.isEmpty || password.isEmpty) {
      _showMessage('Please enter your email/username and password');
      return;
    }

    setState(() => _isLoading = true);
    try {
      String emailToUse = input;

      if (!input.contains('@')) {
        final query = await FirebaseFirestore.instance
            .collection('users')
            .where('username', isEqualTo: input.toLowerCase())
            .limit(1)
            .get();

        if (query.docs.isEmpty) {
          _showMessage('No account found with that username');
          return;
        }
        emailToUse = query.docs.first['email'];
      }

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailToUse,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      _showMessage(e.message ?? 'Login failed');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSocialLogin(
    Future<UserCredential?> Function() authMethod,
  ) async {
    setState(() => _isLoading = true);
    try {
      await authMethod();
    } catch (e) {
      _showMessage('Sign-in failed: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(30.0, 30.0, 30.0, 110.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome!',
              style: TextStyle(
                color: Colors.black,
                fontSize: 34.0,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Login',
              style: TextStyle(
                color: Colors.black,
                fontSize: 45.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30.0),
            SocialAuthButtonsRow(
              isLoading: _isLoading,
              onGooglePressed: () =>
                  _handleSocialLogin(AuthService.signInWithGoogle),
              onFacebookPressed: () =>
                  _handleSocialLogin(AuthService.signInWithFacebook),
            ),
            const SizedBox(height: 24.0),
            const AuthDivider(text: 'or continue with email'),
            const SizedBox(height: 24.0),
            AuthLabeledField(
              label: 'Email or Username',
              hintText: 'Enter Email or Username',
              controller: _loginController,
              autocorrect: false,
              keyboardType: TextInputType.text,
              suffixIcon: const Icon(
                Icons.person_outline,
                color: Color.fromARGB(141, 0, 0, 0),
              ),
            ),
            const SizedBox(height: 25.0),
            AuthLabeledField(
              label: 'Password',
              hintText: 'Enter Password',
              controller: _passwordController,
              obscureText: true,
              suffixIcon: const Icon(
                Icons.password,
                color: Color.fromARGB(141, 0, 0, 0),
              ),
            ),
            const SizedBox(height: 16.0),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () {
                  // ADD FORGOT PASSWORD NAV/LOGIC
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(
                    color: Color(0xFF6B63FF),
                    fontSize: 18.0,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30.0),
            AuthPrimaryButton(
              label: 'Log In',
              isLoading: _isLoading,
              onPressed: _handleLogin,
            ),
            const SizedBox(height: 16.0),
            AuthFooterPrompt(
              promptText: "Don't have an account? ",
              actionText: 'Sign Up',
              onActionTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    fullscreenDialog: true,
                    builder: (_) => const SignUpPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
