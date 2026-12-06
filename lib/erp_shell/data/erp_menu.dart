import 'package:flutter/material.dart';

import '../models/erp_menu_item.dart';

const erpMenuItems = <ErpMenuItem>[
  ErpMenuItem(
    id: 'dashboard',
    label: 'Dashboard',
    icon: Icons.space_dashboard_outlined,
    selectedIcon: Icons.space_dashboard_rounded,
    group: 'Overview',
  ),
  ErpMenuItem(
    id: 'customer',
    label: 'Customers',
    icon: Icons.people_outline_rounded,
    selectedIcon: Icons.people_rounded,
    group: 'Sales',
  ),
  ErpMenuItem(
    id: 'contract',
    label: 'Contracts',
    icon: Icons.description_outlined,
    selectedIcon: Icons.description_rounded,
    group: 'Sales',
  ),
  ErpMenuItem(
    id: 'payment',
    label: 'Payments',
    icon: Icons.account_balance_wallet_outlined,
    selectedIcon: Icons.account_balance_wallet_rounded,
    group: 'Sales',
  ),
  ErpMenuItem(
    id: 'commission',
    label: 'Commission',
    icon: Icons.percent_rounded,
    group: 'Sales',
  ),
  ErpMenuItem(
    id: 'materials',
    label: 'Materials',
    icon: Icons.category_outlined,
    group: 'Operations',
    isReady: false,
  ),
  ErpMenuItem(
    id: 'inventory',
    label: 'Inventory',
    icon: Icons.warehouse_outlined,
    group: 'Operations',
    isReady: false,
  ),
  ErpMenuItem(
    id: 'purchase_order',
    label: 'Purchase Orders',
    icon: Icons.shopping_cart_checkout_outlined,
    group: 'Operations',
    isReady: false,
  ),
  ErpMenuItem(
    id: 'logistics',
    label: 'Logistics',
    icon: Icons.local_shipping_outlined,
    group: 'Operations',
    isReady: false,
  ),
  ErpMenuItem(
    id: 'reports',
    label: 'Reports',
    icon: Icons.insights_outlined,
    group: 'Insights',
    isReady: false,
  ),
  ErpMenuItem(
    id: 'settings',
    label: 'Settings',
    icon: Icons.settings_outlined,
    group: 'System',
    isReady: false,
  ),
];
