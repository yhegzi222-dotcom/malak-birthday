# Malak Birthday Experience 🌙

A two-part, story-driven birthday surprise built with Flutter. The app is a
thin shell around two plain HTML/CSS/JS experiences, each rendered by the
platform's own browser engine — an embedded WebView on Android/iOS, a real
`<iframe>` on the web.

## The experience

**Part 1 — Love Letter**

1. Open the app: a bow, an arrow and an unopened envelope.
2. Aim and release to shoot Cupid's arrow into the envelope.
3. The envelope opens and the LOVE window appears.
4. Choose **YES** (the NO button dodges your cursor) → the final message is
   revealed.

**Part 2 — Birthday Surprise**

5. A Flutter **Continue** button fades in and opens the birthday website.
6. Open the gift box → the surprise screen (confetti + music start).
7. **View Memories ❤️** opens the original photo gallery (Prev / Next)
   with the videos underneath, then **Read My Special Letter** leads to
   the letter, the thanks section and the fireworks.
8. ~7 seconds after the fireworks the final Arabic birthday message is
   typed out character by character over a personal photo, with a
   blinking RTL cursor — it opens by itself as the last screen.
9. **Back to First Page** resets everything and returns to the bow and arrow,
   so the whole experience can be played again from the start — indefinitely.

Nothing follows the final message screen: it is the permanent ending, and the
only way out of it is `Back to First Page`.

## Project layout

```
lib/
  main.dart                          App entry point
  love_letter/love_letter_screen.dart    Hosts part 1 + restart lifecycle
  love_letter/completion_watcher*        Detects YES / close (web + Android)
  birthday/birthday_screen.dart          Hosts part 2
  birthday/back_watcher*                Detects "Back to First Page"
assets/
  love_letter/   Original Love Letter project (HTML/CSS/JS + textures)
  birthday/      Birthday website template, personalised via content.js
  images/        Gallery + background photo (personal media)
  videos/        Video used by the birthday flow
  audio/         Background audio
test/widget_test.dart                21 checks over both experiences
```

`assets/birthday/content.js` is the single place where all personal text,
photo paths and colours are configured.

## Getting started

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
flutter pub get      # fetch dependencies
flutter analyze      # lint the project
flutter test         # run the widget tests
flutter run          # run on a connected device / emulator
```

Run the web build locally:

```bash
flutter build web
flutter run -d chrome
```

Build an installable Android APK:

```bash
flutter build apk --release     # → build/app/outputs/flutter-apk/app-release.apk
flutter build apk --debug       # → build/app/outputs/flutter-apk/app-debug.apk
```

> **Android signing:** `android/app/build.gradle.kts` signs the release build
> with the local debug keystore so it can be sideloaded directly. For a
> production or Play Store release, replace `signingConfig` with your own
> keystore — never commit keystore files or `key.properties` (both are already
> git-ignored).

## Requirements

- Flutter 3.x / Dart `^3.12.2`
- Android 7.0 (API 24) or newer for the APK
- `INTERNET` permission is declared so the pages can load Google Fonts

## Credits

- Love Letter project — [hasib41/love-letter](https://github.com/hasib41/love-letter) (MIT), copied unchanged except the intended custom texts (first screen, window title, the question line, the YES/NO hearts and the final message) and the removed "CODE & CHILL" badge.
- Birthday website template — [gorairaju699-coder/Premium-Birthday-Website](https://github.com/gorairaju699-coder/Premium-Birthday-Website), personalised through `assets/birthday/content.js`.
