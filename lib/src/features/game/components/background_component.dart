import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class BackgroundComponent extends PositionComponent {
  BackgroundComponent() : super(priority: -100);

  final List<_Particle> _particles = [];
  final Random _random = Random();
  
  // Background gradient colors
  static const _topColor = Color(0xFF4FC3F7);
  static const _bottomColor = Color(0xFF0288D1);
  
  // Spike colors
  static const _spikeColor = Color(0xFF90A4AE);
  static const _spikeShadowColor = Color(0xFF546E7A);

  @override
  Future<void> onLoad() async {
    size = Vector2(findGame()!.size.x, findGame()!.size.y);
    
    // Initialize floating particles
    for (int i = 0; i < 20; i++) {
      _particles.add(_Particle(
        position: Vector2(
          _random.nextDouble() * size.x,
          _random.nextDouble() * size.y,
        ),
        size: 3 + _random.nextDouble() * 5,
        speed: 10 + _random.nextDouble() * 20,
        opacity: 0.1 + _random.nextDouble() * 0.2,
      ));
    }
  }

  @override
  void render(Canvas canvas) {
    // Draw gradient background
    final backgroundGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [_topColor, _bottomColor],
    );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..shader = backgroundGradient.createShader(
        Rect.fromLTWH(0, 0, size.x, size.y),
      ),
    );

    // Draw floating particles
    for (final particle in _particles) {
      canvas.drawCircle(
        particle.position.toOffset(),
        particle.size,
        Paint()..color = Colors.white.withValues(alpha: particle.opacity),
      );
    }

    // Draw side spikes (danger zones)
    _drawSideSpikes(canvas);
  }

  void _drawSideSpikes(Canvas canvas) {
    final spikeWidth = 15.0;
    final spikeHeight = 20.0;
    final numSpikes = (size.y / spikeHeight).ceil();

    for (int i = 0; i < numSpikes; i++) {
      final y = i * spikeHeight;

      // Left spikes
      final leftSpikePath = Path();
      leftSpikePath.moveTo(0, y);
      leftSpikePath.lineTo(spikeWidth, y + spikeHeight / 2);
      leftSpikePath.lineTo(0, y + spikeHeight);
      leftSpikePath.close();

      // Shadow
      canvas.drawPath(
        leftSpikePath,
        Paint()..color = _spikeShadowColor,
      );

      // Spike
      canvas.save();
      canvas.translate(-2, 0);
      canvas.drawPath(
        leftSpikePath,
        Paint()..color = _spikeColor,
      );
      canvas.restore();

      // Right spikes
      final rightSpikePath = Path();
      rightSpikePath.moveTo(size.x, y);
      rightSpikePath.lineTo(size.x - spikeWidth, y + spikeHeight / 2);
      rightSpikePath.lineTo(size.x, y + spikeHeight);
      rightSpikePath.close();

      // Shadow
      canvas.drawPath(
        rightSpikePath,
        Paint()..color = _spikeShadowColor,
      );

      // Spike
      canvas.save();
      canvas.translate(2, 0);
      canvas.drawPath(
        rightSpikePath,
        Paint()..color = _spikeColor,
      );
      canvas.restore();
    }
  }

  @override
  void update(double dt) {
    // Animate particles floating up
    for (final particle in _particles) {
      particle.position.y -= particle.speed * dt;
      particle.position.x += sin(particle.position.y * 0.02) * 0.5;

      // Reset particle when it goes off screen
      if (particle.position.y < -particle.size) {
        particle.position.y = size.y + particle.size;
        particle.position.x = _random.nextDouble() * size.x;
      }
    }
  }
}

class _Particle {
  _Particle({
    required this.position,
    required this.size,
    required this.speed,
    required this.opacity,
  });

  final Vector2 position;
  final double size;
  final double speed;
  final double opacity;
}

