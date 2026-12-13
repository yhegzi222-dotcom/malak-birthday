import 'dart:async';

import 'package:webview_flutter/webview_flutter.dart';

/// Probe evaluated inside the Love Letter page.
///
/// Returns a small state string instead of a bare boolean, because the
/// completion check needs one piece of history a single evaluation cannot
/// know: whether the LOVE window has ever been *opened*.
///
///  * `final`      — the final message is visible (answered "YES").
///  * `open`       — the LOVE window is open right now.
///  * `hit-closed` — the arrow hit the envelope but the window is closed.
///  * `idle`       — nothing notable yet.
///
/// **Why the states matter (the escaping-NO bug):** right after the arrow
/// hits, there is a short gap before `openLetter()` flips `aria-hidden` to
/// `"false"`. A bare "hit + window closed" boolean matched that gap and
/// declared completion early — which released the page's pointer events and
/// froze the whole LOVE window: the NO button could no longer receive hover
/// or tap, so it never dodged. Requiring a prior `open` state makes the
/// check fire only for a window that really opened and was then closed
/// (or for the final message itself).
const String _probe = "(function(){try{"
    "var w=document.getElementById('window');"
    "var f=document.getElementById('final');"
    "if(f&&!f.hidden)return 'final';"
    "if(w&&w.getAttribute('aria-hidden')==='false')return 'open';"
    "var t=document.getElementById('target');"
    "if(t&&t.classList.contains('is-hit'))return 'hit-closed';"
    "return 'idle';"
    "}catch(e){return 'idle';}})()";

/// Polls the page through the WebView's JavaScript bridge (Android/iOS).
///
/// Errors are swallowed while the page is still loading; the next tick
/// simply tries again.
Timer watchLoveCompletion(
  WebViewController controller,
  void Function() onComplete,
) {
  bool inFlight = false;

  /// Set once the LOVE window has actually been seen open — the memory that
  /// keeps the hit→open gap from counting as "opened and closed again".
  bool windowHasOpened = false;

  /// Set once the page has been seen *unanswered* (probe not `final`).
  ///
  /// "Back to First Page" reloads the document, and for a tick or two the
  /// WebView can still be answering from the document being replaced — the
  /// one with the final message on screen. Without this memory that stale
  /// answer would count as a fresh completion and raise the Continue button
  /// over the bow-and-arrow screen the user just asked for. A page that
  /// starts unanswered arms on its first successful probe, so every normal
  /// playthrough is untouched.
  bool armed = false;

  return Timer.periodic(const Duration(milliseconds: 500), (timer) async {
    if (inFlight) return;
    inFlight = true;
    try {
      final result =
          '${await controller.runJavaScriptReturningResult(_probe)}'
              .replaceAll('"', '')
              .trim();

      if (result == 'final') {
        if (!armed) return; // document being replaced — not ours yet
        timer.cancel();
        onComplete();
        return;
      }

      // Anything else proves the page is (back to being) unanswered.
      armed = true;

      if (result == 'hit-closed' && windowHasOpened) {
        timer.cancel();
        onComplete();
      } else if (result == 'open') {
        windowHasOpened = true;
      }
    } catch (_) {
      // Page not ready yet — keep polling.
    } finally {
      inFlight = false;
    }
  });
}

/// No-op on Android: Flutter hit-testing already delivers taps to its own
/// widgets when they are stacked above a platform view, so the Continue
/// button works there without any help. Only Flutter Web — where the
/// `<iframe>` is a DOM element above the canvas — needs to release the
/// page's pointer events. See `completion_watcher_web.dart`.
void setLoveLetterInput(bool enabled) {}
