import 'dart:math';
import 'package:flutter/material.dart';

class GameOverOverlay extends StatefulWidget {
  const GameOverOverlay({
    super.key,
    required this.score,
    required this.bestScore,
    required this.onRetry,
    required this.onHome,
  });

  final int score;
  final int bestScore;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _confettiController;
  late Animation<double> _slideAnimation;
  
  final List<_FloatingBall> _balls = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    
    _slideAnimation = CurvedAnimation(
      parent: _slideController,
      curve: Curves.elasticOut,
    );
    
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
    
    _slideController.forward();
    
    // Generate floating balls
    for (int i = 0; i < 12; i++) {
      _balls.add(_FloatingBall(
        x: _random.nextDouble(),
        y: _random.nextDouble() * 2 - 0.5,
        color: [
          const Color(0xFFE53935),
          const Color(0xFFFFEB3B),
          const Color(0xFF1E88E5),
          const Color(0xFF43A047),
          const Color(0xFFAB47BC),
          const Color(0xFFFF7043),
        ][_random.nextInt(6)],
        size: 20 + _random.nextDouble() * 30,
        speed: 0.2 + _random.nextDouble() * 0.3,
      ));
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        color: Colors.black.withValues(alpha: 0.7),
        child: Stack(
          children: [
            // Floating balls background
            AnimatedBuilder(
              animation: _confettiController,
              builder: (context, child) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: _FloatingBallsPainter(
                    balls: _balls,
                    progress: _confettiController.value,
                  ),
                );
              },
            ),
            
            // Content
            Center(
              child: ScaleTransition(
                scale: _slideAnimation,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 32),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF512DA8),
                        Color(0xFF311B92),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFFB388FF),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title banner
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFD32F2F),
                              Color(0xFFB71C1C),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              offset: const Offset(0, 4),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Text(
                          'GAME OVER!',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 2,
                            shadows: [
                              Shadow(
                                color: Colors.black38,
                                offset: Offset(2, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Score
                      Text(
                        'SCORE:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      Text(
                        '${widget.score}',
                        style: const TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFFFD54F),
                          shadows: [
                            Shadow(
                              color: Colors.black38,
                              offset: Offset(2, 2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      
                      // Best score
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'BEST: ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                          Text(
                            '${widget.bestScore}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Retry button
                      _ActionButton(
                        label: 'RETRY',
                        icon: Icons.play_arrow,
                        colors: const [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                        onPressed: widget.onRetry,
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Home button
                      _ActionButton(
                        label: 'HOME',
                        icon: Icons.home,
                        colors: const [Color(0xFF78909C), Color(0xFF455A64)],
                        onPressed: widget.onHome,
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Watch ad button (placeholder)
                      _ActionButton(
                        label: 'WATCH AD',
                        icon: Icons.play_circle_outline,
                        colors: const [Color(0xFF7B1FA2), Color(0xFF4A148C)],
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD54F),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            '+3 LIVES!',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4A148C),
                            ),
                          ),
                        ),
                        onPressed: () {
                          // TODO: Implement rewarded ad
                        },
                      ),
                    ],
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

class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.colors,
    required this.onPressed,
    this.trailing,
  });

  final String label;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onPressed;
  final Widget? trailing;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: widget.colors,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                offset: const Offset(0, 4),
                blurRadius: 6,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              if (widget.trailing != null) ...[
                const SizedBox(width: 12),
                widget.trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingBall {
  _FloatingBall({
    required this.x,
    required this.y,
    required this.color,
    required this.size,
    required this.speed,
  });

  double x;
  double y;
  final Color color;
  final double size;
  final double speed;
}

class _FloatingBallsPainter extends CustomPainter {
  _FloatingBallsPainter({required this.balls, required this.progress});

  final List<_FloatingBall> balls;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final ball in balls) {
      final x = ball.x * size.width;
      var y = (ball.y + progress * ball.speed) % 1.5 * size.height;
      
      // Draw ball with gradient
      final rect = Rect.fromCircle(
        center: Offset(x, y),
        radius: ball.size / 2,
      );
      final gradient = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: [
          Color.lerp(ball.color, Colors.white, 0.3)!,
          ball.color,
          Color.lerp(ball.color, Colors.black, 0.3)!,
        ],
        stops: const [0.0, 0.5, 1.0],
      );

      canvas.drawCircle(
        Offset(x, y),
        ball.size / 2,
        Paint()
          ..shader = gradient.createShader(rect)
          ..color = ball.color.withValues(alpha: 0.6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FloatingBallsPainter oldDelegate) => true;
}

