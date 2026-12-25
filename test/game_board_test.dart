import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twenty_forty_eight/widgets/game_board.dart';

void main() {
  testWidgets('tiles move at a constant speed and settle in 150ms', (
    tester,
  ) async {
    Widget boardAt(int index) {
      final tiles = List<int>.filled(16, 0)..[index] = 2;
      final tileIds = List<int?>.filled(16, null)..[index] = 1;
      return MaterialApp(
        home: Center(
          child: SizedBox(
            width: 410,
            height: 410,
            child: GameBoard(tiles: tiles, tileIds: tileIds),
          ),
        ),
      );
    }

    final tile = find.byKey(const ValueKey<int?>(1));
    await tester.pumpWidget(boardAt(0));
    await tester.pumpAndSettle();
    final start = tester.getTopLeft(tile);

    await tester.pumpWidget(boardAt(1));
    await tester.pump(const Duration(milliseconds: 50));
    final first = tester.getTopLeft(tile);
    await tester.pump(const Duration(milliseconds: 50));
    final second = tester.getTopLeft(tile);
    await tester.pump(const Duration(milliseconds: 50));
    final end = tester.getTopLeft(tile);

    expect(end.dx - start.dx, closeTo(100, 0.01));
    expect(first.dx - start.dx, closeTo(100 / 3, 0.01));
    expect(second.dx - start.dx, closeTo(200 / 3, 0.01));
    expect(end.dy, start.dy);
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.getTopLeft(tile), end);
  });
}
