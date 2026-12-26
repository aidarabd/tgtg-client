import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tgtg_core/tgtg_core.dart';

import 'fake_backend.dart';

void main() {
  late FakeBackend backend;
  late MemorySessionStore store;

  final tabs = [
    AppTab(
      path: '/home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: (t) => t.tabHome,
      builder: (c) =>
          Consumer(builder: (c, ref, _) => Scaffold(body: Text('Home of ${ref.watch(currentUserProvider).firstName}'))),
    ),
    profileTab(links: [addressesLink], routes: addressRoutes),
  ];

  Future<ProviderContainer> pumpApp(WidgetTester tester) async {
    final c = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            role: UserRole.buyer,
            appName: 'TGTG test',
            seedColor: Color(0xFF2E7D32),
            apiBaseUrl: 'http://api.test',
          ),
        ),
        sessionStoreProvider.overrideWithValue(store),
        deviceNameProvider.overrideWithValue(() async => null),
        apiClientProvider.overrideWith((ref) => ApiClient(baseUrl: 'http://api.test', store: store, adapter: backend)),
      ],
      retry: (_, _) => null,
    );
    addTearDown(c.dispose);
    await c.read(sessionProvider.notifier).restore();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: TgtgApp(tabs: tabs),
      ),
    );
    await tester.pumpAndSettle();
    return c;
  }

  /// pumpAndSettle never settles while the resend countdown ticks.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  setUp(() {
    backend = FakeBackend();
    store = MemorySessionStore();
  });

  testWidgets('new user: phone, code, sign-up, home, log out', (tester) async {
    backend.on(
      'POST /api/auth/otp/request',
      (_) => const FakeResponse(200, {'expiresInSeconds': 300, 'resendAfterSeconds': 60}),
    );
    backend.on('POST /api/auth/otp/verify', (_) => problem(404, 'user_not_found'));
    backend.on('POST /api/auth/register', (r) {
      final body = r.data as Map;
      return FakeResponse(201, authJson(isNewUser: true, user: userJson(firstName: body['firstName'] as String)));
    });
    backend.on('POST /api/auth/logout', (_) => const FakeResponse(204));

    await pumpApp(tester);
    expect(find.text('TGTG test'), findsOneWidget);

    // incomplete number is caught on the device
    await tester.enterText(find.byKey(const Key('phone')), '555 12');
    await tester.tap(find.byKey(const Key('getCode')));
    await tester.pumpAndSettle();
    expect(find.text('Enter the 9 digits of the number'), findsOneWidget);
    expect(backend.requests, isEmpty);

    await tester.enterText(find.byKey(const Key('phone')), '555123456');
    await tester.tap(find.byKey(const Key('getCode')));
    await settle(tester);
    expect(find.text('We sent a code to +996 555 123 456'), findsOneWidget);
    expect(find.textContaining('Resend in 6'), findsOneWidget);
    expect((backend.requests.single.data as Map)['phone'], '+996555123456');

    // six digits submit by themselves
    await tester.enterText(find.byKey(const Key('code')), '123456');
    await settle(tester);
    expect(find.text('Sign up'), findsWidgets);
    expect(find.textContaining('another of our apps'), findsNothing);

    // first name is required
    await tester.tap(find.byKey(const Key('register')));
    await tester.pump();
    expect(find.text('Enter your first name'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('firstName')), 'Aidar');
    await tester.tap(find.byKey(const Key('register')));
    await tester.pumpAndSettle();
    expect(find.text('Home of Aidar'), findsOneWidget);
    final reg = backend.calls('POST /api/auth/register').single.data as Map;
    expect(reg['code'], '123456');
    expect(reg['role'], 'Buyer');
    expect(store.session, isNotNull);

    // log out from the profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Log out'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsOneWidget);
    expect(store.session, isNull);
    expect(backend.calls('POST /api/auth/logout'), hasLength(1));
  });

  testWidgets('existing user: a wrong code, then the right one', (tester) async {
    backend.on(
      'POST /api/auth/otp/request',
      (_) => const FakeResponse(200, {'expiresInSeconds': 300, 'resendAfterSeconds': 0}),
    );
    backend.on(
      'POST /api/auth/otp/verify',
      (r) => (r.data as Map)['code'] == '111111' ? FakeResponse(200, authJson()) : problem(400, 'invalid_code'),
    );

    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('phone')), '555123456');
    await tester.tap(find.byKey(const Key('getCode')));
    await tester.pumpAndSettle();
    expect(find.text('Send a new code'), findsOneWidget, reason: 'resend is allowed right away');

    await tester.enterText(find.byKey(const Key('code')), '999999');
    await tester.pumpAndSettle();
    expect(find.text('Wrong code'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('code')), '111111');
    await tester.pumpAndSettle();
    expect(find.text('Home of Aidar'), findsOneWidget);
  });

  testWidgets('a user of another app is told the account is reused', (tester) async {
    backend.on(
      'POST /api/auth/otp/request',
      (_) => const FakeResponse(200, {'expiresInSeconds': 300, 'resendAfterSeconds': 0}),
    );
    backend.on('POST /api/auth/otp/verify', (_) => problem(404, 'role_not_registered'));

    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('phone')), '555123456');
    await tester.tap(find.byKey(const Key('getCode')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('code')), '123456');
    await tester.pumpAndSettle();

    expect(find.textContaining('another of our apps'), findsOneWidget);
  });

  testWidgets('addresses: add the first one, edit the profile', (tester) async {
    store.session = StoredSession(tokens(), user());
    final saved = <Map<String, dynamic>>[];
    backend.on('GET /api/users/me', (_) => FakeResponse(200, userJson()));
    backend.on(
      'GET /api/address-labels',
      (_) => const FakeResponse(200, [
        {'id': 'l-home', 'code': 'HOME', 'name': 'Home'},
        {'id': 'l-work', 'code': 'WORK', 'name': 'Work'},
        {'id': 'l-other', 'code': 'OTHER', 'name': 'Other'},
      ]),
    );
    backend.on('GET /api/users/me/addresses', (_) => FakeResponse(200, saved));
    backend.on('POST /api/users/me/addresses', (r) {
      final b = Map<String, dynamic>.from(r.data as Map);
      final a = {...b, 'id': 'a1', 'labelCode': 'HOME', 'isDefault': true};
      saved.add(a);
      return FakeResponse(201, a);
    });
    backend.on('PATCH /api/users/me', (r) {
      final b = r.data as Map;
      return FakeResponse(200, userJson(firstName: b['firstName'] as String, email: b['email'] as String?));
    });

    await pumpApp(tester);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My addresses'));
    await tester.pumpAndSettle();
    expect(find.text('No addresses yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('addAddress')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Home'));
    await tester.tap(find.byKey(const Key('saveAddress')));
    await tester.pump();
    expect(find.text('Enter the address'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('addressLine')), 'Chui 120');
    await tester.tap(find.byKey(const Key('saveAddress')));
    await tester.pumpAndSettle();
    expect((backend.calls('POST /api/users/me/addresses').single.data as Map)['labelId'], 'l-home');
    expect(find.text('Chui 120'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);

    // back to the profile, edit the name; an invalid email is caught first
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Personal details'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('firstName')), 'Aibek');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'not-an-email');
    await tester.tap(find.byKey(const Key('save')));
    await tester.pump();
    expect(find.text('Invalid email'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'aibek@example.kg');
    await tester.tap(find.byKey(const Key('save')));
    await tester.pumpAndSettle();
    expect(find.text('Aibek'), findsOneWidget);
    expect(store.session!.user.email, 'aibek@example.kg');
  });
}
