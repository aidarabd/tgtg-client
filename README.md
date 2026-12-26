# TooGoodToGo mobile

Flutter apps for the [backend](https://github.com/aidarabd/tgtg-backend). One repo, one pub workspace:

```
packages/core/   API client, SMS sign-in, session, profile, addresses, translations (ru, en)
apps/buyer/      buyer app      (kg.quarks.tgtg.buyer)
apps/courier/    courier app    (kg.quarks.tgtg.courier)
```

The seller app is a web app and lives elsewhere.

## Setup

Flutter 3.50+ (Dart 3.14). From the repo root:

```bash
flutter pub get          # resolves the whole workspace
flutter analyze
(cd packages/core && flutter test)
(cd apps/buyer && flutter test)
(cd apps/courier && flutter test)
```

## Running against the local API

Start the backend (`dotnet run --project src/TooGoodToGo.Api` in the backend repo, port 5176). With
`Sms__Provider=Mock` every code is `123456`; with `Console` the code is printed in the API log.

```bash
cd apps/buyer
flutter run                        # Android emulator → http://10.0.2.2:5176, iOS simulator → http://localhost:5176
flutter run -d chrome              # needs the backend in Development (CORS allows localhost only there)
flutter run --dart-define=API_URL=https://staging.example.kg   # any other server
```

Debug Android builds allow plain `http` (see `android/app/src/debug/AndroidManifest.xml`); release builds need `https`.

## Live API test

`packages/core/test/live_api_test.dart` runs sign-up, profile, addresses, token refresh, a second app and logout
against a running backend. It creates a user with a random phone, so point the API at a throwaway database:

```bash
API_URL=http://localhost:5176 flutter test test/live_api_test.dart   # in packages/core; skipped without API_URL
```

## How sign-in works

1. `POST /api/auth/otp/request` sends the SMS code.
2. `POST /api/auth/otp/verify` with the app's role (Buyer or Courier). `user_not_found` or `role_not_registered`
   (the phone is registered in another app) → the sign-up screen, which sends the same code to `/api/auth/register`.
3. Tokens are kept in secure storage. The access token is refreshed 30 s before it expires, or once when the
   server rejects it; concurrent calls share one refresh because each refresh token works only once.
   A refused refresh signs the user out.
