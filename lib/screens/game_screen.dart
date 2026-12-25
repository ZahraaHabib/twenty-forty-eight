import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/game_state.dart';
import '../services/best_score_storage.dart';
import '../theme/game_colors.dart';
import '../widgets/game_board.dart';
import '../widgets/game_over_message.dart';
import '../widgets/score_card.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const _textColor = GameColors.navy;
  static const _minimumSwipeDistance = 24.0;

  final _bestScoreStorage = BestScoreStorage();
  late GameState _game;
  late Future<void> _bestScoreLoad;
  int _bestScore = 0;
  int? _bestScoreAtGameStart;
  bool _isNewHighScore = false;
  Offset _swipeDistance = Offset.zero;

  bool get _isGameFinished => _game.isWon || _game.isGameOver;

  @override
  void initState() {
    super.initState();
    _game = GameState.newGame();
    _bestScoreLoad = _loadBestScore();
  }

  Future<void> _loadBestScore() async {
    try {
      final bestScore = await _bestScoreStorage.load();
      if (!mounted) {
        return;
      }
      setState(() {
        if (bestScore > _bestScore) {
          _bestScore = bestScore;
        }
        _bestScoreAtGameStart = bestScore;
        _isNewHighScore = _game.score > bestScore;
      });
    } on PlatformException {
      _showStorageError('Could not load the saved best score.');
    } on MissingPluginException {
      _showStorageError('Best score storage is unavailable.');
    }
  }

  void _startNewGame() {
    setState(() {
      _game = GameState.newGame();
      if (_bestScoreAtGameStart != null) {
        _bestScoreAtGameStart = _bestScore;
      }
      _isNewHighScore = false;
    });
  }

  void _handleSwipeStart(DragStartDetails _) {
    _swipeDistance = Offset.zero;
  }

  void _handleSwipeUpdate(DragUpdateDetails details) {
    _swipeDistance += details.delta;
  }

  void _handleSwipeEnd(DragEndDetails _) {
    final swipeDistance = _swipeDistance;
    _swipeDistance = Offset.zero;
    if (swipeDistance.distance < _minimumSwipeDistance) {
      return;
    }

    late final MoveDirection direction;
    if (swipeDistance.dx.abs() > swipeDistance.dy.abs()) {
      direction = swipeDistance.dx > 0
          ? MoveDirection.right
          : MoveDirection.left;
    } else {
      direction = swipeDistance.dy > 0 ? MoveDirection.down : MoveDirection.up;
    }

    _applyMove(direction);
  }

  void _applyMove(MoveDirection direction) {
    if (_isGameFinished) {
      return;
    }

    final nextGame = _game.move(direction);
    if (identical(nextGame, _game)) {
      return;
    }

    final isNewBest = nextGame.score > _bestScore;
    setState(() {
      _game = nextGame;
      if (isNewBest) {
        _bestScore = nextGame.score;
      }
      final startingBest = _bestScoreAtGameStart;
      if (startingBest != null && nextGame.score > startingBest) {
        _isNewHighScore = true;
      }
    });

    if (isNewBest) {
      _persistBestScore(nextGame.score);
    }
  }

  Future<void> _persistBestScore(int score) async {
    await _bestScoreLoad;
    final scoreToSave = score > _bestScore ? score : _bestScore;
    try {
      final saved = await _bestScoreStorage.save(scoreToSave);
      if (!saved) {
        _showStorageError('Could not save the best score.');
      }
    } on PlatformException {
      _showStorageError('Could not save the best score.');
    } on MissingPluginException {
      _showStorageError('Best score storage is unavailable.');
    }
  }

  void _showStorageError(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            AnimatedOpacity(
              opacity: _isGameFinished ? 0.3 : 1,
              duration: const Duration(milliseconds: 250),
              child: IgnorePointer(
                ignoring: _isGameFinished,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '2048',
                                  style: const TextStyle(
                                    color: _textColor,
                                    fontSize: 42,
                                    fontWeight: FontWeight.w800,
                                    height: 1,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 62,
                                child: ScoreCard(
                                  label: 'SCORE',
                                  score: '${_game.score}',
                                  compact: true,
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 62,
                                child: ScoreCard(
                                  label: 'BEST',
                                  score: '$_bestScore',
                                  compact: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            height: 48,
                            child: FilledButton(
                              onPressed: _startNewGame,
                              style: FilledButton.styleFrom(
                                backgroundColor: _textColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: const Text(
                                'Restart',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          GestureDetector(
                            onPanStart: _handleSwipeStart,
                            onPanUpdate: _handleSwipeUpdate,
                            onPanEnd: _handleSwipeEnd,
                            child: GameBoard(
                              tiles: _game.tiles,
                              tileIds: _game.tileIds,
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Swipe to move all tiles. Matching numbers merge into one!',
                            style: TextStyle(
                              color: _textColor,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            IgnorePointer(
              ignoring: !_isGameFinished,
              child: AnimatedOpacity(
                opacity: _isGameFinished ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: ColoredBox(
                  color: GameColors.navy.withValues(alpha: 0.35),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cardWidth = (constraints.maxWidth - 40)
                          .clamp(0.0, 420.0)
                          .toDouble();
                      return Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: SizedBox(
                            width: cardWidth,
                            child: GameOverMessage(
                              isWon: _game.isWon,
                              score: _game.score,
                              isNewHighScore: _isNewHighScore,
                              onRestart: _startNewGame,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
