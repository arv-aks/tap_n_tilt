import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:tap_n_tilt/src/features/game/tap_n_tilt_game.dart';

class TiltBarComponent extends PositionComponent with HasGameReference<TapNTiltGame> {
  TiltBarComponent({
    required Vector2 position,
  }) : super(
          position: position,
          size: Vector2(180, 16),
          anchor: Anchor.center,
        );

  double _tiltAngle = 0.0; // -1 to 1
  double _targetTilt = 0.0;
  
  // Colors for gradient effect
  static const _barColorLeft = Color(0xFF5C6BC0);
  static const _barColorRight = Color(0xFFFFCA28);
  static const _capColor = Color(0xFF37474F);

  double get tiltAngle => _tiltAngle;

  void setTilt(double tilt) {
    _targetTilt = tilt.clamp(-1.0, 1.0);
  }

  /// Returns the tilt influence for a ball at the given position
  /// Returns value from -1 to 1 indicating direction ball should move
  double getTiltInfluence(Vector2 ballPos) {
    // Check if ball is near the bar vertically
    final verticalDistance = (ballPos.y - position.y).abs();
    if (verticalDistance > 60) return 0.0;

    // Check if ball is within horizontal range of the bar
    final barHalfWidth = size.x / 2;
    final horizontalDistance = (ballPos.x - position.x).abs();
    if (horizontalDistance > barHalfWidth + 30) return 0.0;

    // Calculate influence based on proximity and tilt angle
    final proximity = 1.0 - (verticalDistance / 60);
    return _tiltAngle * proximity * 1.5;
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    
    // Translate to center of component (since Flame renders from top-left)
    canvas.translate(size.x / 2, size.y / 2);
    
    // Rotate around center based on tilt
    canvas.rotate(_tiltAngle * 0.4); // Max 0.4 radians (~23 degrees)

    final barWidth = size.x;
    final barHeight = size.y;
    final halfWidth = barWidth / 2;
    final halfHeight = barHeight / 2;

    // Draw shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: const Offset(3, 3),
          width: barWidth,
          height: barHeight,
        ),
        Radius.circular(barHeight / 2),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.3),
    );

    // Bar gradient
    final barGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: const [
        _barColorLeft,
        _barColorRight,
      ],
    );

    // Draw main bar
    final barRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: barWidth, height: barHeight),
      Radius.circular(barHeight / 2),
    );

    canvas.drawRRect(
      barRect,
      Paint()
        ..shader = barGradient.createShader(
          Rect.fromCenter(center: Offset.zero, width: barWidth, height: barHeight),
        ),
    );

    // Highlight on top
    canvas.drawLine(
      Offset(-halfWidth + 20, -halfHeight + 3),
      Offset(halfWidth - 20, -halfHeight + 3),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.4)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    // End caps
    final capRadius = barHeight / 2 + 4;
    
    // Left cap
    canvas.drawCircle(
      Offset(-halfWidth + barHeight / 2, 0),
      capRadius,
      Paint()..color = _capColor,
    );
    canvas.drawCircle(
      Offset(-halfWidth + barHeight / 2, 0),
      capRadius * 0.6,
      Paint()..color = _capColor.withValues(alpha: 0.6),
    );

    // Right cap
    canvas.drawCircle(
      Offset(halfWidth - barHeight / 2, 0),
      capRadius,
      Paint()..color = _capColor,
    );
    canvas.drawCircle(
      Offset(halfWidth - barHeight / 2, 0),
      capRadius * 0.6,
      Paint()..color = _capColor.withValues(alpha: 0.6),
    );

    canvas.restore();
  }

  @override
  void update(double dt) {
    // Smooth tilt transition
    _tiltAngle += (_targetTilt - _tiltAngle) * min(1.0, dt * 8);
  }
}

