# Workfolio Flutter project

## Settings implementation
- Account: profile details now sync with the backend; changing a password still needs the Better Auth change-password flow wired into the UI.
- Notifications: the notifications list is server-backed. Push and email delivery still need a notification service.
- Privacy: preferences are saved locally and synced to the backend; server-side visibility enforcement is still partial.
- Preferences: language, dark mode, and font size are persisted with SharedPreferences. Arabic locale and RTL direction are enabled; the Settings screens are translated, while other app screens still need full app-wide localization.
- Support: Help Center and About pages are available. Feedback is saved locally; sending it to the team is not wired yet.
- Account actions: logout ends the real backend session. Permanent account deletion is not wired yet.

## Run
1. Open this folder in VS Code.
2. Run `flutter pub get`.
3. Run `flutter run`.

The source references the `scale-variable` font family, but the font file was not included in the supplied source. Flutter uses the configured fallback.
