/// Watches the birthday page for the user pressing **Back to First Page**
/// on the full-screen message scene, then calls [onBack] exactly once and
/// stops. The button lives inside the page (`backToFirstPage()` in
/// `assets/birthday/script.js`), which only sets a flag — the two platform
/// hosts read that flag differently:
///
///  * **Android** evaluates it inside the WebView with
///    `runJavaScriptReturningResult`.
///
///  * **Flutter Web** — `webview_flutter_web` cannot evaluate JavaScript
///    through its controller (it throws `UnimplementedError`), so the web
///    implementation reads the flag straight out of the same-origin
///    `<iframe>`'s DOM instead. See `back_watcher_web.dart`.
///
/// The same polling design as `lib/love_letter/completion_watcher.dart`,
/// deliberately: polling needs no JS→Flutter channel, which keeps the
/// behaviour identical on Android and on the web.
library;

export 'back_watcher_io.dart'
    if (dart.library.js_interop) 'back_watcher_web.dart';
