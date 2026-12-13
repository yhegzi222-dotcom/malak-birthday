import 'dart:async';

import 'package:webview_flutter/webview_flutter.dart';

/// Probe evaluated inside the birthday page — `true` once the user pressed
/// "Back to First Page" (see `assets/birthday/script.js`).
const String _probe =
    "!!(document.body&&document.body.getAttribute('data-back-to-first')==='true')";

/// Polls the page through the WebView's JavaScript bridge (Android/iOS).
///
/// Errors are swallowed while the page is still loading; the next tick
/// simply tries again.
Timer watchBirthdayBack(
  WebViewController controller,
  void Function() onBack,
) {
  bool inFlight = false;

  return Timer.periodic(const Duration(milliseconds: 500), (timer) async {
    if (inFlight) return;
    inFlight = true;
    try {
      final result = await controller.runJavaScriptReturningResult(_probe);
      // The bridge may hand back a real `bool` or its JSON string form.
      if (result == true ||
          '$result'.toLowerCase().replaceAll('"', '') == 'true') {
        timer.cancel();
        onBack();
      }
    } catch (_) {
      // Page not ready yet — keep polling.
    } finally {
      inFlight = false;
    }
  });
}
