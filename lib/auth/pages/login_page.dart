import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:erp_fi/theme/app_colors.dart';
import '../widgets/login_card.dart';

typedef SignInCallback = Future<void> Function(String email, String password);

class LoginPage extends StatefulWidget {
  const LoginPage({required this.onSignIn, super.key});

  final SignInCallback onSignIn;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _obscurePassword = true;
  bool _isSigningIn = false;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loginCard = LoginCard(
      emailController: _emailController,
      passwordController: _passwordController,
      obscurePassword: _obscurePassword,
      isBusy: _isSigningIn,
      onTogglePassword: _togglePasswordVisibility,
      onLogin: _handleLogin,
    );

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.heroTop, AppColors.canvas, AppColors.glaze],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: loginCard,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showError('Enter your email and password.');
      return;
    }

    setState(() => _isSigningIn = true);
    try {
      await widget.onSignIn(email, password);
    } on AuthException catch (error) {
      _showError(
        error.code == 'invalid_credentials'
            ? 'Wrong email or password.'
            : error.message,
      );
    } catch (_) {
      _showError('Could not reach the server. Check your internet connection.');
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.danger,
        content: Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}
