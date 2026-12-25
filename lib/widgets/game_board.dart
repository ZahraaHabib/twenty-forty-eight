import 'package:flutter/material.dart';

import '../theme/game_colors.dart';

class GameBoard extends StatelessWidget {
  const GameBoard({required this.tiles, required this.tileIds, super.key});

  final List<int> tiles;
  final List<int?> tileIds;

  static const _boardColor = GameColors.blue;
  static const _emptyTileColor = GameColors.slate;
  static const _spacing = 10.0;
  static const _tileAnimationDuration = Duration(milliseconds: 150);

  @override
  Widget build(BuildContext context) {
    assert(tiles.length == 16, 'The game board must contain 16 cells.');
    assert(tileIds.length == 16, 'Each board cell must have a tile ID slot.');

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(_spacing),
        decoration: BoxDecoration(
          color: _boardColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tileSize = (constraints.maxWidth - _spacing * 3) / 4;

            return Stack(
              children: [
                for (var index = 0; index < tiles.length; index++)
                  Positioned(
                    left: _position(index % 4, tileSize),
                    top: _position(index ~/ 4, tileSize),
                    width: tileSize,
                    height: tileSize,
                    child: const _EmptyTile(),
                  ),
                for (var index = 0; index < tiles.length; index++)
                  if (tiles[index] != 0)
                    AnimatedPositioned(
                      key: ValueKey(tileIds[index]),
                      duration: _tileAnimationDuration,
                      curve: Curves.linear,
                      left: _position(index % 4, tileSize),
                      top: _position(index ~/ 4, tileSize),
                      width: tileSize,
                      height: tileSize,
                      child: _NumberTile(
                        key: ValueKey('tile-${tileIds[index]}'),
                        value: tiles[index],
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }

  double _position(int cell, double tileSize) => cell * (tileSize + _spacing);
}

class _EmptyTile extends StatelessWidget {
  const _EmptyTile();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: GameBoard._emptyTileColor,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({required this.value, super.key});

  final int value;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = switch (value) {
      2 => GameColors.paleBlue,
      4 => GameColors.blush,
      8 => GameColors.rose,
      16 => GameColors.navy,
      32 => GameColors.teal,
      64 => GameColors.amber,
      128 => GameColors.lavender,
      256 => GameColors.seafoam,
      512 => GameColors.coral,
      1024 => GameColors.gold,
      2048 => GameColors.plum,
      _ => HSVColor.fromAHSV(
        1,
        ((value.bitLength * 31 + 17) % 360).toDouble(),
        0.38,
        0.84,
      ).toColor(),
    };
    final textColor =
        ThemeData.estimateBrightnessForColor(backgroundColor) ==
            Brightness.light
        ? GameColors.navy
        : Colors.white;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.8, end: 1),
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: AnimatedContainer(
        duration: _tileColorAnimationDuration,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 100),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Text(
            '$value',
            key: ValueKey(value),
            style: TextStyle(
              color: textColor,
              fontSize: value >= 1024
                  ? 22
                  : value >= 128
                  ? 26
                  : 30,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  static const _tileColorAnimationDuration = Duration(milliseconds: 120);
}
