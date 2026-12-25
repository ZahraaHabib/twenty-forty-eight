import 'package:flutter/material.dart';

import 'screens/game_screen.dart';
import 'theme/game_colors.dart';

class TwentyFortyEightApp extends StatelessWidget {
  const TwentyFortyEightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '2048',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: GameColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: GameColors.navy,
          brightness: Brightness.light,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: GameColors.navy,
            foregroundColor: Colors.white,
          ),
        ),
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}
