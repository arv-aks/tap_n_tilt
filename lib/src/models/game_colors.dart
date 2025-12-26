import 'dart:ui';

/// Game colors used for balls and buckets (3 colors only)
enum GameColor {
  red(Color(0xFFE53935), 'Red'),
  yellow(Color(0xFFFFEB3B), 'Yellow'),
  blue(Color(0xFF1E88E5), 'Blue');

  const GameColor(this.color, this.name);
  
  final Color color;
  final String name;
  
  /// Darker shade for bucket/ball shadows
  Color get darkShade => Color.lerp(color, const Color(0xFF000000), 0.3)!;
  
  /// Lighter shade for highlights
  Color get lightShade => Color.lerp(color, const Color(0xFFFFFFFF), 0.3)!;
}

