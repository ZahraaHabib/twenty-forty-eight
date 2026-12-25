import 'dart:math';

enum MoveDirection { left, right, up, down }

class GameState {
  GameState._({
    required List<int> tiles,
    required List<int?> tileIds,
    required this.score,
  }) : tiles = List.unmodifiable(tiles),
       tileIds = List.unmodifiable(tileIds);

  final List<int> tiles;
  final List<int?> tileIds;
  final int score;
  static int _nextTileId = 0;

  bool get isWon => tiles.any((value) => value >= 2048);

  bool get isGameOver {
    for (var row = 0; row < 4; row++) {
      for (var column = 0; column < 4; column++) {
        final index = row * 4 + column;
        if (tiles[index] == 0) {
          return false;
        }
        if (column < 3 && tiles[index] == tiles[index + 1]) {
          return false;
        }
        if (row < 3 && tiles[index] == tiles[index + 4]) {
          return false;
        }
      }
    }
    return true;
  }

  factory GameState.fromTiles(List<int> tiles, {int score = 0}) {
    if (tiles.length != 16) {
      throw ArgumentError.value(tiles.length, 'tiles.length', 'Must be 16.');
    }
    if (score < 0) {
      throw ArgumentError.value(score, 'score', 'Must not be negative.');
    }

    final tileIds = <int?>[
      for (final value in tiles)
        if (value == 0)
          null
        else if (value > 0 && (value & (value - 1)) == 0)
          _allocateTileId()
        else
          throw ArgumentError.value(
            value,
            'tiles',
            'Tile values must be zero or a positive power of two.',
          ),
    ];

    return GameState._(tiles: tiles, tileIds: tileIds, score: score);
  }

  factory GameState.newGame({Random? random}) {
    final generator = random ?? Random();
    final tiles = List<int>.filled(16, 0);
    final tileIds = List<int?>.filled(16, null);
    final positions = List<int>.generate(tiles.length, (index) => index)
      ..shuffle(generator);
    final startingTileCount = 3 + generator.nextInt(2);

    for (final position in positions.take(startingTileCount)) {
      tiles[position] = generator.nextBool() ? 2 : 4;
      tileIds[position] = _allocateTileId();
    }

    return GameState._(tiles: tiles, tileIds: tileIds, score: 0);
  }

  GameState move(MoveDirection direction, {Random? random}) {
    final nextTiles = List<int>.from(tiles);
    final nextTileIds = List<int?>.from(tileIds);
    var gainedScore = 0;

    for (var line = 0; line < 4; line++) {
      final indexes = List<int>.generate(4, (offset) {
        return switch (direction) {
          MoveDirection.left => line * 4 + offset,
          MoveDirection.right => line * 4 + (3 - offset),
          MoveDirection.up => offset * 4 + line,
          MoveDirection.down => (3 - offset) * 4 + line,
        };
      });
      final compacted = indexes
          .where((index) => tiles[index] != 0)
          .map((index) => _TileData(value: tiles[index], id: tileIds[index]!))
          .toList();
      final merged = <_TileData>[];

      for (var index = 0; index < compacted.length; index++) {
        final tile = compacted[index];
        if (index + 1 < compacted.length &&
            tile.value == compacted[index + 1].value) {
          final combined = tile.value * 2;
          merged.add(_TileData(value: combined, id: tile.id));
          gainedScore += combined;
          index++;
        } else {
          merged.add(tile);
        }
      }

      for (var offset = 0; offset < indexes.length; offset++) {
        final index = indexes[offset];
        if (offset < merged.length) {
          nextTiles[index] = merged[offset].value;
          nextTileIds[index] = merged[offset].id;
        } else {
          nextTiles[index] = 0;
          nextTileIds[index] = null;
        }
      }
    }

    if (_sameTiles(tiles, nextTiles)) {
      return this;
    }

    _spawnTile(nextTiles, nextTileIds, random ?? Random());
    return GameState._(
      tiles: nextTiles,
      tileIds: nextTileIds,
      score: score + gainedScore,
    );
  }

  static bool _sameTiles(List<int> first, List<int> second) {
    for (var index = 0; index < first.length; index++) {
      if (first[index] != second[index]) {
        return false;
      }
    }
    return true;
  }

  static void _spawnTile(List<int> tiles, List<int?> tileIds, Random random) {
    final emptyIndexes = <int>[
      for (var index = 0; index < tiles.length; index++)
        if (tiles[index] == 0) index,
    ];
    if (emptyIndexes.isEmpty) {
      return;
    }

    final index = emptyIndexes[random.nextInt(emptyIndexes.length)];
    tiles[index] = random.nextBool() ? 2 : 4;
    tileIds[index] = _allocateTileId();
  }

  static int _allocateTileId() => _nextTileId++;
}

class _TileData {
  const _TileData({required this.value, required this.id});

  final int value;
  final int id;
}
