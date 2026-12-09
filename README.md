# Workfolio Flutter project

## Settings implementation
- Account: editable profile details are saved locally; password form validates input but real password changes require an authentication provider.
- Notifications: preferences are saved locally. Actual push/email delivery requires Firebase or another notification service.
- Privacy: visibility preferences are saved locally. Enforcing visibility for other users requires backend/API support.
- Preferences: language, dark mode, and font size are persisted with SharedPreferences. Arabic locale and RTL direction are enabled; the Settings screens are translated, while other app screens still need full app-wide localization.
- Support: Help Center and About pages are available. Feedback is saved locally; sending it to a team requires a backend/email integration.
- Account actions: logout and permanent account deletion require a real authentication/account backend. The UI explicitly avoids pretending these server-side actions have happened.

## Run
1. Open this folder in VS Code.
2. Run `flutter pub get`.
3. Run `flutter run`.

The source references the `scale-variable` font family, but the font file was not included in the supplied source. Flutter uses the configured fallback.
