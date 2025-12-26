import 'package:flame/components.dart';
import 'package:flame_svg/flame_svg.dart';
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
  
  late Svg _svg;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Load the SVG asset
    _svg = await Svg.load(gameColor.bucketAsset);
    
    // Add the SVG component as a child
    final svgComponent = SvgComponent(
      svg: _svg,
      size: size,
      anchor: Anchor.topLeft,
    );
    add(svgComponent);
  }

  @override
  bool containsPoint(Vector2 point) {
    // Check if point is within bucket opening area
    final localPoint = point - position + Vector2(size.x / 2, 0);
    
    // Check if ball is in the bucket's horizontal range and near the top
    final margin = size.x * 0.1;
    return localPoint.x > margin &&
        localPoint.x < size.x - margin &&
        localPoint.y > -15 &&
        localPoint.y < size.y * 0.5;
  }
}
