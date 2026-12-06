import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';

import 'package:erp_fi/auth/data/session_controller.dart';
import 'package:erp_fi/auth/pages/login_page.dart';
import 'package:erp_fi/dashboard/pages/dashboard_page.dart';
import 'package:erp_fi/theme/app_colors.dart';

/// Shows the login page or the ERP, depending on whether someone is logged in.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);

    return switch (session.status) {
      SessionStatus.loading => const Scaffold(
        backgroundColor: AppColors.canvas,
        body: Center(child: CircularProgressIndicator()),
      ),
      SessionStatus.signedOut => LoginPage(
        onSignIn: (email, password) =>
            session.signIn(email: email, password: password),
      ),
      SessionStatus.signedIn => const DashboardPage(),
      SessionStatus.missingProfile => _MissingProfilePage(
        email: session.email,
        onSignOut: session.signOut,
      ),
    };
  }
}

class _MissingProfilePage extends StatelessWidget {
  const _MissingProfilePage({required this.email, required this.onSignOut});

  final String? email;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  AppIcons.userMinus,
                  size: 48,
                  color: AppColors.secondary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Account not set up',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  'You are logged in as ${email ?? 'this account'}, but it has '
                  'no staff profile yet. Ask an admin to check that the '
                  'database is up to date.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: onSignOut,
                  icon: const Icon(AppIcons.signOut),
                  label: const Text('Sign out'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
