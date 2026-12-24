# Workfolio Flutter app

Workfolio connects freelancers, hirers and companies. This repository is the
Flutter client; the REST/SSE backend lives in `../workfolio-server`.

## Platforms

- `android/` - release target.
- `web/` - static release target (hosted separately; the repo only produces
  the files).

There is no `ios/`, `macos/`, `linux/` or `windows/` runner checked in yet, so
those targets are not release-ready even though the Dart code is portable.

## Run

1. `flutter pub get`
2. `flutter run`

Useful build-time values:

- `--dart-define=WORKFOLIO_API_URL=https://...` overrides the API base URL
  (default: the deployed Workers URL in `lib/data/api_client.dart`).
- `--dart-define=GOOGLE_CLIENT_ID=...` enables Google sign-in.
- `--dart-define=SENTRY_DSN=https://...` enables Sentry crash reporting. With
  no DSN the reporter is a no-op (debug builds still print to the console).
- `--dart-define=SENTRY_ENVIRONMENT=...` sets the Sentry environment. Default
  is the build mode: `debug`, `profile` or `release`.
- `--dart-define=SENTRY_RELEASE=...` sets the Sentry release name (optional).
  Performance tracing is sampled at 1.0 in debug/profile and 0.1 in release.

## What is wired

- **Account**: profile details sync with the backend. Password change is wired
  to Better Auth (`/api/auth/change-password`), and permanent account deletion
  calls `/api/v1/me/delete-account` (the password field is optional when the
  account has one).
- **Notifications**: the notifications list is server-backed. Push and email
  delivery still need a notification service.
- **Privacy**: preferences are saved locally and synced to the backend;
  server-side visibility enforcement is still partial.
- **Preferences**: language, dark mode and font size use SharedPreferences.
  Arabic locale and RTL direction are enabled; UI copy comes from the ARB
  resources (see Localization).
- **Support**: Help Center and About pages exist. Feedback is sent to
  `/api/v1/feedback`; when the request fails it is saved on the device so it is
  not lost.
- **Account actions**: logout ends the real backend session.

## Screen structure

Large screens are split by responsibility:

- `lib/screens/admin_screen.dart` is the admin shell (`AdminPage`, queue
  navigation and access guard). Each moderation queue lives in
  `lib/screens/admin/` (`verification_queue.dart`, `reports_queue.dart`,
  `feedback_queue.dart`, `disputes_queue.dart`, `payouts_queue.dart`,
  `safety_queue.dart`, `consultations_queue.dart`, `users_queue.dart`) with
  shared dialogs and table pieces in `shared.dart`.
- `lib/screens/payments_screen.dart` keeps the payment entry points.
  `lib/screens/payments/` holds the checkout and sponsor dialogs, the payment
  center, summary/subscription/sponsorship/payout/transaction cards and the
  payout dialogs.
- `lib/screens/profile_screen.dart` is the profile page state and layout.
  `lib/screens/profile/` holds the header card, activity card, portfolio
  section, edit dialog, verification card and company subscription card.
- `lib/screens/jobs_screen.dart` is the jobs page state, loading and sliver
  layout. `lib/screens/jobs/` holds the job card, details sheet, filters sheet,
  application prompt/sheet and saved opportunities sheet.

Feed, jobs and search scroll through `SliverPageFrame`
(`CustomScrollView` + `SliverList.builder`) so long result lists only build the
rows near the viewport. Admin queues keep their existing layout.

## Localization

UI copy is moving from inline English literals to Flutter's generated
localizations. The resources live in `lib/l10n/app_en.arb` (template) and
`lib/l10n/app_ar.arb`; `l10n.yaml` points `gen-l10n` at that directory, and
`pubspec.yaml` has `flutter: generate: true`.

Workflow:

1. Add or change a message in `app_en.arb` (and its Arabic text in
   `app_ar.arb`).
2. Run `flutter gen-l10n` (or `flutter pub get`, which also regenerates).
3. Use `context.l10n.<message>` in code. `AppText` is a plain `Text`
   wrapper; it does not translate literals.

