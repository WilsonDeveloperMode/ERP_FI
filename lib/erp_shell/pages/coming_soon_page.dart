import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';

import 'package:erp_fi/erp_shell/widgets/erp_panel.dart';
import 'package:erp_fi/theme/app_colors.dart';

/// Shown for modules planned in a later phase.
class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({
    required this.title,
    required this.description,
    required this.phase,
    required this.features,
    super.key,
  });

  final String title;
  final String description;
  final String phase;
  final List<String> features;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.only(top: 32),
            child: ErpPanel(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceTint,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'COMING IN ${phase.toUpperCase()}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.secondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(title, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 10),
                  Text(description, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 24),
                  Text('What it will do', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  for (final feature in features)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          const Icon(
                            AppIcons.checkCircle,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              feature,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
