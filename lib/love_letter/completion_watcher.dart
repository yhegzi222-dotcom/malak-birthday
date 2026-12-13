/// Watches the Love Letter page until the user has finished with it, then
/// calls [onComplete] exactly once and stops.
///
/// The page counts as finished when either:
///
///  * the final celebration paragraph (`#final`) is visible — the user
///    pressed YES; or
///  * the arrow has hit the envelope (`#target.is-hit`) and the LOVE
///    window has been closed again without pressing YES.
///
/// The two platform hosts read that state differently:
///
///  * **Android** evaluates the probe expression inside the WebView with
///    `runJavaScriptReturningResult`.
///
///  * **Flutter Web** — `webview_flutter_web` cannot evaluate JavaScript
///    through its controller (it throws `UnimplementedError`), so the web
///    implementation reads the state straight out of the same-origin
///    `<iframe>`'s DOM instead. See `completion_watcher_web.dart`.
library;

export 'completion_watcher_io.dart'
    if (dart.library.js_interop) 'completion_watcher_web.dart';
