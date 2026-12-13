import 'dart:async';

import 'package:web/web.dart' as web;
import 'package:webview_flutter/webview_flutter.dart';

/// Polls the Love Letter page on Flutter Web.
///
/// `webview_flutter_web` throws `UnimplementedError` for
/// `runJavaScriptReturningResult`, but the embedded `<iframe>` is
/// same-origin with the Flutter document, so the finished state can be
/// read straight from its DOM.
///
/// The [controller] argument exists only so both implementations share one
/// signature — on web the iframe is found by its `love_letter` URL instead.
///
/// **Completion needs history, not a snapshot.** The final message being
/// visible is enough on its own, but "the arrow hit and the window is
/// closed" is only completion if the window was *previously seen open*:
/// between the arrow hitting and `openLetter()` flipping `aria-hidden`,
/// there is a gap where "hit + closed" is true far too early. Firing in
/// that gap released the page's pointer events while the LOVE window was
/// opening, freezing it — the NO button could not receive hover/tap and
/// never dodged (the reported bug). Tracking [windowHasOpened] across
/// ticks confines the check to a window that really opened and then
/// closed.
///
/// **Why input is released here:** Flutter web renders platform views as
/// real DOM elements *above* the Flutter canvas, so while the `<iframe>`
/// accepts pointer events, a real click on the Continue button (a Flutter
/// widget underneath) is swallowed by the page. The moment the experience
/// counts as finished the page no longer needs input, so its
/// `pointer-events` are switched off and clicks fall through to Flutter.
/// [setLoveLetterInput] hands them back when the user returns.
Timer watchLoveCompletion(
  WebViewController controller,
  void Function() onComplete,
) {
  /// Set once the LOVE window has actually been seen open — the memory that
  /// keeps the hit→open gap from counting as "opened and closed again".
  bool windowHasOpened = false;

  /// Set once the page has been seen *unanswered* (final message still
  /// hidden).
  ///
  /// "Back to First Page" reloads the document, and for a tick or two the
  /// frame can still be holding the document being replaced — the one with
  /// the final message on screen. Without this memory that stale document
  /// would read as a fresh completion and raise the Continue button over
  /// the bow-and-arrow screen the user just asked for. A page that starts
  /// unanswered (every first playthrough) arms on its very first tick, so
  /// the normal path is untouched.
  bool armed = false;

  return Timer.periodic(const Duration(milliseconds: 500), (timer) {
    try {
      final frames = web.document.querySelectorAll('iframe');
      for (var i = 0; i < frames.length; i++) {
        final frame = frames.item(i) as web.HTMLIFrameElement;
        if (!frame.src.contains('love_letter')) continue;

        final doc = frame.contentDocument;
        if (doc == null) continue; // still loading

        // Final celebration visible (the `hidden` attribute is removed) —
        // an answer, valid no matter what the window is doing, but only
        // once this watcher has seen the page unanswered (see [armed]).
        final finalEl = doc.getElementById('final');
        if (finalEl != null && !finalEl.hasAttribute('hidden')) {
          if (!armed) continue; // document being replaced — not ours
          frame.style.pointerEvents = 'none';
          timer.cancel();
          onComplete();
          return;
        }
        armed = true;

        final window = doc.getElementById('window');
        final isOpen = window != null &&
            window.getAttribute('aria-hidden') == 'false';
        if (isOpen) windowHasOpened = true; // remember it ever opened

        // The letter was opened and is closed again (closed via ✕ without
        // answering). Only meaningful once it has been open at least once —
        // see the hit→open gap note above.
        final target = doc.getElementById('target');
        if (windowHasOpened &&
            !isOpen &&
            target != null &&
            target.classList.contains('is-hit')) {
          frame.style.pointerEvents = 'none';
          timer.cancel();
          onComplete();
          return;
        }
      }
    } catch (_) {
      // Cross-origin or not ready yet — keep polling.
    }
  });
}

/// Enables (`true`) or disables (`false`) real pointer input on the Love
/// Letter `<iframe>` (web). Called with `false` when the experience is
/// finished — see [watchLoveCompletion] — and with `true` again when the
/// user comes back from the birthday experience, so the page stays fully
/// interactive there. A no-op on Android, where Flutter hit-testing
/// already gives its own widgets priority over the platform view.
void setLoveLetterInput(bool enabled) {
  try {
    final frames = web.document.querySelectorAll('iframe');
    for (var i = 0; i < frames.length; i++) {
      final frame = frames.item(i) as web.HTMLIFrameElement;
      if (!frame.src.contains('love_letter')) continue;
      frame.style.pointerEvents = enabled ? 'auto' : 'none';
    }
  } catch (_) {
    // No iframe (yet) — nothing to do.
  }
}
