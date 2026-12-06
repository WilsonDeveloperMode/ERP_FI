import 'package:flutter/material.dart';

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
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D3A2A1E),
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 20, color: color),
                  ),
                  const Spacer(),
                  if (onTap != null)
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text(label, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: theme.textTheme.headlineSmall?.copyWith(fontSize: 26),
                ),
              ),
              if (caption != null) ...[
                const SizedBox(height: 6),
                Text(
                  caption!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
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
