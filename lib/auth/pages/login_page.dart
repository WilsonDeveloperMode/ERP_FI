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
      backgroundColor: AppColors.canvas,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final form = Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: loginCard,
              ),
            ),
          );

          if (constraints.maxWidth >= 900) {
            return Row(
              children: [
                const Expanded(flex: 11, child: _HeroPhoto()),
                Expanded(flex: 9, child: SafeArea(child: form)),
              ],
            );
          }
          return Column(
            children: [
              const SizedBox(height: 200, child: _HeroPhoto(compact: true)),
              Expanded(child: SafeArea(top: false, child: form)),
            ],
          );
        },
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

/// A Francis Interior project photo with the brand line on top.
class _HeroPhoto extends StatelessWidget {
  const _HeroPhoto({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/login-hero.jpg',
          fit: BoxFit.cover,
          alignment: const Alignment(0.2, 0),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x33000000), Color(0xCC1E1915)],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(compact ? 20 : 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Row(
                children: [
                  Container(width: 24, height: 1.5, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Text(
                    'FRANCIS INTERIOR',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                      letterSpacing: 2.4,
                    ),
                  ),
                ],
              ),
              SizedBox(height: compact ? 8 : 14),
              Text(
                'Management System',
                style:
                    (compact
                            ? theme.textTheme.headlineSmall
                            : theme.textTheme.headlineLarge)
                        ?.copyWith(color: Colors.white),
              ),
              if (!compact) ...[
                const SizedBox(height: 12),
                Text(
                  'Customers, contracts, payments and commission in one place.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
