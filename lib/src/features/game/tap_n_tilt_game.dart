import 'dart:math';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:tap_n_tilt/src/models/game_colors.dart';
import 'package:tap_n_tilt/src/models/game_state.dart';
import 'package:tap_n_tilt/src/features/game/components/ball_component.dart';
import 'package:tap_n_tilt/src/features/game/components/bucket_component.dart';
import 'package:tap_n_tilt/src/features/game/components/tilt_bar_component.dart';
import 'package:tap_n_tilt/src/features/game/components/background_component.dart';
import 'package:tap_n_tilt/src/features/game/components/hud_component.dart';

class TapNTiltGame extends FlameGame with PanDetector, HasCollisionDetection {
  TapNTiltGame({required this.gameState});

  final GameState gameState;
  final Random _random = Random();

  TiltBarComponent? tiltBar;
  final List<BucketComponent> buckets = [];
  
  double _spawnTimer = 0;
  double _spawnInterval = 2.0;
  
  // Global tilt value (-1 to 1) - affects all balls
  double _currentTilt = 0.0;
  double _targetTilt = 0.0;
  
  // Wait for user's first swipe before dropping balls
  bool _hasStartedDropping = false;
  
  VoidCallback? onGameOver;

  double get currentTilt => _currentTilt;
  bool get hasStartedDropping => _hasStartedDropping;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Add background
    add(BackgroundComponent());
    
    // Add HUD
    add(HudComponent());
    
    // Create buckets
    _createBuckets();
    
    // Create tilt bar - exactly at screen center
    tiltBar = TiltBarComponent(
      position: Vector2(size.x / 2, size.y / 2),
    );
    add(tiltBar!);
  }

  void _createBuckets() {
    // 3 buckets evenly spaced
    final bucketWidth = size.x / 3 - 16;
    final bucketHeight = 80.0;
    final bucketY = size.y - bucketHeight - 20;
    
    final colors = [GameColor.red, GameColor.yellow, GameColor.blue];
    
    for (int i = 0; i < 3; i++) {
      final bucket = BucketComponent(
        gameColor: colors[i],
        position: Vector2(
          (i + 0.5) * (size.x / 3),
          bucketY,
        ),
        size: Vector2(bucketWidth, bucketHeight),
      );
      buckets.add(bucket);
      add(bucket);
    }
  }

  void _spawnBall() {
    if (gameState.status != GameStatus.playing) return;
    
    final colors = GameColor.values;
    final randomColor = colors[_random.nextInt(colors.length)];
    
    // Random X position, avoiding edges
    final margin = 60.0;
    final x = margin + _random.nextDouble() * (size.x - margin * 2);
    
    final ball = BallComponent(
      gameColor: randomColor,
      position: Vector2(x, -30),
      baseSpeed: 180,
    );
    
    add(ball);
  }

  void onBallCollected(BallComponent ball, {required bool correct}) {
    if (correct) {
      gameState.incrementScore();
      // Light haptic for success
      HapticFeedback.lightImpact();
      // Decrease spawn interval for more challenge
      _spawnInterval = (2.0 / gameState.speed).clamp(0.6, 2.0);
    } else {
      gameState.loseLife();
      // Heavy haptic on wrong
      HapticFeedback.heavyImpact();
      
      if (gameState.status == GameStatus.gameOver) {
        onGameOver?.call();
      }
    }
  }

  void onBallMissed(BallComponent ball) {
    gameState.loseLife();
    HapticFeedback.heavyImpact();
    
    if (gameState.status == GameStatus.gameOver) {
      onGameOver?.call();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (gameState.status != GameStatus.playing) return;
    
    // Smooth tilt transition
    _currentTilt += (_targetTilt - _currentTilt) * min(1.0, dt * 10);
    
    // Update tilt bar visual
    tiltBar?.setTilt(_currentTilt);
    
    // Only spawn balls after user has started swiping
    if (!_hasStartedDropping) return;
    
    // Spawn balls
    _spawnTimer += dt;
    if (_spawnTimer >= _spawnInterval) {
      _spawnTimer = 0;
      _spawnBall();
    }
  }

  // ============ SWIPE / DRAG CONTROLS ============
  
  @override
  void onPanUpdate(DragUpdateInfo info) {
    if (gameState.status != GameStatus.playing) return;
    
    // Start dropping balls on first swipe
    if (!_hasStartedDropping) {
      _hasStartedDropping = true;
      _spawnBall(); // Spawn first ball immediately
    }
    
    // Calculate tilt based on drag velocity
    final dragVelocity = info.delta.global.x;
    
    // Smooth response - drag pushes the tilt
    _targetTilt = (_targetTilt + dragVelocity / 30).clamp(-1.0, 1.0);
  }

  @override
  void onPanEnd(DragEndInfo info) {
    // Gradually return to center when not dragging
    // Keep some momentum based on final velocity
    final velocityX = info.velocity.x;
    _targetTilt = (_targetTilt + velocityX / 500).clamp(-1.0, 1.0);
    
    // Schedule return to center
    _scheduleReturnToCenter();
  }
  
  void _scheduleReturnToCenter() {
    // The tilt will naturally decay due to the update logic
    // We just need to set target to 0 after a short delay
    Future.delayed(const Duration(milliseconds: 300), () {
      if (gameState.status == GameStatus.playing) {
        _targetTilt = _targetTilt * 0.5; // Decay
      }
    });
  }

  void startGame() {
    gameState.startGame();
    _spawnTimer = 0;
    _spawnInterval = 2.0;
    _currentTilt = 0;
    _targetTilt = 0;
    _hasStartedDropping = false; // Wait for user's first swipe
    
    // Remove existing balls
    children.whereType<BallComponent>().toList().forEach((ball) {
      ball.removeFromParent();
    });
  }

  void pauseGame() {
    gameState.pauseGame();
  }

  void resumeGame() {
    gameState.resumeGame();
  }
}
