import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';

import 'package:erp_fi/theme/app_colors.dart';

/// A key number with an icon, e.g. "Collected · Rp 1.2 M".
class ErpStatCard extends StatelessWidget {
  const ErpStatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    this.color = AppColors.primary,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? caption;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Accent band instead of an icon tile.
                Container(height: 3, color: color),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(icon, size: 15, color: AppColors.textSecondary),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              label.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium,
                            ),
                          ),
                          if (onTap != null)
                            const Icon(
                              AppIcons.arrowUpRight,
                              size: 15,
                              color: AppColors.textSecondary,
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          value,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontSize: 36,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                              FontFeature.liningFigures(),
                            ],
                          ),
                        ),
                      ),
                      if (caption != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          caption!,
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays out stat cards in an even grid that adapts to the width.
class ErpStatGrid extends StatelessWidget {
  const ErpStatGrid({
    required this.children,
    this.minTileWidth = 220,
    super.key,
  });

  final List<Widget> children;
  final double minTileWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 16.0;
        final maxColumns = (constraints.maxWidth / (minTileWidth + gap))
            .floor()
            .clamp(1, children.length);
        // Spread tiles evenly over rows: 5 tiles on a 4-wide screen
        // become 3 + 2 instead of 4 + 1.
        final rows = (children.length / maxColumns).ceil();
        final columns = (children.length / rows).ceil();
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
