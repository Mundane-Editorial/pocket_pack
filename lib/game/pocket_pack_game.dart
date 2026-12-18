import 'dart:ui';

import 'package:flame/game.dart';

import '../models/level.dart';
import '../core/theme/theme.dart';

class PocketPackGame extends FlameGame {
  final Level level;
  PocketPackGame(this.level);
  @override
  Color backgroundColor() => forest;
  final _paint = Paint();
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final w = size.x / level.columns, h = size.y / level.rows;
    for (int r = 0; r < level.rows; r++) {
      for (int c = 0; c < level.columns; c++) {
        final rect = Rect.fromLTWH(c * w, r * h, w, h).deflate(2);
        final blocked = level.blocked.contains((r, c));
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          _paint..color = blocked ? ink : cream,
        );
        if (blocked) {
          final center = rect.center;
          _paint
            ..color = sage
            ..strokeWidth = 3;
          canvas.drawLine(
            center - const Offset(6, 6),
            center + const Offset(6, 6),
            _paint,
          );
          canvas.drawLine(
            center - const Offset(6, -6),
            center + const Offset(6, -6),
            _paint,
          );
        }
      }
    }
  }
}
