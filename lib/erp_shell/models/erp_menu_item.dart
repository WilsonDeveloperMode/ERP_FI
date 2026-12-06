import 'package:flutter/material.dart';

class ErpMenuItem {
  const ErpMenuItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.group,
    this.selectedIcon,
    this.isReady = true,
  });

  final String id;
  final String label;
  final IconData icon;
  final IconData? selectedIcon;

  /// Sidebar section heading, e.g. "Sales".
  final String group;

  /// False for modules planned in a later phase; shown with a "Soon" tag.
  final bool isReady;
}
