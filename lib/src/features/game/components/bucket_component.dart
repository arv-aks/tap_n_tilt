import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:tap_n_tilt/src/models/game_colors.dart';

class BucketComponent extends PositionComponent {
  BucketComponent({
    required this.gameColor,
    required Vector2 position,
    required Vector2 size,
  }) : super(
          position: position,
          size: size,
          anchor: Anchor.topCenter,
        );

  final GameColor gameColor;
  
  // Bucket dimensions
  double get bucketWidth => size.x;
  double get bucketHeight => size.y;
  double get rimHeight => 8;
  double get taperAmount => bucketWidth * 0.15;

  @override
  void render(Canvas canvas) {
    // Bucket body path (trapezoid shape)
    final bodyPath = Path();
    bodyPath.moveTo(taperAmount, rimHeight);
    bodyPath.lineTo(bucketWidth - taperAmount, rimHeight);
    bodyPath.lineTo(bucketWidth - taperAmount * 0.3, bucketHeight);
    bodyPath.lineTo(taperAmount * 0.3, bucketHeight);
    bodyPath.close();

    // Draw bucket shadow
    canvas.save();
    canvas.translate(4, 4);
    canvas.drawPath(
      bodyPath,
      Paint()..color = Colors.black.withValues(alpha: 0.3),
    );
    canvas.restore();

    // Bucket gradient
    final bodyGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        gameColor.darkShade,
        gameColor.color,
        gameColor.lightShade,
        gameColor.color,
        gameColor.darkShade,
      ],
      stops: const [0.0, 0.2, 0.5, 0.8, 1.0],
    );

    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = bodyGradient.createShader(
          Rect.fromLTWH(0, rimHeight, bucketWidth, bucketHeight - rimHeight),
        ),
    );

    // Bucket rim
    final rimPath = Path();
    rimPath.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, bucketWidth, rimHeight * 2),
        const Radius.circular(4),
      ),
    );

    final rimGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        gameColor.lightShade,
        gameColor.color,
        gameColor.darkShade,
      ],
    );

    canvas.drawPath(
      rimPath,
      Paint()
        ..shader = rimGradient.createShader(
          Rect.fromLTWH(0, 0, bucketWidth, rimHeight * 2),
        ),
    );

    // Inner shadow (bucket opening)
    final innerPath = Path();
    innerPath.addOval(
      Rect.fromLTWH(
        taperAmount * 0.5,
        rimHeight * 0.5,
        bucketWidth - taperAmount,
        rimHeight,
      ),
    );
    canvas.drawPath(
      innerPath,
      Paint()..color = Colors.black.withValues(alpha: 0.4),
    );

    // Highlight on rim
    canvas.drawLine(
      Offset(bucketWidth * 0.2, rimHeight * 0.5),
      Offset(bucketWidth * 0.4, rimHeight * 0.5),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.5)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool containsPoint(Vector2 point) {
    // Check if point is within bucket opening area
    final localPoint = point - position + Vector2(size.x / 2, 0);
    
    // More forgiving collision - just check if ball is in the bucket's horizontal range
    // and below a certain Y threshold
    return localPoint.x > taperAmount * 0.5 &&
        localPoint.x < bucketWidth - taperAmount * 0.5 &&
        localPoint.y > -10 &&
        localPoint.y < bucketHeight * 0.5;
  }
}

