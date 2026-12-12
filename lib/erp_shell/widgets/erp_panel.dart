import 'package:flutter/material.dart';

import 'package:erp_fi/theme/app_colors.dart';

/// The white card every section sits on.
class ErpPanel extends StatelessWidget {
  const ErpPanel({
    required this.child,
    this.padding = const EdgeInsets.all(22),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
