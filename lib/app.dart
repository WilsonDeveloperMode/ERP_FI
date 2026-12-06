import 'package:flutter/material.dart';

import 'package:erp_fi/auth/data/session_controller.dart';
import 'package:erp_fi/auth/pages/auth_gate.dart';
import 'package:erp_fi/theme/app_theme.dart';

class FrancisInteriorApp extends StatefulWidget {
  const FrancisInteriorApp({super.key});

  @override
  State<FrancisInteriorApp> createState() => _FrancisInteriorAppState();
}

class _FrancisInteriorAppState extends State<FrancisInteriorApp> {
  final SessionController _session = SessionController();

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Francis Interior ERP',
      theme: buildAppTheme(),
      builder: (context, child) =>
          SessionScope(controller: _session, child: child!),
      home: const AuthGate(),
    );
  }
}
