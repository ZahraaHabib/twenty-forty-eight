import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:twenty_forty_eight/models/game_state.dart';

void main() {
  group('GameState.newGame', () {
    test('starts with three or four tiles valued 2 or 4', () {
      final game = GameState.newGame(random: Random(1));
      final occupiedTiles = game.tiles.where((value) => value != 0).toList();

      expect(occupiedTiles.length, anyOf(3, 4));
      expect(occupiedTiles, everyElement(anyOf(2, 4)));
      expect(game.score, 0);
    });
  });

  group('GameState.move', () {
    test('merges each pair at most once and adds merged values to score', () {
      final game = GameState.fromTiles([
        2,
        2,
        2,
        2,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
      ]);

      final moved = game.move(MoveDirection.left, random: Random(2));

      expect(moved.tiles.take(4), [4, 4, 0, 0]);
      expect(moved.score, 8);
      expect(moved.tiles.where((value) => value != 0).length, 3);
    });

    test('slides tiles in all four directions', () {
      final cases = <(MoveDirection, int, int)>[
        (MoveDirection.left, 1, 0),
        (MoveDirection.right, 2, 3),
        (MoveDirection.up, 4, 0),
        (MoveDirection.down, 8, 12),
      ];

      for (final (direction, start, destination) in cases) {
        final tiles = List<int>.filled(16, 0)..[start] = 2;
        final game = GameState.fromTiles(tiles);

        final moved = game.move(direction, random: Random(3));

        expect(moved.tiles[destination], 2, reason: '$direction');
        expect(moved.tiles.where((value) => value != 0).length, 2);
      }
    });

    test('does not spawn a tile when a move changes nothing', () {
      final game = GameState.fromTiles([
        2,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
      ]);

      final moved = game.move(MoveDirection.left, random: Random(4));

      expect(identical(moved, game), isTrue);
    });
  });

  group('GameState.isGameOver', () {
    test('returns false while empty cells or adjacent matches remain', () {
      final board = List<int>.generate(16, (index) => index.isEven ? 2 : 4);
      final fullBoard = GameState.fromTiles(board);
      final boardWithMatch = GameState.fromTiles([
        2,
        2,
        4,
        2,
        4,
        2,
        4,
        2,
        2,
        4,
        2,
        4,
        4,
        2,
        4,
        2,
      ]);

      expect(fullBoard.isGameOver, isTrue);
      expect(boardWithMatch.isGameOver, isFalse);
      expect(GameState.fromTiles(List.filled(16, 0)).isGameOver, isFalse);
    });
  });

  group('GameState.fromTiles', () {
    test('rejects boards that are not 4x4', () {
      expect(() => GameState.fromTiles([2, 4]), throwsArgumentError);
    });

    test('rejects invalid tile values', () {
      expect(
        () => GameState.fromTiles([
          2,
          3,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
        ]),
        throwsArgumentError,
      );
    });
  });
}
