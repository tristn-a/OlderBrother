import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/services/auth_service.dart';
import 'auth_widgets.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final username = _usernameController.text.trim().toLowerCase();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      final existing = await FirebaseFirestore.instance
          .collection('users')
          .where('username', isEqualTo: username)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        _showMessage('Username is already taken');
        return;
      }

      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .set({
            'username': username,
            'email': email,
            'createdAt': FieldValue.serverTimestamp(),
          });

      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      _showMessage(e.message ?? 'Sign up failed');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSocialAuth(
    Future<UserCredential?> Function() authMethod,
  ) async {
    setState(() => _isLoading = true);
    try {
      final cred = await authMethod();
      if (cred != null && mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      _showMessage('Authentication failed: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          30.0,
          10.0,
          30.0,
          MediaQuery.of(context).viewInsets.bottom + 40.0,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Create Account',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 38.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Sign up to get started',
                style: TextStyle(color: Colors.black54, fontSize: 18.0),
              ),
              const SizedBox(height: 28.0),
              SocialAuthButtonsRow(
                isLoading: _isLoading,
                onGooglePressed: () =>
                    _handleSocialAuth(AuthService.signInWithGoogle),
                onFacebookPressed: () =>
                    _handleSocialAuth(AuthService.signInWithFacebook),
              ),
              const SizedBox(height: 24.0),
              const AuthDivider(text: 'or sign up with email'),
              const SizedBox(height: 24.0),
              AuthLabeledField(
                label: 'Username',
                hintText: 'Choose a Username',
                controller: _usernameController,
                autocorrect: false,
                suffixIcon: const Icon(
                  Icons.person,
                  color: Color.fromARGB(141, 0, 0, 0),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your username';
                  }
                  if (value.contains('@') || value.contains(' ')) {
                    return 'Username cannot contain "@" or spaces';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 22.0),
              AuthLabeledField(
                label: 'Email',
                hintText: 'Enter Email',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                suffixIcon: const Icon(
                  Icons.email,
                  color: Color.fromARGB(141, 0, 0, 0),
                ),
                validator: (value) => value == null || !value.contains('@')
                    ? 'Please enter a valid email'
                    : null,
              ),
              const SizedBox(height: 22.0),
              AuthLabeledField(
                label: 'Password',
                hintText: 'Create Password',
                controller: _passwordController,
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: const Color.fromARGB(141, 0, 0, 0),
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
                validator: (value) => value == null || value.length < 6
                    ? 'Password must be at least 6 characters'
                    : null,
              ),
              const SizedBox(height: 30.0),
              AuthPrimaryButton(
                label: 'Sign Up',
                isLoading: _isLoading,
                onPressed: _handleSignUp,
              ),
              const SizedBox(height: 16.0),
              AuthFooterPrompt(
                promptText: 'Already have an account? ',
                actionText: 'Log In',
                onActionTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
