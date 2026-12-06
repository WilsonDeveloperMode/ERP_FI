import 'package:erp_fi/theme/app_icons.dart';

import '../models/erp_menu_item.dart';

const erpMenuItems = <ErpMenuItem>[
  ErpMenuItem(
    id: 'dashboard',
    label: 'Dashboard',
    icon: AppIcons.squaresFour,
    selectedIcon: AppIcons.squaresFourFill,
    group: 'Overview',
  ),
  ErpMenuItem(
    id: 'customer',
    label: 'Customers',
    icon: AppIcons.users,
    selectedIcon: AppIcons.usersFill,
    group: 'Sales',
  ),
  ErpMenuItem(
    id: 'contract',
    label: 'Contracts',
    icon: AppIcons.fileText,
    selectedIcon: AppIcons.fileTextFill,
    group: 'Sales',
  ),
  ErpMenuItem(
    id: 'payment',
    label: 'Payments',
    icon: AppIcons.wallet,
    selectedIcon: AppIcons.walletFill,
    group: 'Sales',
  ),
  ErpMenuItem(
    id: 'commission',
    label: 'Commission',
    icon: AppIcons.percent,
    group: 'Sales',
  ),
  ErpMenuItem(
    id: 'materials',
    label: 'Materials',
    icon: AppIcons.shapes,
    group: 'Operations',
    isReady: false,
  ),
  ErpMenuItem(
    id: 'inventory',
    label: 'Inventory',
    icon: AppIcons.warehouse,
    group: 'Operations',
    isReady: false,
  ),
  ErpMenuItem(
    id: 'purchase_order',
    label: 'Purchase Orders',
    icon: AppIcons.shoppingCart,
    group: 'Operations',
    isReady: false,
  ),
  ErpMenuItem(
    id: 'logistics',
    label: 'Logistics',
    icon: AppIcons.truck,
    group: 'Operations',
    isReady: false,
  ),
  ErpMenuItem(
    id: 'reports',
    label: 'Reports',
    icon: AppIcons.chartLineUp,
    group: 'Insights',
    isReady: false,
  ),
  ErpMenuItem(
    id: 'settings',
    label: 'Settings',
    icon: AppIcons.gear,
    group: 'System',
    isReady: false,
  ),
];
