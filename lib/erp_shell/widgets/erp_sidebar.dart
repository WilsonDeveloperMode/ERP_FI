import 'package:flutter/material.dart';

import 'package:erp_fi/auth/models/app_profile.dart';
import 'package:erp_fi/erp_shell/models/erp_menu_item.dart';
import 'package:erp_fi/theme/app_colors.dart';

/// Main navigation. Fixed on desktop, inside a drawer on phones.
class ErpSidebar extends StatelessWidget {
  const ErpSidebar({
    required this.selectedIndex,
    required this.items,
    required this.onSelect,
    required this.profile,
    required this.onSignOut,
    this.inDrawer = false,
    super.key,
  });

  final int selectedIndex;
  final List<ErpMenuItem> items;
  final ValueChanged<int> onSelect;
  final AppProfile profile;
  final VoidCallback onSignOut;
  final bool inDrawer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final children = <Widget>[];
    String? currentGroup;
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.group != currentGroup) {
        currentGroup = item.group;
        children.add(
          Padding(
            padding: EdgeInsets.fromLTRB(14, children.isEmpty ? 4 : 20, 14, 8),
            child: Text(
              item.group.toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 11,
                letterSpacing: 1.2,
              ),
            ),
          ),
        );
      }
      children.add(
        _SidebarTile(
          item: item,
          selected: i == selectedIndex,
          onTap: () {
            onSelect(i);
            if (inDrawer) {
              Navigator.of(context).pop();
            }
          },
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.sidebar,
        borderRadius: inDrawer
            ? const BorderRadius.only(
                topRight: Radius.circular(24),
                bottomRight: Radius.circular(24),
              )
            : null,
      ),
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Image.asset(
                'assets/images/francis-interior-logo.png',
                height: 56,
                fit: BoxFit.contain,
                color: AppColors.heroTop,
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
            Divider(color: Colors.white.withValues(alpha: 0.1), height: 24),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: children,
              ),
            ),
            Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
            _UserFooter(profile: profile, onSignOut: onSignOut),
          ],
        ),
      ),
    );
  }
}

class _SidebarTile extends StatefulWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ErpMenuItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_SidebarTile> createState() => _SidebarTileState();
}

class _SidebarTileState extends State<_SidebarTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.item;
    final selected = widget.selected;
    final foreground = selected
        ? Colors.white
        : Colors.white.withValues(alpha: item.isReady ? 0.78 : 0.5);

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.14)
                    : _hovered
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 3,
                    height: 18,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.glaze : Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Icon(
                    selected ? (item.selectedIcon ?? item.icon) : item.icon,
                    size: 20,
                    color: foreground,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (!item.isReady)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Soon',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 10,
                          letterSpacing: 0.4,
                        ),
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

class _UserFooter extends StatelessWidget {
  const _UserFooter({required this.profile, required this.onSignOut});

  final AppProfile profile;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initials = profile.displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary,
            child: Text(
              initials.isEmpty ? '?' : initials,
              style: theme.textTheme.labelLarge?.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  profile.role.label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: onSignOut,
            icon: Icon(
              Icons.logout_rounded,
              size: 20,
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}
