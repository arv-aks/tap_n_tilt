import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:tap_n_tilt/src/models/game_state.dart';
import 'package:tap_n_tilt/src/features/game/tap_n_tilt_game.dart';
import 'package:tap_n_tilt/src/features/game/widgets/game_over_overlay.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameState _gameState;
  late TapNTiltGame _game;
  bool _showGameOver = false;

  @override
  void initState() {
    super.initState();
    
    // Set to portrait mode
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    
    _gameState = GameState();
    _game = TapNTiltGame(gameState: _gameState);
    
    _game.onGameOver = () {
      setState(() {
        _showGameOver = true;
      });
    };
    
    // Listen to game state changes
    _gameState.addListener(_onGameStateChanged);
    
    // Start the game after a short delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _game.startGame();
      }
    });
  }

  void _onGameStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _gameState.removeListener(_onGameStateChanged);
    _gameState.dispose();
    super.dispose();
  }

  void _restartGame() {
    setState(() {
      _showGameOver = false;
    });
    _game.startGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Game
          GameWidget(
            game: _game,
            backgroundBuilder: (context) => Container(
              color: const Color(0xFF0288D1),
            ),
          ),
          
          // Control hint (bottom)
          if (!_showGameOver)
            Positioned(
              bottom: 110,
              left: 0,
              right: 0,
              child: Center(
                child: AnimatedBuilder(
                  animation: _gameState,
                  builder: (context, child) {
                    final hasStarted = _game.hasStartedDropping;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        hasStarted 
                          ? '👉 Swipe left/right to move'
                          : '👆 Swipe to start!',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          
          // Game Over Overlay
          if (_showGameOver)
            GameOverOverlay(
              score: _gameState.score,
              bestScore: _gameState.bestScore,
              onRetry: _restartGame,
              onHome: () => context.go('/'),
            ),
        ],
      ),
    );
  }
}
