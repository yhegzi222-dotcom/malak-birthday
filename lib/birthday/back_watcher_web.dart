import 'dart:async';

import 'package:web/web.dart' as web;
import 'package:webview_flutter/webview_flutter.dart';

/// Polls the birthday page on Flutter Web.
///
/// `webview_flutter_web` throws `UnimplementedError` for
/// `runJavaScriptReturningResult`, but the embedded `<iframe>` is
/// same-origin with the Flutter document, so the "Back to First Page"
/// flag can be read straight from its DOM.
///
/// The [controller] argument exists only so both implementations share one
/// signature — on web the iframe is found by its `birthday` URL instead.
Timer watchBirthdayBack(
  WebViewController controller,
  void Function() onBack,
) {
  return Timer.periodic(const Duration(milliseconds: 500), (timer) {
    try {
      final frames = web.document.querySelectorAll('iframe');
      for (var i = 0; i < frames.length; i++) {
        final frame = frames.item(i) as web.HTMLIFrameElement;
        if (!frame.src.contains('birthday')) continue;

        final doc = frame.contentDocument;
        if (doc == null) continue; // still loading

        if (doc.body?.getAttribute('data-back-to-first') == 'true') {
          timer.cancel();
          onBack();
          return;
        }
      }
    } catch (_) {
      // Cross-origin or not ready yet — keep polling.
    }
  });
}
