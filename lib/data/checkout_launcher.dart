import 'checkout_launcher_stub.dart'
    if (dart.library.js_interop) 'checkout_launcher_web.dart'
    as platform;

/// Opens a provider checkout URL outside the app.
typedef CheckoutLauncher = bool Function(String url);

/// Returns false when the platform has no way to open a browser link, so the
/// caller can show the URL for the user to copy instead.
bool openExternalUrl(String url) => platform.openExternalUrl(url);
