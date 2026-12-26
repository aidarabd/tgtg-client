import 'package:material_ui/material_ui.dart';
import 'package:tgtg_core/tgtg_core.dart';

import 'orders_screen.dart';

void main() => runTgtgApp(
  config: AppConfig(
    role: UserRole.courier,
    appName: 'TooGoodToGo Courier',
    seedColor: const Color(0xFF1565C0),
    apiBaseUrl: AppConfig.defaultApiBaseUrl(),
  ),
  tabs: courierTabs,
);

final courierTabs = [
  AppTab(
    path: '/orders',
    icon: Icons.delivery_dining_outlined,
    selectedIcon: Icons.delivery_dining,
    label: (t) => t.tabOrders,
    builder: (_) => const OrdersScreen(),
  ),
  profileTab(),
];
