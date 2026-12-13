import 'package:flutter/material.dart';

import 'love_letter/love_letter_screen.dart';

void main() {
  runApp(const LoveLetterApp());
}

/// Shell around the original Love Letter page.
///
/// It deliberately adds nothing: no chrome, no navigation, no theming of its
/// own beyond matching the page's own backdrop, so what the user sees is the
/// original project and nothing else.
class LoveLetterApp extends StatelessWidget {
  const LoveLetterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Love Letter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: LoveLetterScreen.backdrop,
        useMaterial3: true,
      ),
      home: const LoveLetterScreen(),
    );
  }
}
