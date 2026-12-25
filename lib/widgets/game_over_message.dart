import 'package:flutter/material.dart';

import '../theme/game_colors.dart';

class GameOverMessage extends StatelessWidget {
  const GameOverMessage({
    required this.isWon,
    required this.score,
    required this.isNewHighScore,
    required this.onRestart,
    super.key,
  });

  final bool isWon;
  final int score;
  final bool isNewHighScore;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: GameColors.background,
        border: Border.all(color: GameColors.blue, width: 3),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: GameColors.navy.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isWon ? 'You win!' : 'Game over!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: GameColors.navy,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isWon
                ? 'You reached the 2048 tile!'
                : 'No more moves are possible.',
            textAlign: TextAlign.center,
            style: TextStyle(color: GameColors.navy, fontSize: 15),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
            decoration: BoxDecoration(
              color: GameColors.paleBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'SCORE',
                  style: TextStyle(
                    color: GameColors.blue,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$score',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: GameColors.navy,
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                if (isNewHighScore) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: GameColors.blush,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'NEW HIGH SCORE!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: GameColors.navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: onRestart,
              style: FilledButton.styleFrom(
                backgroundColor: GameColors.navy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Restart',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
