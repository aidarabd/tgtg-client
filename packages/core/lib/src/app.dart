import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'auth/session.dart';
import 'config.dart';
import 'l10n/core_localizations.dart';
import 'models.dart';
import 'ui/address_screens.dart';
import 'ui/login_screens.dart';
import 'ui/profile_screens.dart';
import 'ui/theme.dart';

/// A bottom navigation tab. Its screens live under [path].
class AppTab {
  const AppTab({
    required this.path,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.builder,
    this.routes = const [],
  });

  final String path;
  final IconData icon;
  final IconData selectedIcon;
  final String Function(CoreLocalizations t) label;
  final WidgetBuilder builder;
  final List<RouteBase> routes;
}

/// The profile tab: personal details, plus [links] and their [routes] (relative to /profile).
AppTab profileTab({List<ProfileLink> links = const [], List<RouteBase> routes = const []}) => AppTab(
  path: '/profile',
  icon: Icons.person_outline,
  selectedIcon: Icons.person,
  label: (t) => t.tabProfile,
  builder: (_) => ProfileScreen(links: links),
  routes: [
    GoRoute(path: 'edit', builder: (_, _) => const EditProfileScreen()),
    ...routes,
  ],
);

/// /profile/addresses with add and edit, for apps whose users have delivery addresses.
final addressesLink = ProfileLink(
  icon: Icons.location_on_outlined,
  title: (t) => t.addressesTitle,
  path: '/profile/addresses',
);

final List<RouteBase> addressRoutes = [
  GoRoute(
    path: 'addresses',
    builder: (_, _) => const AddressesScreen(),
    routes: [
      GoRoute(path: 'new', builder: (_, _) => const AddressFormScreen()),
      GoRoute(
        path: 'edit',
        redirect: (_, s) => s.extra is Address ? null : '/profile/addresses',
        builder: (_, s) => AddressFormScreen(address: s.extra! as Address),
      ),
    ],
  ),
];

GoRouter buildAppRouter({
  required List<AppTab> tabs,
  required bool Function() isSignedIn,
  required Listenable refresh,
}) {
  final home = tabs.first.path;
  return GoRouter(
    initialLocation: home,
    refreshListenable: refresh,
    redirect: (_, state) {
      final atLogin = state.matchedLocation.startsWith('/login');
      if (!isSignedIn()) return atLogin ? null : '/login';
      return atLogin ? home : null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, _) => const PhoneScreen(),
        routes: [
          // the arguments are lost on a browser reload: start over
          GoRoute(
            path: 'code',
            redirect: (_, s) => s.extra is CodeArgs ? null : '/login',
            builder: (_, s) => CodeScreen(args: s.extra! as CodeArgs),
          ),
          GoRoute(
            path: 'register',
            redirect: (_, s) => s.extra is RegisterArgs ? null : '/login',
            builder: (_, s) => RegisterScreen(args: s.extra! as RegisterArgs),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => _TabsShell(shell: shell, tabs: tabs),
        branches: [
          for (final tab in tabs)
            StatefulShellBranch(
              routes: [GoRoute(path: tab.path, builder: (c, _) => tab.builder(c), routes: tab.routes)],
            ),
        ],
      ),
    ],
  );
}

class _TabsShell extends StatelessWidget {
  const _TabsShell({required this.shell, required this.tabs});

  final StatefulNavigationShell shell;
  final List<AppTab> tabs;

  @override
  Widget build(BuildContext context) {
    final t = CoreLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          for (final tab in tabs)
            NavigationDestination(icon: Icon(tab.icon), selectedIcon: Icon(tab.selectedIcon), label: tab.label(t)),
        ],
      ),
    );
  }
}

/// Starts an app: restores the saved session, then shows the login or the first tab.
Future<void> runTgtgApp({required AppConfig config, required List<AppTab> tabs}) async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer(
    overrides: [appConfigProvider.overrideWithValue(config)],
    // API errors are shown with a retry button; no silent automatic retries
    retry: (_, _) => null,
  );
  await container.read(sessionProvider.notifier).restore();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: TgtgApp(tabs: tabs),
    ),
  );
}

class TgtgApp extends ConsumerStatefulWidget {
  const TgtgApp({super.key, required this.tabs});

  final List<AppTab> tabs;

  @override
  ConsumerState<TgtgApp> createState() => _TgtgAppState();
}

class _TgtgAppState extends ConsumerState<TgtgApp> {
  final _sessionChanged = ValueNotifier(0);
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    ref.listenManual(sessionProvider, (_, _) => _sessionChanged.value++);
    _router = buildAppRouter(
      tabs: widget.tabs,
      isSignedIn: () => ref.read(sessionProvider) is SignedIn,
      refresh: _sessionChanged,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _sessionChanged.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appConfigProvider);
    return MaterialApp.router(
      title: config.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(config.seedColor),
      darkTheme: buildTheme(config.seedColor, brightness: Brightness.dark),
      routerConfig: _router,
      localizationsDelegates: CoreLocalizations.localizationsDelegates,
      // Russian first: it is used when the phone's language is not supported (e.g. Kyrgyz)
      supportedLocales: const [Locale('ru'), Locale('en')],
    );
  }
}
