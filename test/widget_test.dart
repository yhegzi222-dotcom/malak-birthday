import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malak_under_the_moon/love_letter/love_letter_screen.dart';
import 'package:malak_under_the_moon/main.dart';

/// Path of a copied project file, relative to the package root (the working
/// directory `flutter test` runs in).
String _asset(String relative) => 'assets/love_letter/$relative';

void main() {
  group('Love Letter shell', () {
    testWidgets('builds the app and paints the page backdrop',
        (WidgetTester tester) async {
      await tester.pumpWidget(const LoveLetterApp());
      await tester.pump();

      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(LoveLetterScreen), findsOneWidget);

      final Scaffold scaffold =
          tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, LoveLetterScreen.backdrop);
      // --cream, straight from the original love.css.
      expect(LoveLetterScreen.backdrop, const Color(0xFFF7EFE3));
    });
  });

  group('copied project files', () {
    test('every original file was copied', () {
      const expected = <String>[
        'index.html',
        'love.css',
        'love.js',
        'favicon.png',
        'logo.png',
        'LICENSE',
        'textures/grain.png',
      ];

      for (final path in expected) {
        final file = File(_asset(path));
        expect(file.existsSync(), isTrue, reason: '$path is missing');
        expect(file.lengthSync(), greaterThan(0), reason: '$path is empty');
      }
    });

    test('first text change: "Happy 1 Month" -> "Happy 6 Years With Me"', () {
      final html = File(_asset('index.html')).readAsStringSync();

      // The envelope label itself.
      expect(html, contains('Happy 6 Years With Me'));

      // It still sits between the same two inline hearts as the original.
      expect(
        RegExp(
          r'heart--inline"></span>\s+Happy 6 Years With Me\s+'
          r'<span class="heart heart--inline">',
        ).hasMatch(html),
        isTrue,
        reason: 'the label lost its heart decorations',
      );

      // Exactly one occurrence of the original wording survives, and it is
      // the <title> element — browser chrome the app never shows.
      expect(
        'Happy 1 Month'.allMatches(html).length,
        1,
        reason: 'the original wording should only remain in <title>',
      );
      expect(
        RegExp(r'<title>Happy 1 Month').hasMatch(html),
        isTrue,
        reason: 'the surviving occurrence should be the <title> element',
      );
    });

    test('second text change: the LOVE window message', () {
      const replacement =
          'Happy Birthday, my love \u2661 I hope we spend all the years of '
          'our lives together.';

      final html = File(_asset('index.html')).readAsStringSync();
      final js = File(_asset('love.js')).readAsStringSync();

      // Set in the markup for the first opening…
      expect(html, contains(replacement));
      expect(html, isNot(contains('Happy 1 month, my love')));
      expect(html, isNot(contains('Still love me?')));

      // …and restored by the script on every replay.
      expect(js, contains(replacement));
      expect(js, isNot(contains('Happy 1 month, my love')));
      expect(js, isNot(contains('Still love me?')));
    });

    test('the final message after YES', () {
      const replacement = 'Six years together, and a lifetime of memories '
          "still waiting for us. Here's to forever by your side, and to "
          'celebrating many more birthdays together, my love. ❤️';

      final html = File(_asset('index.html')).readAsStringSync();

      // Whitespace inside the element collapses in the browser, so compare
      // against the text with runs of whitespace flattened.
      final finalBlock = RegExp(
        r'<p class="final" id="final" hidden>(.*?)</p>',
        dotAll: true,
      ).firstMatch(html);
      expect(finalBlock, isNotNull, reason: 'the #final paragraph is gone');

      final text = finalBlock!
          .group(1)!
          .replaceAll(RegExp(r'<[^>]+>'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      expect(text, replacement);

      // The original wording is gone.
      expect(html, isNot(contains('One month of marriage')));
      expect(html, isNot(contains('Happy anniversary')));
    });

    test('the CODE & CHILL badge is removed everywhere', () {
      final html = File(_asset('index.html')).readAsStringSync();
      final css = File(_asset('love.css')).readAsStringSync();
      final js = File(_asset('love.js')).readAsStringSync();

      // No element, no link, no styles, no script references.
      expect(html, isNot(contains('class="brand"')));
      expect(html, isNot(contains('id="brand"')));
      expect(html, isNot(contains('CodeChill')));
      expect(html, isNot(contains('Code &amp; Chill')));
      expect(css, isNot(contains('.brand')));
      expect(js, isNot(contains('brand')));
    });

    test('the styling the original ships with is untouched', () {
      final css = File(_asset('love.css')).readAsStringSync();

      // The two fonts the page asks for, with their original fallbacks.
      expect(css, contains('--font-pix:  "Press Start 2P", monospace;'));
      expect(css, contains('--font-body: "Pixelify Sans", "Press Start 2P", monospace;'));
      // The backdrop colour the Flutter shell matches.
      expect(css, contains('--cream:      #f7efe3;'));
      // The YES/NO buttons and the escaping NO behaviour live in here.
      expect(css, contains('.btn--no'));
      expect(css, contains('.btn--yes'));
      // The NO button still flees on hover/tap (position + left/top transition).
      expect(css, contains('.btn--no{ position:relative; transition:left'));
    });

    test('the lifetime question sits under the message, above the cat', () {
      final html = File(_asset('index.html')).readAsStringSync();

      const question =
          'So, will you stay by my side and let us be friends for a '
          'lifetime? ❤️';
      expect(html, contains(question));

      // Directly under the birthday message, above the cat and buttons.
      final titleAt = html.indexOf('id="title"');
      final questionAt = html.indexOf('id="question"');
      final catAt = html.indexOf('id="cat"');
      final buttonsAt = html.indexOf('id="buttons"');
      expect(titleAt, lessThan(questionAt));
      expect(questionAt, lessThan(catAt));
      expect(catAt, lessThan(buttonsAt));

      // Same pixel body font (inherited), same maroon colour and centre
      // alignment as the message; the grid gap keeps it clear of the cat.
      final css = File(_asset('love.css')).readAsStringSync();
      expect(css, contains('.question{'));
      expect(
        RegExp(r'\.question\{[^}]*text-align:center').hasMatch(css),
        isTrue,
        reason: 'the question must be centre aligned',
      );
      expect(
        RegExp(r'\.question\{[^}]*color:var\(--maroon\)').hasMatch(css),
        isTrue,
        reason: 'the question must match the message colour',
      );
    });

    test('the answer buttons are YES ❤️ and an escaping NO ❤️', () {
      final html = File(_asset('index.html')).readAsStringSync();

      expect(html, contains('id="yesBtn">YES ❤️</button>'));
      expect(html, contains('id="noBtn">NO ❤️</button>'));
      // Exactly two answer buttons — no extra YES, NO not renamed away.
      expect('btn--yes'.allMatches(html).length, 1);
      expect('btn--no'.allMatches(html).length, 1);
    });

    test('the escaping NO never lands on the question or over YES', () {
      final js = File(_asset('love.js')).readAsStringSync();

      // The roam floor is measured from the actual question block, so the
      // button flees across the area below the text — never onto it. Layout
      // geometry (offset*) keeps the floor correct while the window's
      // opening scale animation is still running.
      expect(js, contains("document.getElementById('question')"));
      expect(js, contains('minY = Math.max(minY,'));
      expect(js, contains('q.offsetTop + q.offsetHeight + 12'));

      // If every random candidate crowds YES, the fallback top-left spot is
      // used instead — NO must never cover the YES button.
      expect(
        RegExp(r'if \(nx < yesR && nx \+ b\.width > yesL && ny < yesB '
               r'&& ny \+ b\.height > yesT\)\{\s*nx = pad;')
            .hasMatch(js),
        isTrue,
        reason: 'a guaranteed-safe fallback spot must exist',
      );

      // It flees on hover, touch/tap, click and keyboard focus.
      expect(js, contains("noBtn.addEventListener('pointerenter', dodge)"));
      expect(js, contains("noBtn.addEventListener('pointerdown', dodge)"));
      expect(js, contains("noBtn.addEventListener('click', dodge)"));
      expect(js, contains("noBtn.addEventListener('focus', dodge)"));
    });

    test('completion waits for the LOVE window to really open', () {
      // Regression guard for the escaping-NO bug: the arrow-hit → window-open
      // gap must not count as "opened and closed again", or the page's
      // pointer events are released while the window is still opening and
      // the LOVE window freezes — NO can no longer receive hover/tap.
      final io = File('lib/love_letter/completion_watcher_io.dart')
          .readAsStringSync();
      final web = File('lib/love_letter/completion_watcher_web.dart')
          .readAsStringSync();

      expect(io, contains('windowHasOpened'));
      expect(io, contains("'hit-closed'"));
      expect(web, contains('windowHasOpened'));
      // Input is still released only on real completion.
      expect(web, contains("frame.style.pointerEvents = 'none'"));
      expect(web, contains('setLoveLetterInput'));
    });
  });

  group('birthday second experience', () {
    test('the template files were copied', () {
      const expected = <String>[
        'index.html',
        'style.css',
        'script.js',
        'content.js',
        'README.md',
      ];

      for (final path in expected) {
        final file = File('assets/birthday/$path');
        expect(file.existsSync(), isTrue, reason: '$path is missing');
        expect(file.lengthSync(), greaterThan(0), reason: '$path is empty');
      }
    });

    test('personal media folders exist with placeholders and READMEs', () {
      const folders = <String, int>{
        'assets/images/gallery': 3,       // placeholder-1..3.png
        'assets/images/backgrounds': 1,   // placeholder-background.png
        'assets/videos': 1,               // template's sample mp4
        'assets/audio': 1,                // template's sample mp3
      };

      folders.forEach((folder, minFiles) {
        final dir = Directory(folder);
        expect(dir.existsSync(), isTrue, reason: '$folder is missing');

        final files = dir
            .listSync()
            .whereType<File>()
            .where((f) => !f.path.endsWith('README.md'))
            .toList();
        expect(files.length, greaterThanOrEqualTo(minFiles),
            reason: '$folder has no placeholder media');

        expect(File('$folder/README.md').existsSync(), isTrue,
            reason: '$folder has no README explaining where files go');
      });
    });

    test('the surprise button opens the original memories gallery', () {
      final html = File('assets/birthday/index.html').readAsStringSync();

      // ORIGINAL template wording and handler are restored: this button
      // walks the original chain gallery -> video -> letter -> thanks.
      expect(html, contains('View Memories ❤️'));
      expect(html, isNot(contains('View Message ❤️')));
      expect(html, contains('onclick="showGallery()"'));
      // The message scene markup is still on the page — script.js opens it
      // when the chain finishes, so it stays the LAST screen.
      expect(html, contains('id="messageScene"'));
      // The central content file loads before the original script.
      expect(
        html.indexOf('src="content.js"'),
        lessThan(html.indexOf('src="script.js"')),
      );
    });

    test('the central content file drives name, message and media', () {
      final content = File('assets/birthday/content.js').readAsStringSync();

      expect(content, contains('window.BIRTHDAY_CONTENT'));
      expect(content, contains('name: "Malak"'));
      expect(content, contains('galleryImages'));
      expect(content, contains('videoFiles'));
      expect(content, contains('musicFile'));
      expect(content, contains('messageBackground'));
      expect(content, contains('finalMessage'));
      // The final message is Malak's own Arabic words, never the old
      // English template placeholder.
      expect(content, contains('كل سنة وإنتِ طيبة يا بطتييي'));
      expect(
        content,
        isNot(contains('WRITE YOUR FINAL ENGLISH BIRTHDAY MESSAGE')),
      );
      // The real photo of the two of them is wired in, not the template's
      // neutral placeholder background.
      expect(content, contains('malak-and-moon.png'));
      expect(content, isNot(contains('placeholder-background.png')));
    });

    test('the final message scene types the Arabic text over the photo',
        () {
      final html = File('assets/birthday/index.html').readAsStringSync();
      final css = File('assets/birthday/style.css').readAsStringSync();
      final js = File('assets/birthday/script.js').readAsStringSync();

      // No developer/placeholder copy is left visible on the page.
      expect(html, isNot(contains('[ YOUR MESSAGE')));
      expect(html, isNot(contains('set in content.js')));

      // The message box is Arabic and right-to-left.
      expect(html, contains('id="messageBody" lang="ar" dir="rtl"'));
      expect(html, contains('dir="rtl"'));

      // Photo fills the scene; the crop keeps both faces in frame.
      expect(css, contains('.message-scene__bg'));
      expect(css, contains('background-size:cover'));
      expect(css, contains('background-position:center 6%'));
      expect(css, contains('rgba(28,11,16')); // subtle dark scrim

      // Character-by-character typing with a blinking caret that fades
      // out when the message is finished.
      expect(js, contains('function startMessageTypewriter'));
      expect(js, contains('segmentGraphemes'));
      expect(js, contains('msg-cursor'));
      expect(js, contains('is-done'));
      expect(css, contains('.msg-cursor'));
      expect(css, contains('@keyframes msgBlink'));

      // The typewriter is reset whenever the scene is (re)opened.
      expect(js, contains('stopMessageTypewriter'));

      // The scene is the END of the experience: no Continue button and no
      // close handler — it is opened automatically once the restored
      // original chain (gallery -> video -> letter -> thanks -> fireworks)
      // has finished, and it never reveals the gallery *after* itself.
      expect(html, isNot(contains('messageContinueBtn')));
      expect(html, isNot(contains('closeMessageScene')));
      expect(js, isNot(contains('function closeMessageScene')));
      final content = File('assets/birthday/content.js').readAsStringSync();
      expect(content, isNot(contains('messageContinueLabel')));
      // The chain is reachable from the surprise button, and the scene is
      // opened by showLetter() after the firework show.
      expect(html, contains('onclick="showGallery()"'));
      expect(js, contains('setTimeout(openMessageScene'),
          reason: 'the message scene must open at the end of the chain');
      // …and the only way out is still "Back to First Page".
      expect(html, contains('onclick="backToFirstPage()"'));
    });

    test('every page carries the Love Letter pink background theme', () {
      final css = File('assets/birthday/style.css')
          .readAsStringSync()
          .toLowerCase();

      // Exact values copied from love.css — no approximations:
      // cream page, gingham cards, coral frames, maroon text,
      // paper/red-dk buttons, pink decorations.
      expect(css, contains('#f7efe3')); // --cream   page background
      expect(css, contains('#f3c6d2')); // --gingham card base
      expect(css, contains('#d97b73')); // --coral   frames / borders
      expect(css, contains('#7a2230')); // --maroon  text
      expect(css, contains('#fdf4ef')); // --paper   buttons
      expect(css, contains('#b22a3b')); // --red-dk  button labels
      expect(css, contains('#e23b4e')); // --red     button hover
      expect(css, contains('#f0b6c6')); // --pink    balloons / sparkles

      // The exact atmosphere from love.css: aurora blooms, vignette and
      // the original film-grain texture (same grain.png file).
      expect(css, contains('.fx__aurora'));
      expect(css, contains('.fx__vignette'));
      expect(css, contains('.fx__grain'));
      expect(css, contains('../love_letter/textures/grain.png'));
      expect(css, contains('repeating-linear-gradient')); // gingham checks

      // No navy / champagne-gold theme is left anywhere.
      for (final hex in ['0a0f2c', '16234f', 'e3c88b', 'dde3f0', 'f5f7ff']) {
        expect(css, isNot(contains(hex)), reason: 'stale $hex in style.css');
      }

      // The message scene styles ship with it (subtle dark photo scrim).
      expect(css, contains('.message-scene__overlay'));
      expect(css, contains('rgba(28,11,16'));
    });

    test('the Love Letter atmosphere markup ships with the birthday page',
        () {
      final html = File('assets/birthday/index.html').readAsStringSync();

      expect(html, contains('<div class="fx" aria-hidden="true">'));
      expect(html, contains('fx__aurora'));
      expect(html, contains('fx__vignette'));
      expect(html, contains('fx__grain'));
    });

    test('"Back to First Page" returns to the Love Letter', () {
      final html = File('assets/birthday/index.html').readAsStringSync();
      expect(html, contains('Back to First Page'));
      expect(html, contains('onclick="backToFirstPage()"'));

      final js = File('assets/birthday/script.js').readAsStringSync();
      expect(js, contains('function backToFirstPage'));
      // The flag both platform watchers poll.
      expect(js, contains('data-back-to-first'));

      // Watcher trio (conditional import, same pattern as part 1).
      expect(File('lib/birthday/back_watcher.dart').existsSync(), isTrue);
      expect(File('lib/birthday/back_watcher_io.dart').existsSync(), isTrue);
      expect(File('lib/birthday/back_watcher_web.dart').existsSync(), isTrue);

      final birthday =
          File('lib/birthday/birthday_screen.dart').readAsStringSync();
      expect(birthday, contains('watchBirthdayBack'));
      // The in-page button pops with `true` so the Love Letter knows to
      // restart; the system back gesture still pops with `null`.
      expect(birthday, contains('Navigator.of(context).pop(true)'));

      // Both screens share the Love Letter cream backdrop, so the theme
      // stays consistent across the transition.
      expect(birthday, contains('0xFFF7EFE3'));
      expect(
        File('lib/love_letter/love_letter_screen.dart').readAsStringSync(),
        contains('0xFFF7EFE3'),
      );
    });

    test('"Back to First Page" restarts the whole experience', () {
      final love =
          File('lib/love_letter/love_letter_screen.dart').readAsStringSync();

      // The route's result is what tells the Love Letter to restart, so
      // the system back gesture (which pops with `null`) keeps the page
      // exactly as it was left.
      expect(love, contains('push<bool>'));
      expect(love, contains('if (result == true) _restartLoveLetter();'));

      // A restart reloads the document — bow and arrow, envelope, LOVE
      // window, YES/NO, the escaping NO button and every timer and
      // listener are all torn down with it — and installs a brand-new
      // completion watcher, because the old one cancels itself the first
      // time it fires and would never raise Continue again.
      expect(love, contains('void _restartLoveLetter()'));
      expect(love, contains('void _watchCompletion()'));
      expect(love, contains('_loadLoveLetter()'));
      expect(love, contains('_finished = false'));
      expect(love, contains('setLoveLetterInput(true)'));

      // On Android/iOS the restart must be an unambiguous reload: the
      // second `loadFlutterAsset` would resolve to the very same
      // `file:///android_asset/…` URL the WebView is already showing.
      expect(love, contains('controller.reload()'));
      expect(love, contains('bool _documentLoaded = false;'));

      // Neither watcher may read the document being replaced by the
      // reload as a fresh completion — that would raise Continue over the
      // bow-and-arrow screen the user just asked for.
      for (final path in [
        'lib/love_letter/completion_watcher_web.dart',
        'lib/love_letter/completion_watcher_io.dart',
      ]) {
        final watcher = File(path).readAsStringSync();
        expect(
          watcher,
          contains('bool armed = false'),
          reason: '$path must remember it has seen an unanswered page',
        );
        expect(
          watcher,
          contains('if (!armed)'),
          reason: '$path must ignore the stale final message',
        );
      }
    });

    test('the Flutter side wires both experiences together', () {
      final birthday =
          File('lib/birthday/birthday_screen.dart').readAsStringSync();
      expect(birthday, contains("assets/birthday/index.html"));

      final love =
          File('lib/love_letter/love_letter_screen.dart').readAsStringSync();
      // Completion watcher reveals a button that pushes the birthday screen.
      expect(love, contains('watchLoveCompletion'));
      expect(love, contains('BirthdayScreen'));
      expect(love, contains('Continue'));
      // Web fix: the finished page releases its pointer events so real
      // clicks reach the Flutter button, and gets them back on return.
      expect(love, contains('setLoveLetterInput(true)'));
      // A double-tap must not push a duplicate route.
      expect(love, contains('if (_opening) return;'));
    });
  });
}
