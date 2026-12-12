import 'dart:async';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:erp_fi/theme/app_icons.dart';
import 'package:image_picker/image_picker.dart';

import 'package:erp_fi/auth/data/session_controller.dart';
import 'package:erp_fi/commissions/pages/commission_page.dart';
import 'package:erp_fi/contracts/pages/contract_workspace_page.dart';
import 'package:erp_fi/customers/pages/customer_page.dart';
import 'package:erp_fi/erp_shell/data/erp_menu.dart';
import 'package:erp_fi/erp_shell/pages/coming_soon_page.dart';
import 'package:erp_fi/erp_shell/widgets/erp_sidebar.dart';
import 'package:erp_fi/payments/pages/payment_workspace_page.dart';
import 'package:erp_fi/theme/app_colors.dart';
import 'dashboard_overview_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  /// Desktop only: sidebar shrunk to an icon rail.
  bool _sidebarCollapsed = false;
  String? _pendingContractId;
  String? _pendingAction;

  /// Bumped when navigating with new arguments so the page rebuilds fresh.
  int _sectionVersion = 0;
  final GlobalKey _profileMenuKey = GlobalKey();
  late final Connectivity _connectivity;
  late final ImagePicker _imagePicker;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _isOnline = true;
  Uint8List? _profileImageBytes;

  @override
  void initState() {
    super.initState();
    _connectivity = Connectivity();
    _imagePicker = ImagePicker();
    _initializeConnectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((
      results,
    ) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isOnline = results.any((result) => result != ConnectivityResult.none);
      });
    });
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedItem = erpMenuItems[_selectedIndex];
    final session = SessionScope.of(context);
    final profile = session.profile!;
    final isWide = MediaQuery.sizeOf(context).width >= 1100;

    final sidebar = ErpSidebar(
      selectedIndex: _selectedIndex,
      items: erpMenuItems,
      onSelect: _selectIndex,
      profile: profile,
      onSignOut: session.signOut,
      inDrawer: !isWide,
    );

    final scaffold = Scaffold(
      backgroundColor: AppColors.canvas,
      drawer: isWide
          ? null
          : Drawer(
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              child: sidebar,
            ),
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: isWide
            ? IconButton(
                tooltip: _sidebarCollapsed ? 'Show menu' : 'Hide menu',
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    _sidebarCollapsed ? AppIcons.list : AppIcons.sidebarSimple,
                    key: ValueKey(_sidebarCollapsed),
                  ),
                ),
                onPressed: () =>
                    setState(() => _sidebarCollapsed = !_sidebarCollapsed),
              )
            : Builder(
                builder: (context) => IconButton(
                  tooltip: 'Menu',
                  icon: const Icon(AppIcons.list),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
        // On wide screens the crest is already in the sidebar.
        title: isWide
            ? null
            : Image.asset(
                'assets/images/francis-crest.png',
                height: 44,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
                semanticLabel: 'Francis Interior',
              ),
        actions: [
          if (!_isOnline) const _ConnectionStatusChip(isOnline: false),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Tooltip(
              message: 'Account',
              child: InkWell(
                key: _profileMenuKey,
                borderRadius: BorderRadius.circular(999),
                onTap: _openProfileActions,
                child: _ProfileAvatar(
                  imageBytes: _profileImageBytes,
                  radius: 17,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.heroTop, AppColors.canvas],
            ),
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1360),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  isWide ? 32 : 16,
                  isWide ? 28 : 18,
                  isWide ? 32 : 16,
                  isWide ? 24 : 12,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.topCenter,
                    children: [...previous, ?current],
                  ),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.015),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey('${selectedItem.id}-$_sectionVersion'),
                    child: _buildBody(selectedItem.id),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (!isWide) {
      return scaffold;
    }
    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          width: _sidebarCollapsed ? 76 : 264,
          child: Material(color: AppColors.sidebar, child: sidebar),
        ),
        Expanded(child: scaffold),
      ],
    );
  }

  Widget _buildBody(String sectionId) {
    return switch (sectionId) {
      'dashboard' => DashboardOverviewPage(onNavigate: _navigate),
      'customer' => const CustomerPage(),
      'contract' => ContractWorkspacePage(
        startWithCreate: _pendingAction == 'new-contract',
      ),
      'payment' => PaymentWorkspacePage(initialContractId: _pendingContractId),
      'commission' => const CommissionPage(),
      'materials' => const ComingSoonPage(
        title: 'Material Management',
        description:
            'List the materials each contract needs, such as boards, glass '
            'and hardware, before they are taken from stock or ordered.',
        phase: 'Phase 2',
        features: [
          'Material list per contract',
          'Check against warehouse stock',
          'Send shortages to a purchase order',
        ],
      ),
      'inventory' => const ComingSoonPage(
        title: 'Inventory',
        description:
            'See warehouse stock, reserve materials for projects and track '
            'every movement in and out.',
        phase: 'Phase 2',
        features: [
          'Stock levels by material',
          'Reserve stock for a contract',
          'Stock movement history',
        ],
      ),
      'purchase_order' => const ComingSoonPage(
        title: 'Purchase Orders',
        description:
            'Order missing materials from suppliers, approve the order and '
            'update stock when the goods arrive.',
        phase: 'Phase 2',
        features: [
          'Create a PO from missing materials',
          'PO approval',
          'Receive goods and update stock',
        ],
      ),
      'logistics' => const ComingSoonPage(
        title: 'Logistics & Delivery',
        description:
            'Plan deliveries and installation, and follow each project to '
            'handover.',
        phase: 'Phase 3',
        features: [
          'Delivery schedule',
          'Installation progress',
          'Project completion',
        ],
      ),
      'reports' => const ComingSoonPage(
        title: 'Reports',
        description:
            'Revenue, collections, commission and project performance over '
            'time.',
        phase: 'Phase 3',
        features: [
          'Monthly revenue and collections',
          'Commission by staff',
          'Export to Excel or PDF',
        ],
      ),
      _ => const ComingSoonPage(
        title: 'Settings',
        description: 'Manage staff accounts, roles and company preferences.',
        phase: 'Phase 3',
        features: ['Add staff and set roles', 'Company details', 'Preferences'],
      ),
    };
  }

  /// Opens another section from the dashboard, optionally with a contract.
  void _navigate(String sectionId, {String? contractId, String? action}) {
    final index = erpMenuItems.indexWhere((item) => item.id == sectionId);
    if (index < 0) {
      return;
    }
    setState(() {
      _selectedIndex = index;
      _pendingContractId = contractId;
      _pendingAction = action;
      _sectionVersion++;
    });
  }

  void _selectIndex(int index) {
    setState(() {
      _selectedIndex = index;
      _pendingContractId = null;
      _pendingAction = null;
    });
  }

  Future<void> _initializeConnectivity() async {
    final results = await _connectivity.checkConnectivity();
    if (!mounted) {
      return;
    }

    setState(() {
      _isOnline = results.any((result) => result != ConnectivityResult.none);
    });
  }

  Future<void> _openProfileActions() async {
    final session = SessionScope.of(context);
    final profile = session.profile!;
    final renderBox =
        _profileMenuKey.currentContext?.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;

    if (renderBox == null || overlay == null) {
      return;
    }

    final center = renderBox.localToGlobal(
      renderBox.size.center(Offset.zero),
      ancestor: overlay,
    );
    const anchorSize = 12.0;
    final anchorRect = Rect.fromCenter(
      center: center,
      width: anchorSize,
      height: anchorSize,
    );
    const cardWidth = 320.0;
    final left = (anchorRect.center.dx - cardWidth).clamp(
      16.0,
      overlay.size.width - cardWidth - 16.0,
    );
    final top = anchorRect.bottom + 14;

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Account actions',
      barrierColor: Colors.black.withValues(alpha: 0.18),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(dialogContext).pop(),
                ),
              ),
              Positioned(
                left: left,
                top: top,
                width: cardWidth,
                child: _ProfileActionCard(
                  imageBytes: _profileImageBytes,
                  name: profile.displayName,
                  subtitle: [
                    profile.role.label,
                    if (profile.department?.isNotEmpty ?? false)
                      profile.department!,
                  ].join(' · '),
                  onEditPhoto: _pickProfileImage,
                  onClose: () => Navigator.of(dialogContext).pop(),
                  onSignOut: () {
                    Navigator.of(dialogContext).pop();
                    session.signOut();
                  },
                ),
              ),
            ],
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
            alignment: Alignment.topRight,
            child: child,
          ),
        );
      },
    );
  }

  Future<void> _pickProfileImage() async {
    final file = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );

    if (file == null || !mounted) {
      return;
    }

    final bytes = await file.readAsBytes();
    if (!mounted) {
      return;
    }

    setState(() {
      _profileImageBytes = bytes;
    });
  }
}

