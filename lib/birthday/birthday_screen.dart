import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'back_watcher.dart';

/// Hosts the second part of the experience: the Premium Birthday Website
/// template (github.com/gorairaju699-coder/Premium-Birthday-Website),
/// copied verbatim to `assets/birthday/` and personalised through the
/// central content file `assets/birthday/content.js`.
///
/// Exactly the same hosting strategy as [LoveLetterScreen] — the template
/// is plain HTML/CSS/JS with no build step, so it runs unmodified inside
/// the platform's own browser engine:
///
///  * **Android / iOS** — an embedded WebView via `loadFlutterAsset`
///    (a secure origin, so Google Fonts, the confetti CDN and relative
///    asset paths all resolve).
///
///  * **Flutter Web** — the same document in a real `<iframe>`, loaded
///    from the document's own origin (`assets/<asset key>`).
///
/// Nothing of the template's layout, animations or interactions is
/// re-implemented in Flutter — the transition into this screen is the
/// only Flutter-owned piece.
class BirthdayScreen extends StatefulWidget {
  const BirthdayScreen({super.key});

  /// Entry point of the copied template, relative to the asset bundle.
  static const String assetPath = 'assets/birthday/index.html';

  /// `--cream` `#f7efe3` from the Love Letter's `love.css` — the whole
  /// app shares that one background, so anything Flutter paints around the
  /// page matches it exactly and no seam shows between the two experiences.
  static const Color backdrop = Color(0xFFF7EFE3);

  @override
  State<BirthdayScreen> createState() => _BirthdayScreenState();
}

class _BirthdayScreenState extends State<BirthdayScreen> {
  WebViewController? _controller;
  Timer? _backWatcher;

  @override
  void initState() {
    super.initState();

    // Same guard as LoveLetterScreen: under `flutter test` no WebView
    // platform is registered, so there is nothing to build.
    if (WebViewPlatform.instance == null) return;

    const String assetPath = BirthdayScreen.assetPath;
    final WebViewController controller = WebViewController();

    if (kIsWeb) {
      // `webview_flutter_web` implements neither `setJavaScriptMode` nor
      // `setBackgroundColor`; JavaScript is always on inside the iframe and
      // the page paints its own background. Flutter web serves every bundle
      // asset under an extra `assets/` segment: the asset *key* is
      // `assets/birthday/index.html`, the URL is `assets/<key>`.
      controller.loadRequest(Uri.base.resolve('assets/$assetPath'));
    } else {
      controller
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(BirthdayScreen.backdrop)
        ..loadFlutterAsset(BirthdayScreen.assetPath);
    }

    _controller = controller;

    // "Back to First Page" on the message scene pops this route with a
    // `true` result, which tells the Love Letter screen underneath to
    // restart itself from the bow and arrow. The system back gesture pops
    // with `null` and simply returns to the page as it was left.
    //
    // Popping also disposes this whole screen — the WebView, its
    // controller, this watcher and every bit of page state (gift opened,
    // message scene open, typewriter) go with it, and the next "Continue"
    // builds a brand-new [BirthdayScreen] with a brand-new document.
    _backWatcher = watchBirthdayBack(controller, () {
      if (mounted) Navigator.of(context).pop(true);
    });
  }

  @override
  void dispose() {
    _backWatcher?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final WebViewController? controller = _controller;

    return Scaffold(
      backgroundColor: BirthdayScreen.backdrop,
      body: controller == null
          ? const SizedBox.expand()
          : WebViewWidget(controller: controller),
    );
  }
}