The generated `lib/l10n/app_localizations*.dart` files are checked in so a
fresh checkout analyzes and tests without a generation step. `context.l10n`
falls back to English when the widget tree has no localizations delegate
(isolated widgets and unit tests).

Migrated to the ARB resources:

- Navigation and top bar labels/tooltips.
- Shared widget controls (follow, save, repost, like, comments, translation
  toggles).
- The Settings page and its dialogs (account, security, help, feedback,
  about, delete account).
- Auth: sign-in/sign-up, password reset, company access, and the terms
  screens.
- Common empty, error and loading states (`Retry`, `Loading...`,
  `Could not reach the server.`, `No jobs found`, and similar).
- Feed, jobs, search, profile/talent profile, messages, notifications and
  push devices, payments (checkout, payouts, subscriptions, transactions),
  admin moderation queues, the company dashboard, hiring, consultations,
  workspace/dispute/team-contract screens, saved lists and opportunity
  forms.
- The profile-completion onboarding flow, including the company document
  fields.

Composite strings built around server data are ARB messages with ICU
placeholders (for example `Deadline: {date}` or `Commission {amount}`), and
server enum values (offer, workspace, dispute, payment, subscription,
application, verification, report, feedback, payout and contract stages) are
mapped to ARB keys by `lib/l10n/enum_labels.dart`. Unknown enum values fall
back to the raw server value; server-provided free text is never translated.

Remaining English:

- Server-provided content: names, job and project titles, message bodies,
  organization data, raw API error messages and unknown enum values.
- Platform-generated strings from Flutter and `package:intl` (date pickers,
  text selection menus, formatted dates and numbers).

Dates, times, numbers and EGP amounts are formatted with `package:intl`
(`DateFormat`, `NumberFormat`) using the active locale in notifications,
payments, jobs and workspace screens.

## Token storage

The bearer token is persisted through `TokenStore`
(`lib/data/token_store.dart`). `main()` installs `TokenStore.platform()`:

- **Android, iOS and desktop**: `SecureTokenStore` using
  `flutter_secure_storage` (Android Keystore-backed storage, iOS Keychain).
- **Web**: `SharedPreferencesTokenStore` is the documented fallback. On web
  that is `localStorage`, so any script running on the page can read the token.
  Keep the CSP below strict and sessions short; move web sessions to an
  httpOnly cookie when the backend supports it.

Unit tests keep the SharedPreferences fallback and never touch the secure
storage platform channel. Tokens are never printed or shown in errors.
Existing installs that stored the token in SharedPreferences sign in once more
after upgrading to secure storage.

## Push notifications

The backend sends FCM pushes and stores tokens per device (`/me/devices`).
The client plugs Firebase in through `PushTokenAdapter`
(`lib/data/push_token.dart`): after sign-in `AccountStore.refreshFromServer`
calls `start()` (initialize Firebase once, request notification permission,
register the FCM token, re-register on token refresh), and sign-out calls
`stop()` (`DELETE /api/v1/me/devices/{token}`).

Client setup:

1. **Android**: put `google-services.json` in `android/app/`. It is
   git-ignored - never commit it. The `com.google.gms.google-services` Gradle
   plugin is declared in `android/settings.gradle.kts` and applied in
   `android/app/build.gradle.kts` when that file exists, so builds without it
   still compile and pushes stay disabled.
2. **iOS**: add an iOS runner and put `GoogleService-Info.plist` in
   `ios/Runner/` (also git-ignored). The repository has no iOS runner yet.
3. `flutter pub get`, then run on a device with Google Play services (needed
   for FCM on Android emulators too).

Web and desktop builds keep the no-op stub
(`lib/data/firebase_push_stub.dart`). Web push additionally needs a VAPID key,
a Firebase web app config and a service worker
(`firebase-messaging-sw.js`); none are wired yet.

Server: the Worker needs the Firebase service-account values as secrets:
`FCM_PROJECT_ID`, `FCM_CLIENT_EMAIL`, `FCM_PRIVATE_KEY` - in `.dev.vars`
locally or passed with `cf deploy --secrets-file`. Never commit the
service-account JSON.

