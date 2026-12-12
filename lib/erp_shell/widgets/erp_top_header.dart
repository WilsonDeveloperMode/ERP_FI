import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';

import 'package:erp_fi/theme/app_colors.dart';

/// Page title used at the top of every section.
/// [title] is the small label above, [emphasis] the large heading.
/// Actions stay visible on small screens and wrap under the title.
class ErpTopHeader extends StatelessWidget {
  const ErpTopHeader({
    required this.title,
    required this.emphasis,
    this.actionLabel,
    this.onActionPressed,
    this.actionIcon = AppIcons.plus,
    this.subtitle,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String emphasis;
  final String? subtitle;
  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onActionPressed;

  /// Extra buttons shown before the main action.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttons = [
      ...actions,
      if (actionLabel != null && onActionPressed != null)
        FilledButton.icon(
          onPressed: onActionPressed,
          icon: Icon(actionIcon, size: 18),
          label: Text(actionLabel!),
        ),
    ];

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.rotate(
              angle: math.pi / 4,
              child: Container(width: 6, height: 6, color: AppColors.primary),
            ),
            const SizedBox(width: 10),
            Text(
              title.toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.secondary,
                letterSpacing: 1.6,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(emphasis, style: theme.textTheme.headlineMedium),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (buttons.isEmpty) {
          return heading;
        }
        if (constraints.maxWidth < 640) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading,
              const SizedBox(height: 14),
              Wrap(spacing: 10, runSpacing: 10, children: buttons),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: heading),
            const SizedBox(width: 16),
            Wrap(spacing: 10, runSpacing: 10, children: buttons),
          ],
        );
      },
    );
  }
}
