import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tgtg_courier/main.dart';
import 'package:tgtg_core/tgtg_core.dart';

void main() {
  Future<void> pump(WidgetTester tester, MemorySessionStore store) async {
    final c = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            role: UserRole.courier,
            appName: 'TooGoodToGo Courier',
            seedColor: Color(0xFF000000),
            apiBaseUrl: 'http://127.0.0.1:1',
          ),
        ),
        sessionStoreProvider.overrideWithValue(store),
      ],
      retry: (_, _) => null,
    );
    addTearDown(c.dispose);
    await c.read(sessionProvider.notifier).restore();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: TgtgApp(tabs: courierTabs),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('signed out: the login screen', (tester) async {
    await pump(tester, MemorySessionStore());
    expect(find.text('TooGoodToGo Courier'), findsOneWidget);
    expect(find.text('Get code'), findsOneWidget);
  });

  testWidgets('signed in: the tabs', (tester) async {
    final now = DateTime.now();
    final store = MemorySessionStore(
      StoredSession(
        Tokens(
          accessToken: 'a',
          accessExpiresAt: now.add(const Duration(minutes: 30)),
          refreshToken: 'r',
          refreshExpiresAt: now.add(const Duration(days: 30)),
        ),
        const User(id: 'u1', phone: '+996555123456', roles: [UserRole.courier], firstName: 'Aidar'),
      ),
    );
    await pump(tester, store);
    expect(find.text('Hello, Aidar!'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('+996 555 123 456'), findsOneWidget);
    expect(find.text('My addresses'), findsNothing, reason: 'couriers have no delivery addresses');
  });
}
