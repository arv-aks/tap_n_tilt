import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:tap_n_tilt/src/models/game_colors.dart';
import 'package:tap_n_tilt/src/features/game/tap_n_tilt_game.dart';

class BallComponent extends CircleComponent with HasGameReference<TapNTiltGame> {
  BallComponent({
    required this.gameColor,
    required Vector2 position,
    this.baseSpeed = 200.0,
  }) : super(
          position: position,
          radius: 25,
          anchor: Anchor.center,
        );

  final GameColor gameColor;
  final double baseSpeed;
  
  Vector2 velocity = Vector2(0, 0);
  bool _isCollected = false;
  
  // For motion trail effect
  final List<Vector2> _trailPositions = [];
  static const int _maxTrailLength = 5;
  
  // Physics constants
  static const double _maxHorizontalSpeed = 400.0;
  static const double _friction = 0.98;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    velocity = Vector2(0, baseSpeed * game.gameState.speed);
  }

  @override
  void render(Canvas canvas) {
    // Draw motion trail
    for (int i = 0; i < _trailPositions.length; i++) {
      final trailPos = _trailPositions[i];
      final opacity = (i + 1) / (_trailPositions.length + 1) * 0.3;
      final trailRadius = radius * (0.5 + (i / _trailPositions.length) * 0.5);
      
      canvas.drawCircle(
        (trailPos - position).toOffset(),
        trailRadius,
        Paint()..color = gameColor.color.withValues(alpha: opacity),
      );
    }
    
    // Draw ball shadow
    canvas.drawCircle(
      const Offset(3, 3),
      radius,
      Paint()..color = Colors.black.withValues(alpha: 0.3),
    );

    // Draw ball with gradient
    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    final gradient = RadialGradient(
      center: const Alignment(-0.3, -0.3),
      colors: [
        gameColor.lightShade,
        gameColor.color,
        gameColor.darkShade,
      ],
      stops: const [0.0, 0.5, 1.0],
    );

    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()..shader = gradient.createShader(rect),
    );

    // Highlight
    canvas.drawCircle(
      Offset(-radius * 0.3, -radius * 0.3),
      radius * 0.25,
      Paint()..color = Colors.white.withValues(alpha: 0.6),
    );
  }

  @override
  void update(double dt) {
    if (_isCollected) return;

    // Update trail
    _trailPositions.add(position.clone());
    if (_trailPositions.length > _maxTrailLength) {
      _trailPositions.removeAt(0);
    }

    // Apply global tilt from game (from accelerometer or swipe)
    // This creates a physics-based sliding effect
    final tiltForce = game.currentTilt * 800 * game.gameState.speed;
    velocity.x += tiltForce * dt;
    
    // Apply friction
    velocity.x *= _friction;
    
    // Clamp horizontal speed
    velocity.x = velocity.x.clamp(-_maxHorizontalSpeed, _maxHorizontalSpeed);
    
    // Keep vertical speed based on game speed
    velocity.y = baseSpeed * game.gameState.speed;

    // Update position
    position += velocity * dt;

    // Bounce off walls with energy loss
    final gameWidth = game.size.x;
    final wallMargin = 20.0; // Account for spikes
    
    if (position.x - radius < wallMargin) {
      position.x = wallMargin + radius;
      velocity.x = velocity.x.abs() * 0.5; // Bounce with energy loss
    } else if (position.x + radius > gameWidth - wallMargin) {
      position.x = gameWidth - wallMargin - radius;
      velocity.x = -velocity.x.abs() * 0.5; // Bounce with energy loss
    }

    // Check bucket collision
    _checkBucketCollision();

    // Remove if off screen (missed)
    if (position.y > game.size.y + radius * 2) {
      game.onBallMissed(this);
      removeFromParent();
    }
  }

  void _checkBucketCollision() {
    for (final bucket in game.buckets) {
      if (bucket.containsPoint(position)) {
        _isCollected = true;
        
        if (bucket.gameColor == gameColor) {
          game.onBallCollected(this, correct: true);
        } else {
          game.onBallCollected(this, correct: false);
        }
        
        // Add splash effect
        _createSplashEffect(bucket.position);
        removeFromParent();
        return;
      }
    }
  }

  void _createSplashEffect(Vector2 bucketPos) {
    // Simple particle burst
    final random = Random();
    for (int i = 0; i < 8; i++) {
      final angle = (i / 8) * 2 * pi;
      final particle = SplashParticle(
        position: position.clone(),
        velocity: Vector2(cos(angle), sin(angle)) * (50 + random.nextDouble() * 50),
        color: gameColor.color,
      );
      game.add(particle);
    }
  }
}

class SplashParticle extends CircleComponent {
  SplashParticle({
    required Vector2 position,
    required this.velocity,
    required this.color,
  }) : super(
          position: position,
          radius: 5,
          anchor: Anchor.center,
        );

  final Vector2 velocity;
  final Color color;
  double _life = 1.0;

  @override
  void render(Canvas canvas) {
    canvas.drawCircle(
      Offset.zero,
      radius * _life,
      Paint()..color = color.withValues(alpha: _life * 0.8),
    );
  }

  @override
  void update(double dt) {
    position += velocity * dt;
    velocity.y += 200 * dt; // gravity
    _life -= dt * 2;
    
    if (_life <= 0) {
      removeFromParent();
    }
  }
}
