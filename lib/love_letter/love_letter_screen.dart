import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../birthday/birthday_screen.dart';
import 'completion_watcher.dart';

/// Hosts the original Love Letter project, unchanged.
///
/// The project is plain HTML/CSS/JS with no build step and no dependencies,
/// so it is loaded verbatim from `assets/love_letter/` instead of being
/// re-implemented — every colour, dimension, animation and interaction comes
/// from the original `love.css` / `love.js`.
///
/// One widget, two hosts, the same files:
///
///  * **Android / iOS** — an embedded WebView. `loadFlutterAsset` serves the
///    files through the platform's own secure origin
///    (`https://appassets.androidplatform.net/assets/…`). That detail
///    matters: `love.js` is loaded as `<script type="module">` and browsers
///    refuse to run module scripts from a `file://` path, so loading the file
///    directly from disk would leave the page inert.
///
///  * **Flutter Web** — there is no WebView on the web, so
///    `webview_flutter_web` embeds the very same document in a real
///    `<iframe>` over the Flutter canvas. Same HTML, same CSS, same JS, same
///    browser engine the live demo runs in.
class LoveLetterScreen extends StatefulWidget {
  const LoveLetterScreen({super.key});

  /// Entry point of the copied project, relative to the asset bundle.
  static const String assetPath = 'assets/love_letter/index.html';

  /// `--cream` from the original `love.css`, so anything Flutter paints
  /// around the page matches it exactly and no seam shows.
  static const Color backdrop = Color(0xFFF7EFE3);

  @override
  State<LoveLetterScreen> createState() => _LoveLetterScreenState();
}

class _LoveLetterScreenState extends State<LoveLetterScreen> {
  WebViewController? _controller;

  /// Set once the Love Letter experience has been completed (final message
  /// shown, or the letter opened and closed again) — reveals the button
  /// that continues to the birthday experience.
  bool _finished = false;
  Timer? _completionWatcher;

  /// Guards against a double-tap pushing the birthday route twice.
  bool _opening = false;

  /// Whether the WebView has already been pointed at the Love Letter
  /// document once — decides between *loading* it and *reloading* it.
  bool _documentLoaded = false;

  @override
  void initState() {
    super.initState();

    // The Flutter tool registers a WebView platform before `main()` runs on
    // Android (`WebViewFlutterPlugin`) and on web (`WebWebViewPlatform`), so
    // this is only ever null under `flutter test`, where plugins are not
    // loaded. Guarding keeps the test from building a platform view that has
    // no engine behind it; on a real device the branch is never taken.
    if (WebViewPlatform.instance == null) return;

    final WebViewController controller = WebViewController();

    _controller = controller;

    _loadLoveLetter();
    _watchCompletion();
  }

  /// (Re)loads the Love Letter document into the WebView.
  ///
  /// Called once from [initState] and again every time "Back to First
  /// Page" hands control back from the birthday experience. A navigation
  /// is the only honest reset: it discards the document — and with it the
  /// LOVE window, the answered final message, the hit envelope, the
  /// dodged NO button and every `setInterval` / `requestAnimationFrame` /
  /// `addEventListener` the game installed — so the page comes back
  /// exactly as it shipped: bow drawn, envelope closed, nothing answered.
  void _loadLoveLetter() {
    final WebViewController? controller = _controller;
    if (controller == null) return;

    if (kIsWeb) {
      // `webview_flutter_web` reloads by assigning `iframe.src`. The
      // document URL is unchanged between restarts, so a cache-busting
      // query guarantees the frame really navigates instead of being
      // asked to "navigate" to the URL it is already on.
      final Uri target = Uri.base
          .resolve('assets/${LoveLetterScreen.assetPath}')
          .replace(queryParameters: <String, String>{
        'r': '${DateTime.now().microsecondsSinceEpoch}',
      });
      controller.loadRequest(target);
    } else if (_documentLoaded) {
      // Android / iOS: the document is already up. `loadFlutterAsset`
      // resolves to the very same `file:///android_asset/…` URL the WebView
      // is already showing, and asking it to "navigate" to the URL it is
      // already on is not guaranteed to load anything — which would leave
      // the LOVE window exactly where it was. `reload()` is unambiguous: it
      // re-reads the current URL and throws the answered document away.
      controller.reload();
    } else {
      // First load: Android's WebView starts with JavaScript disabled; the
      // game needs it.
      _documentLoaded = true;
      controller
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(LoveLetterScreen.backdrop)
        ..loadFlutterAsset(LoveLetterScreen.assetPath);
    }
  }

