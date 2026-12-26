import 'package:material_ui/material_ui.dart';
import 'package:tgtg_core/tgtg_core.dart';

import 'home_screen.dart';

void main() => runTgtgApp(
  config: AppConfig(
    role: UserRole.buyer,
    appName: 'TooGoodToGo',
    seedColor: const Color(0xFF2E7D32),
    apiBaseUrl: AppConfig.defaultApiBaseUrl(),
  ),
  tabs: buyerTabs,
);

final buyerTabs = [
  AppTab(
    path: '/home',
    icon: Icons.storefront_outlined,
    selectedIcon: Icons.storefront,
    label: (t) => t.tabHome,
    builder: (_) => const HomeScreen(),
  ),
  profileTab(links: [addressesLink], routes: addressRoutes),
];
