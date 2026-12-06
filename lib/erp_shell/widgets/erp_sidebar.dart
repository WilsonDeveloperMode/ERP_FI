import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';

import 'package:erp_fi/auth/models/app_profile.dart';
import 'package:erp_fi/erp_shell/models/erp_menu_item.dart';
import 'package:erp_fi/theme/app_colors.dart';

/// Below this width the sidebar shows icons only.
const _railBreakpoint = 180.0;

/// Main navigation. Fixed (and collapsible) on desktop, a drawer on phones.
/// It adapts to whatever width it is given, so it animates smoothly
/// between the full menu and the icon rail.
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
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.sidebar,
        borderRadius: inDrawer
            ? const BorderRadius.only(
                topRight: Radius.circular(10),
                bottomRight: Radius.circular(10),
              )
            : null,
      ),
      child: SafeArea(
        right: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final rail = constraints.maxWidth < _railBreakpoint;
            return ClipRect(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 84,
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Image.asset(
                          rail
                              ? 'assets/images/francis-interior-icon.png'
                              : 'assets/images/francis-interior-logo.png',
                          key: ValueKey(rail),
                          height: rail ? 40 : 52,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.white.withValues(alpha: 0.08),
                    height: 1,
                  ),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        rail ? 10 : 12,
                        12,
                        rail ? 10 : 12,
                        12,
                      ),
                      children: _buildItems(context, rail),
                    ),
                  ),
                  Divider(
                    color: Colors.white.withValues(alpha: 0.08),
                    height: 1,
                  ),
                  _UserFooter(
                    profile: profile,
                    onSignOut: onSignOut,
                    rail: rail,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildItems(BuildContext context, bool rail) {
    final theme = Theme.of(context);
    final children = <Widget>[];
    String? currentGroup;

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.group != currentGroup) {
        final first = currentGroup == null;
        currentGroup = item.group;
        children.add(
          rail
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: first ? 4 : 10),
                  child: first
                      ? const SizedBox.shrink()
                      : Divider(
                          color: Colors.white.withValues(alpha: 0.08),
                          indent: 12,
                          endIndent: 12,
                        ),
                )
              : Padding(
                  padding: EdgeInsets.fromLTRB(14, first ? 6 : 20, 14, 8),
                  child: Text(
                    item.group.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    softWrap: false,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.42),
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
          rail: rail,
          onTap: () {
            onSelect(i);
            if (inDrawer) {
              Navigator.of(context).pop();
            }
          },
        ),
      );
    }
    return children;
  }
}

class _SidebarTile extends StatefulWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.rail,
    required this.onTap,
  });

  final ErpMenuItem item;
  final bool selected;
  final bool rail;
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
        : Colors.white.withValues(alpha: item.isReady ? 0.72 : 0.42);
    final icon = Icon(
      selected ? (item.selectedIcon ?? item.icon) : item.icon,
      size: 20,
      color: selected ? AppColors.primary : foreground,
    );

    final tile = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 44,
      padding: EdgeInsets.symmetric(horizontal: widget.rail ? 0 : 12),
      decoration: BoxDecoration(
        color: selected
            ? Colors.white.withValues(alpha: 0.1)
            : _hovered
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: widget.rail
          ? Center(child: icon)
          : Row(
              children: [
                icon,
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.fade,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Soon',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 10,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                if (selected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
    );

    final interactive = MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: widget.onTap,
          child: tile,
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: widget.rail
          ? Tooltip(
              message: item.isReady
                  ? item.label
                  : '${item.label} (coming soon)',
              waitDuration: const Duration(milliseconds: 250),
              child: interactive,
            )
          : interactive,
    );
  }
}

class _UserFooter extends StatelessWidget {
  const _UserFooter({
    required this.profile,
    required this.onSignOut,
    required this.rail,
  });

  final AppProfile profile;
  final VoidCallback onSignOut;
  final bool rail;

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
    final avatar = CircleAvatar(
      radius: 17,
      backgroundColor: AppColors.primary,
      child: Text(
        initials.isEmpty ? '?' : initials,
        style: theme.textTheme.labelLarge?.copyWith(color: Colors.white),
      ),
    );
    final signOut = IconButton(
      tooltip: 'Sign out',
      onPressed: onSignOut,
      icon: Icon(
        AppIcons.signOut,
        size: 20,
        color: Colors.white.withValues(alpha: 0.6),
      ),
    );

    if (rail) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: '${profile.displayName} · ${profile.role.label}',
              child: avatar,
            ),
            const SizedBox(height: 6),
            signOut,
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Row(
        children: [
          avatar,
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
                  maxLines: 1,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          signOut,
        ],
      ),
    );
  }
}
