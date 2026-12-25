import 'package:flutter/material.dart';

import '../theme/game_colors.dart';

class ScoreCard extends StatelessWidget {
  const ScoreCard({
    required this.label,
    required this.score,
    this.compact = false,
    super.key,
  });

  final String label;
  final String score;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 4 : 0,
        vertical: compact ? 6 : 9,
      ),
      decoration: BoxDecoration(
        color: GameColors.blue,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: GameColors.paleBlue,
              fontSize: compact ? 9 : 12,
              fontWeight: FontWeight.w700,
              letterSpacing: compact ? 0.4 : 0.6,
            ),
          ),
          SizedBox(height: compact ? 1 : 2),
          Text(
            score,
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 16 : 22,
              fontWeight: FontWeight.w800,
              height: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