  /// Starts (or restarts) watching for the user finishing the Love Letter
  /// and reveals the Continue button exactly once per playthrough.
  ///
  /// The watcher cancels itself when it fires, so it has to be created
  /// afresh for every restart — otherwise the second playthrough could
  /// never raise the button again and the loop would dead-end.
  void _watchCompletion() {
    final WebViewController? controller = _controller;
    if (controller == null) return;

    _completionWatcher?.cancel();
    _completionWatcher = watchLoveCompletion(controller, () {
      if (mounted) setState(() => _finished = true);
    });
  }

  @override
  void dispose() {
    _completionWatcher?.cancel();
    super.dispose();
  }

  /// Fades into the second part of the experience — the Premium Birthday
  /// Website template. The Love Letter route stays alive underneath, so
  /// Android's back gesture returns to it.
  void _openBirthday() {
    if (_opening) return; // no duplicate screens from a double-tap
    _opening = true;

    Navigator.of(context)
        .push<bool>(
      PageRouteBuilder<bool>(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, _, _) => const BirthdayScreen(),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
      ),
    )
        .then((bool? result) {
      // Back from the birthday experience: hand the page's input back and
      // re-arm the button. On web this re-enables the iframe's pointer
      // events; Android never released them. See `setLoveLetterInput`.
      _opening = false;
      setLoveLetterInput(true);

      // The in-page "Back to First Page" button pops with `true` and
      // restarts everything from the bow and arrow. The system back
      // gesture pops with `null` and leaves the page exactly as it was
      // left, which is how it has always behaved.
      if (result == true) _restartLoveLetter();
    });
  }

  /// Puts the whole experience back on its first screen.
  ///
  /// The birthday route has already disposed itself (its WebView, its
  /// gift state and its message scene went with it), so the only thing
  /// left to undo is the Love Letter still sitting underneath — on the
  /// LOVE window, or on the answered final message. Reloading its document
  /// resets the bow and arrow, the envelope, the window, YES/NO, the
  /// escaping NO button's position and every timer and listener, without
  /// needing a browser refresh or a reinstall.
  void _restartLoveLetter() {
    // Kill the old watcher first: it carries the "the LOVE window has
    // opened at least once" memory, and the document it is watching is
    // about to be thrown away.
    _completionWatcher?.cancel();
    _completionWatcher = null;

    if (mounted) setState(() => _finished = false);

    // The finished page had its pointer events switched off so taps could
    // reach the Flutter Continue button. That style lives on the `<iframe>`
    // element, which survives the reload, so hand it back before the new
    // document starts taking input.
    setLoveLetterInput(true);

    _loadLoveLetter();
    _watchCompletion(); // fresh watcher, fresh history, fresh page
  }

  @override
  Widget build(BuildContext context) {
    final WebViewController? controller = _controller;

    return Scaffold(
      backgroundColor: LoveLetterScreen.backdrop,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (controller != null) WebViewWidget(controller: controller),
          // Continue to the birthday experience — fades in once the Love
          // Letter has been completed, without touching the page itself.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              ignoring: !_finished,
              child: AnimatedOpacity(
                opacity: _finished ? 1 : 0,
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                child: SafeArea(
                  minimum: const EdgeInsets.only(bottom: 24),
                  child: Center(
                    child: FilledButton(
                      onPressed: _finished ? _openBirthday : null,
                      style: FilledButton.styleFrom(
                        // Love Letter `.btn` colours from love.css:
                        // --paper background, --red-dk label, --coral frame.
                        backgroundColor: const Color(0xFFFDF4EF),
                        foregroundColor: const Color(0xFFB22A3B),
                        elevation: 4,
                        shadowColor: const Color(0xFFD97B73),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 34,
                          vertical: 18,
                        ),
                        shape: RoundedRectangleBorder(
                          side: const BorderSide(
                            color: Color(0xFFD97B73), // --coral
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(32),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      child: const Text('Continue \u27A1'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