class _ConnectionStatusChip extends StatelessWidget {
  const _ConnectionStatusChip({required this.isOnline});

  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final color = isOnline ? AppColors.success : AppColors.danger;
    final label = isOnline ? 'Online' : 'Offline';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.imageBytes, required this.radius});

  final Uint8List? imageBytes;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.ink,
      backgroundImage: imageBytes != null ? MemoryImage(imageBytes!) : null,
      child: imageBytes == null
          ? Icon(AppIcons.user, size: radius, color: AppColors.goldLight)
          : null,
    );
  }
}

class _ProfileActionCard extends StatelessWidget {
  const _ProfileActionCard({
    required this.imageBytes,
    required this.name,
    required this.subtitle,
    required this.onEditPhoto,
    required this.onClose,
    required this.onSignOut,
  });

  final Uint8List? imageBytes;
  final String name;
  final String subtitle;
  final VoidCallback onEditPhoto;
  final VoidCallback onClose;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 28,
            offset: Offset(0, 16),
          ),
        ],
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _ProfileAvatar(imageBytes: imageBytes, radius: 26),
                  Positioned(
                    right: -6,
                    bottom: -6,
                    child: InkWell(
                      onTap: onEditPhoto,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppColors.ink,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          AppIcons.camera,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.ink,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _ProfileActionButton(
                label: 'My Profile',
                icon: AppIcons.identificationCard,
                onTap: onClose,
              ),
              _ProfileActionButton(
                label: 'Settings',
                icon: AppIcons.slidersHorizontal,
                onTap: onClose,
              ),
              _ProfileActionButton(
                label: 'Support',
                icon: AppIcons.question,
                onTap: onClose,
              ),
              _ProfileActionButton(
                label: 'Sign Out',
                icon: AppIcons.signOut,
                onTap: onSignOut,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileActionButton extends StatelessWidget {
  const _ProfileActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
