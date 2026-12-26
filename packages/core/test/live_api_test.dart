/// Runs the real flow against a running backend with the Mock SMS provider (every code is 123456):
///
///   API_URL=http://localhost:5176 flutter test test/live_api_test.dart
///
/// Creates a user with a random phone: use a throwaway database. Skipped without API_URL.
/// Waits out Otp:ResendInterval once (60 s by default; run the API with Otp__ResendInterval=00:00:02 to speed up).
@TestOn('vm')
library;

import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tgtg_core/tgtg_core.dart';

final apiUrl = Platform.environment['API_URL'];
const mockCode = '123456';

void main() {
  final phone = '+996700${Random().nextInt(900000) + 100000}';

  ProviderContainer app(UserRole role, MemorySessionStore store) {
    final c = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          AppConfig(role: role, appName: 'live', seedColor: const Color(0xFF000000), apiBaseUrl: apiUrl!),
        ),
        sessionStoreProvider.overrideWithValue(store),
        deviceNameProvider.overrideWithValue(() async => 'live test'),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test(
    'sign-up, profile, addresses, refresh, second app, logout',
    () async {
      // buyer app: new phone → sign-up
      final buyerStore = MemorySessionStore();
      final buyer = app(UserRole.buyer, buyerStore);
      final session = buyer.read(sessionProvider.notifier);

      final sent = await session.requestCode(phone);
      expect(sent.resendAfterSeconds, greaterThan(0));
      expect(await session.verify(phone, mockCode), LoginOutcome.newAccount);
      await session.register(phone: phone, code: mockCode, firstName: 'Live', lastName: 'Test');
      final me = (buyer.read(sessionProvider) as SignedIn).user;
      expect(me.phone, phone);
      expect(me.roles, [UserRole.buyer]);

      // profile
      final profile = buyer.read(profileApiProvider);
      final updated = await profile.update(firstName: 'Live2', email: 'live@example.kg');
      expect(updated.firstName, 'Live2');
      expect(updated.lastName, isNull, reason: 'PATCH replaces all fields');
      await expectLater(
        profile.update(firstName: 'x', email: 'bad'),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'invalid_email')),
      );

      // addresses
      final labels = await profile.addressLabels();
      expect(labels.map((l) => l.code), ['HOME', 'WORK', 'OTHER']);
      final home = await profile.addAddress(
        AddressInput(addressLine: 'Chui 120', labelId: labels.first.id, entranceComment: 'Подъезд 2'),
      );
      expect(home.isDefault, isTrue, reason: 'the first address is the default');
      final work = await profile.addAddress(
        AddressInput(addressLine: 'Manas 40', labelId: labels[1].id, isDefault: true),
      );
      final list = await profile.addresses();
      expect(list.first.id, work.id, reason: 'default first');
      expect(list.where((a) => a.isDefault), hasLength(1));
      await profile.deleteAddress(work.id);
      expect((await profile.addresses()).single.isDefault, isTrue, reason: 'the other one became default');

      // refresh: a client whose clock is an hour ahead sees the access token as expired
      final skewed = ApiClient(
        baseUrl: apiUrl!,
        store: buyerStore,
        clock: () => DateTime.now().add(const Duration(hours: 1)),
      )..resumeSession((await buyerStore.read())!);
      final before = buyerStore.session!.tokens.refreshToken;
      await ProfileApi(skewed).me();
      expect(buyerStore.session!.tokens.refreshToken, isNot(before), reason: 'rotated');

      // the old refresh token no longer works
      final stale =
          ApiClient(
            baseUrl: apiUrl!,
            store: MemorySessionStore(),
            clock: () => DateTime.now().add(const Duration(hours: 1)),
          )..resumeSession(
            StoredSession(
              Tokens(
                accessToken: 'x',
                accessExpiresAt: DateTime.now(),
                refreshToken: before,
                refreshExpiresAt: DateTime.now().add(const Duration(days: 1)),
              ),
              me,
            ),
          );
      await expectLater(
        ProfileApi(stale).me(),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', ApiException.sessionExpired)),
      );

      // courier app with the same phone: the account exists, sign-up adds the role
      final courier = app(UserRole.courier, MemorySessionStore());
      final cs = courier.read(sessionProvider.notifier);
      // a new code is needed (the buyer's one was used); wait out the resend interval if the server asks
      try {
        await cs.requestCode(phone);
      } on ApiException catch (e) {
        expect(e.code, 'too_many_requests');
        await Future<void>.delayed(Duration(seconds: (e.retryAfterSeconds ?? 60) + 1));
        await cs.requestCode(phone);
      }
      expect(await cs.verify(phone, mockCode), LoginOutcome.existingAccount);
      await cs.register(phone: phone, code: mockCode, firstName: 'Ignored');
      final both = (courier.read(sessionProvider) as SignedIn).user;
      expect(both.roles, containsAll([UserRole.buyer, UserRole.courier]));
      expect(both.firstName, 'Live2', reason: 'existing profile fields are kept');

      // logout ends the server session too
      final refresh = buyerStore.session!.tokens.refreshToken;
      await session.logout();
      expect(buyer.read(sessionProvider), isA<SignedOut>());
      final revoked =
          ApiClient(
            baseUrl: apiUrl!,
            store: MemorySessionStore(),
            clock: () => DateTime.now().add(const Duration(hours: 1)),
          )..resumeSession(
            StoredSession(
              Tokens(
                accessToken: 'x',
                accessExpiresAt: DateTime.now(),
                refreshToken: refresh,
                refreshExpiresAt: DateTime.now().add(const Duration(days: 1)),
              ),
              me,
            ),
          );
      await expectLater(ProfileApi(revoked).me(), throwsA(isA<ApiException>()));
    },
    skip: apiUrl == null ? 'set API_URL to run against a live backend' : false,
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
