import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show TextStyle, FontWeight, Shadow;

import '../world/world_state.dart';
import 'iso.dart';

/// Bir yapıyı izometrik, yükseltilmiş bir kutu olarak çizer.
///
/// Şimdilik basit geometri; ileride yerine çizilmiş sprite'lar konacak.
class BuildingComponent extends PositionComponent {
  BuildingComponent({required this.building, required this.iso})
    : super(
        priority: Iso.depth(
          building.x + building.type.width,
          building.y + building.type.depth,
        ),
      );

  final PlacedBuilding building;
  final Iso iso;
  bool selected = false;

  late final Paint _top = Paint()..color = building.type.color;
  late final Paint _left = Paint()..color = _shade(building.type.color, 0.78);
  late final Paint _right = Paint()..color = _shade(building.type.color, 0.6);
  final _outline = Paint()
    ..color = const Color(0x55000000)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;
  final _selected = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;

  late final TextPaint _label = TextPaint(
    style: const TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
      shadows: [Shadow(blurRadius: 3, color: Color(0x99000000))],
    ),
  );

  static Color _shade(Color c, double f) =>
      Color.from(alpha: c.a, red: c.r * f, green: c.g * f, blue: c.b * f);

  @override
  void render(Canvas canvas) {
    final b = building;
    final x0 = b.x.toDouble();
    final y0 = b.y.toDouble();
    final x1 = x0 + b.type.width;
    final y1 = y0 + b.type.depth;
    final h = Vector2(0, -b.type.height);

    // Tabanın dört köşesi.
    final n = iso.toWorld(x0, y0); // üst
    final e = iso.toWorld(x1, y0); // sağ
    final s = iso.toWorld(x1, y1); // alt
    final w = iso.toWorld(x0, y1); // sol

    Path quad(Vector2 a, Vector2 b, Vector2 c, Vector2 d) => Path()
      ..moveTo(a.x, a.y)
      ..lineTo(b.x, b.y)
      ..lineTo(c.x, c.y)
      ..lineTo(d.x, d.y)
      ..close();

    final left = quad(w, s, s + h, w + h);
    final right = quad(s, e, e + h, s + h);
    final top = quad(n + h, e + h, s + h, w + h);

    canvas
      ..drawPath(left, _left)
      ..drawPath(right, _right)
      ..drawPath(top, _top)
      ..drawPath(left, _outline)
      ..drawPath(right, _outline)
      ..drawPath(top, _outline);
    if (selected) canvas.drawPath(top, _selected);

    final center = iso.toWorld((x0 + x1) / 2, (y0 + y1) / 2) + h;
    _label.render(canvas, b.type.emoji, center, anchor: Anchor.center);
  }
}
