import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _confettiController;
  late AnimationController _bucketController;
  late AnimationController _titleController;
  
  final List<_ConfettiPiece> _confetti = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
    
    _bucketController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    
    _titleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    // Generate confetti
    for (int i = 0; i < 30; i++) {
      _confetti.add(_ConfettiPiece(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        color: [
          const Color(0xFFE53935),
          const Color(0xFFFFEB3B),
          const Color(0xFF1E88E5),
          const Color(0xFF43A047),
          const Color(0xFFAB47BC),
          const Color(0xFFFF7043),
        ][_random.nextInt(6)],
        size: 8 + _random.nextDouble() * 12,
        speed: 0.3 + _random.nextDouble() * 0.5,
        rotation: _random.nextDouble() * pi * 2,
      ));
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _bucketController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF7C4DFF),
              Color(0xFF536DFE),
              Color(0xFF448AFF),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Animated confetti
              AnimatedBuilder(
                animation: _confettiController,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size.infinite,
                    painter: _ConfettiPainter(
                      confetti: _confetti,
                      progress: _confettiController.value,
                    ),
                  );
                },
              ),
              
              // Main content
              Center(
                child: Column(
                  children: [
                    const Spacer(flex: 1),
                    
                    // Title
                    AnimatedBuilder(
                      animation: _titleController,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: Curves.elasticOut.transform(_titleController.value),
                          child: child,
                        );
                      },
                      child: Column(
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [
                                Color(0xFFFF5252),
                                Color(0xFFFFEB3B),
                                Color(0xFF4CAF50),
                              ],
                            ).createShader(bounds),
                            child: const Text(
                              'Tap & Tilt',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: Colors.black38,
                                    offset: Offset(3, 3),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00BCD4),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  offset: const Offset(2, 2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: const Text(
                              'COLOR DROP',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const Spacer(flex: 1),
                    
                    // Play button
                    _PlayButton(
                      onPressed: () => context.go('/game'),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Secondary buttons row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _SecondaryButton(
                          icon: Icons.monetization_on,
                          label: 'SHOP',
                          color: const Color(0xFFFF7043),
                          onPressed: () {
                            // TODO: Implement shop
                          },
                        ),
                        const SizedBox(width: 20),
                        _SecondaryButton(
                          icon: Icons.block,
                          label: 'NO ADS',
                          color: const Color(0xFFEF5350),
                          onPressed: () {
                            // TODO: Implement remove ads
                          },
                        ),
                      ],
                    ),
                    
                    const Spacer(flex: 1),
                    
                    // Buckets at bottom
                    AnimatedBuilder(
                      animation: _bucketController,
                      builder: (context, child) {
                        final bounce = sin(_bucketController.value * pi) * 5;
                        return Transform.translate(
                          offset: Offset(0, -bounce),
                          child: child,
                        );
                      },
                      child: const _BucketsRow(),
                    ),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayButton extends StatefulWidget {
  const _PlayButton({required this.onPressed});
  
  final VoidCallback onPressed;

  @override
  State<_PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<_PlayButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final scale = _isPressed ? 0.95 : 1.0 + _pulseController.value * 0.03;
          return Transform.scale(
            scale: scale,
            child: child,
          );
        },
        child: Container(
          width: 200,
          height: 65,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF64B5F6),
                Color(0xFF1E88E5),
                Color(0xFF1565C0),
              ],
            ),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.5),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                offset: const Offset(0, 6),
                blurRadius: 8,
              ),
              BoxShadow(
                color: const Color(0xFF1E88E5).withValues(alpha: 0.5),
                offset: const Offset(0, 2),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'PLAY',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 4,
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
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color,
              Color.lerp(color, Colors.black, 0.2)!,
            ],
          ),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: Color.lerp(color, Colors.white, 0.3)!,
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BucketsRow extends StatelessWidget {
  const _BucketsRow();

  @override
  Widget build(BuildContext context) {
    // Only 3 colors/buckets
    final colors = [
      const Color(0xFFE53935),
      const Color(0xFFFFEB3B),
      const Color(0xFF1E88E5),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: colors.map((color) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: _Bucket(color: color),
        );
      }).toList(),
    );
  }
}

class _Bucket extends StatelessWidget {
  const _Bucket({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(60, 50),
      painter: _BucketPainter(color: color),
    );
  }
}

class _BucketPainter extends CustomPainter {
  _BucketPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final darkShade = Color.lerp(color, Colors.black, 0.3)!;
    final lightShade = Color.lerp(color, Colors.white, 0.3)!;

    // Bucket body
    final bodyPath = Path();
    bodyPath.moveTo(size.width * 0.15, 8);
    bodyPath.lineTo(size.width * 0.85, 8);
    bodyPath.lineTo(size.width * 0.9, size.height);
    bodyPath.lineTo(size.width * 0.1, size.height);
    bodyPath.close();

    // Shadow
    canvas.save();
    canvas.translate(3, 3);
    canvas.drawPath(
      bodyPath,
      Paint()..color = Colors.black.withValues(alpha: 0.3),
    );
    canvas.restore();

    // Gradient fill
    final gradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [darkShade, color, lightShade, color, darkShade],
      stops: const [0.0, 0.2, 0.5, 0.8, 1.0],
    );

    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = gradient.createShader(
          Rect.fromLTWH(0, 0, size.width, size.height),
        ),
    );

    // Rim
    final rimRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, 12),
      const Radius.circular(4),
    );

    final rimGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [lightShade, color, darkShade],
    );

    canvas.drawRRect(
      rimRect,
      Paint()
        ..shader = rimGradient.createShader(
          Rect.fromLTWH(0, 0, size.width, 12),
        ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ConfettiPiece {
  _ConfettiPiece({
    required this.x,
    required this.y,
    required this.color,
    required this.size,
    required this.speed,
    required this.rotation,
  });

  double x;
  double y;
  final Color color;
  final double size;
  final double speed;
  double rotation;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.confetti, required this.progress});

  final List<_ConfettiPiece> confetti;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final piece in confetti) {
      final x = piece.x * size.width;
      var y = (piece.y + progress * piece.speed) % 1.2 * size.height;
      
      // Sway motion
      final swayX = x + sin(y * 0.02 + piece.rotation) * 20;
      
      canvas.save();
      canvas.translate(swayX, y);
      canvas.rotate(piece.rotation + progress * 2);

      // Draw confetti piece (rectangle or diamond)
      if (piece.size > 12) {
        // Diamond
        final path = Path();
        path.moveTo(0, -piece.size / 2);
        path.lineTo(piece.size / 3, 0);
        path.lineTo(0, piece.size / 2);
        path.lineTo(-piece.size / 3, 0);
        path.close();
        canvas.drawPath(path, Paint()..color = piece.color);
      } else {
        // Rectangle
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece.size,
            height: piece.size * 0.6,
          ),
          Paint()..color = piece.color,
        );
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}