## Android release builds

Application ID, namespace and Kotlin package are `com.workfolio.app`; the app
label is `Workfolio`; `android.permission.INTERNET` is declared in the main
manifest so release builds can reach the API.

Release signing is opt-in. Create an upload keystore (once):

```powershell
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 `
  -validity 10000 -alias upload
```

Then add `android/key.properties`:

```properties
storePassword=<keystore password>
keyPassword=<key password>
keyAlias=upload
storeFile=C:/path/to/upload-keystore.jks
```

`storeFile` is resolved relative to `android/app/` unless it is absolute. Use
forward slashes (or escaped `\\`) because Java properties treats `\` as an
escape character.
`android/key.properties`, `*.jks` and `*.keystore` are git-ignored - never
commit the keystore or its passwords.

With `key.properties` present, `flutter build appbundle --release` signs with
that key. Without it, release builds fall back to the debug key so
`flutter run --release` still works; a debug-signed build must never be
published.

## Web hosting and CSP

`web/index.html` and `web/manifest.json` carry the Workfolio name,
description, theme color (`#0f357d`) and background color (`#f4f8fc`).

The repository only produces static files, so security headers belong to the
host. Recommended starting CSP (adjust `connect-src` if the API origin
changes, and add Google origins when Google sign-in is enabled):

```text
Content-Security-Policy: default-src 'self'; script-src 'self' 'wasm-unsafe-eval'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob: https:; media-src 'self'; connect-src 'self' https://workfolio-server.seifsheikhelarab.workers.dev; font-src 'self' data:; worker-src 'self' blob:; manifest-src 'self'; object-src 'none'; base-uri 'self'; frame-ancestors 'none'
```

For Cloudflare Pages, that is a `_headers` file next to the built output:

```text
/*
  Content-Security-Policy: default-src 'self'; script-src 'self' 'wasm-unsafe-eval'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob: https:; media-src 'self'; connect-src 'self' https://workfolio-server.seifsheikhelarab.workers.dev; font-src 'self' data:; worker-src 'self' blob:; manifest-src 'self'; object-src 'none'; base-uri 'self'; frame-ancestors 'none'
```

`'wasm-unsafe-eval'` and `'unsafe-inline'` are required by the Flutter web
runtime; tighten them again when the engine allows it.

## Error reporting

`ErrorReporter` (`lib/data/error_reporter.dart`) is the crash-reporting seam.
`main()` routes `FlutterError.onError` and `PlatformDispatcher.instance.onError`
through it. When `--dart-define=SENTRY_DSN=...` is set, a `SentryErrorReporter`
sends uncaught errors to Sentry (and mirrors them to the console in debug);
without a DSN it is a no-op except for the console output. `ConsoleErrorReporter`
prints structured details in debug and only the context and error type in
release.

Uploading symbolicated stack traces (web source maps, Android symbols) needs a
`SENTRY_AUTH_TOKEN` in the build environment. Without it errors still reach
Sentry, but their stack traces stay unsymbolized.

## Tests and CI

- `flutter test` - widget and API contract tests with `MockClient`.
- `flutter analyze` - no errors, warnings or infos.
- `dart format --set-exit-if-changed lib test`.

`.github/workflows/ci.yml` runs formatting, analysis, tests and
`flutter build web --release` on the stable Flutter channel. It also has an
Android job that sets up Java 17 and runs `flutter build apk --debug`; debug
builds use the debug key, so no signing secrets are required.

## Known gaps

- Web bearer tokens live in `localStorage` (see Token storage).
- Crash reporting needs a `SENTRY_DSN` at build time; without one it only
  reaches the console.
- Web push still needs a VAPID key, a service worker and Firebase web config;
  email notification delivery needs a service.
- Server-side privacy visibility enforcement is partial.
- Server-provided content stays English in Arabic (see Localization).
- The source references the `scale-variable` font family, but the font file is
  not included; Flutter uses the configured fallback.
- Android release signing must be configured with a real upload key before a
  store release.
