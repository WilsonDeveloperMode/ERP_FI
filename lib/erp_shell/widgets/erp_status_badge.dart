import 'package:flutter/material.dart';

import 'package:erp_fi/theme/app_colors.dart';

/// Colored pill with a dot, e.g. "● Paid".
class ErpStatusBadge extends StatelessWidget {
  const ErpStatusBadge({required this.value, super.key});

  final String value;

  static Color colorFor(String value) => switch (value) {
    'Active' || 'Paid' || 'Completed' => AppColors.success,
    'Pending' ||
    'Pending Approval' ||
    'Prospect' ||
    'Lead' ||
    'Partly Paid' => AppColors.warning,
    'Overdue' || 'Unpaid' || 'Inactive' => AppColors.danger,
    _ => AppColors.secondary,
  };

  @override
  Widget build(BuildContext context) {
    final color = colorFor(value);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: color, letterSpacing: 0.2),
          ),
        ],
      ),
    );
  }
}
