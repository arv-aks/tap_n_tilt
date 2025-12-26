import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:tap_n_tilt/src/features/game/tap_n_tilt_game.dart';

class HudComponent extends PositionComponent with HasGameReference<TapNTiltGame> {
  HudComponent() : super(priority: 100);

  @override
  Future<void> onLoad() async {
    size = Vector2(game.size.x, 80);
    position = Vector2(0, 10);
  }

  @override
  void render(Canvas canvas) {
    final centerX = size.x / 2;

    // Draw score background
    final scoreBgRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(centerX, 25), width: 140, height: 40),
      const Radius.circular(20),
    );
    
    canvas.drawRRect(
      scoreBgRect,
      Paint()..color = Colors.black.withValues(alpha: 0.3),
    );

    // Draw score text
    final scoreText = 'SCORE: ${game.gameState.score}';
    final scorePainter = TextPainter(
      text: TextSpan(
        text: scoreText,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              color: Colors.black54,
              offset: Offset(1, 1),
              blurRadius: 2,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    scorePainter.layout();
    scorePainter.paint(
      canvas,
      Offset(centerX - scorePainter.width / 2, 15),
    );

    // Draw lives (hearts) on the right
    final livesStartX = size.x - 100;
    for (int i = 0; i < 3; i++) {
      final isFilled = i < game.gameState.lives;
      _drawHeart(
        canvas,
        Offset(livesStartX + i * 30, 25),
        isFilled,
      );
    }
  }

  void _drawHeart(Canvas canvas, Offset center, bool filled) {
    final path = Path();
    final size = 12.0;
    
    path.moveTo(center.dx, center.dy + size * 0.3);
    path.cubicTo(
      center.dx - size, center.dy - size * 0.5,
      center.dx - size, center.dy + size * 0.2,
      center.dx, center.dy + size,
    );
    path.cubicTo(
      center.dx + size, center.dy + size * 0.2,
      center.dx + size, center.dy - size * 0.5,
      center.dx, center.dy + size * 0.3,
    );

    if (filled) {
      // Filled heart
      canvas.drawPath(
        path,
        Paint()..color = const Color(0xFFE53935),
      );
      // Highlight
      canvas.drawCircle(
        Offset(center.dx - 4, center.dy - 2),
        3,
        Paint()..color = Colors.white.withValues(alpha: 0.5),
      );
    } else {
      // Empty heart outline
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }
}

