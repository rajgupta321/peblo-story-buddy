import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/story_buddy_screen.dart';
import 'widgets/peblo_tokens.dart';

void main() {
  runApp(
    const ProviderScope(
      child: PebloStoryBuddyApp(),
    ),
  );
}

class PebloStoryBuddyApp extends StatelessWidget {
  const PebloStoryBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
    );

    return MaterialApp(
      title: 'Peblo Story Buddy',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        textTheme: PebloTokens.textTheme(
          baseTheme.textTheme,
        ),
        colorScheme: baseTheme.colorScheme.copyWith(
          primary: PebloTokens.pipGearBlue,
        ),
      ),
      home: const StoryBuddyScreen(),
    );
  }
}
