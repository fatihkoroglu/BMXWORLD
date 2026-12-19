import 'dart:math' as math;
import 'dart:ui';

import 'bike_physics.dart';
import 'bike_spec.dart';

/// Bisikleti ve sürücüyü yerel koordinatlarda (metre) çizer.
///
/// Orijin iki göbeğin ortası, x ileri, y aşağı. Hem oyunda hem bisiklet
/// seçim ekranında kullanılır.
class BikePainter {
  BikePainter(this.spec);

  final BikeSpec spec;

  late final _frame = Paint()
    ..color = spec.frameColor
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.075
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final _tire = Paint()
    ..color = const Color(0xFF1A1A1A)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.085;
  late final _rim = Paint()
    ..color = spec.rimColor
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.04;
  final _spoke = Paint()
    ..color = const Color(0xCCDDDDDD)
    ..strokeWidth = 0.015;
  final _dark = Paint()
    ..color = const Color(0xFF222222)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.06
    ..strokeCap = StrokeCap.round;
  late final _shirt = Paint()
    ..color = spec.shirtColor
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.17
    ..strokeCap = StrokeCap.round;
  final _pants = Paint()
    ..color = const Color(0xFF2B2D42)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.14
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final _skin = Paint()
    ..color = const Color(0xFFE0AC69)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.08
    ..strokeCap = StrokeCap.round;
  late final _helmet = Paint()..color = spec.helmetColor;
  final _visor = Paint()..color = const Color(0xFF111111);
  final _face = Paint()..color = const Color(0xFFE0AC69);
  final _shoe = Paint()..color = const Color(0xFFFFFFFF);

  static const r = BikePhysics.radius;
  static const hx = BikePhysics.wheelBase / 2;

  void _wheel(Canvas c, double x, double spin) {
    c.drawCircle(Offset(x, 0), r - 0.045, _tire);
    c.drawCircle(Offset(x, 0), r - 0.11, _rim);
    for (var i = 0; i < 6; i++) {
      final a = spin + i * math.pi / 3;
      c.drawLine(
        Offset(x, 0),
        Offset(x + math.cos(a) * (r - 0.12), math.sin(a) * (r - 0.12)),
        _spoke,
      );
    }
    c.drawCircle(Offset(x, 0), 0.04, Paint()..color = spec.rimColor);
  }

  /// [lean]: -1..1 (1 = arkaya yatmış), [crashed]: düşmüş poz.
  void paint(
    Canvas c, {
    double rearSpin = 0,
    double frontSpin = 0,
    double lean = 0,
    bool crashed = false,
    double crank = 0,
  }) {
    _wheel(c, -hx, rearSpin);
    _wheel(c, hx, frontSpin);

    const bb = Offset(-0.06, 0.03);
    const seat = Offset(-0.24, -0.36);
    const headTop = Offset(0.36, -0.42);
    const headBot = Offset(0.4, -0.22);
    final frame = Path()
      ..moveTo(-hx, 0)
      ..lineTo(bb.dx, bb.dy)
      ..lineTo(headBot.dx, headBot.dy)
      ..lineTo(headTop.dx, headTop.dy)
      ..lineTo(seat.dx, seat.dy)
      ..lineTo(-hx, 0)
      ..moveTo(bb.dx, bb.dy)
      ..lineTo(seat.dx, seat.dy)
      ..moveTo(headBot.dx, headBot.dy)
      ..lineTo(hx, 0);
    c.drawPath(frame, _frame);
    // Gidon.
    const bar = Offset(0.3, -0.66);
    c.drawLine(headTop, bar, _dark);
    c.drawLine(bar, bar + const Offset(0.1, 0.04), _dark);
    // Sele.
    c.drawLine(
      seat + const Offset(-0.08, -0.03),
      seat + const Offset(0.08, -0.03),
      _dark,
    );

    // Pedallar ve krank.
    final ca = crank;
    final p1 = bb + Offset(math.cos(ca) * 0.17, math.sin(ca) * 0.17);
    final p2 = bb - Offset(math.cos(ca) * 0.17, math.sin(ca) * 0.17);
    c.drawLine(p1, p2, _dark);

    if (crashed) return;

    // Sürücü.
    final shift = Offset(-0.12 * lean, 0.04 * lean.abs());
    final hip = const Offset(-0.18, -0.75) + shift;
    final shoulder = const Offset(0.1, -1.24) + shift * 1.6;
    final head = const Offset(0.2, -1.45) + shift * 1.8;
    Offset knee(Offset foot) {
      final mid = (hip + foot) / 2;
      return mid + const Offset(0.16, -0.06);
    }

    final leg = Path();
    for (final f in [p2, p1]) {
      final k = knee(f);
      leg
        ..moveTo(hip.dx, hip.dy)
        ..lineTo(k.dx, k.dy)
        ..lineTo(f.dx, f.dy);
    }
    c.drawPath(leg, _pants);
    for (final f in [p1, p2]) {
      c.drawOval(
        Rect.fromCenter(
          center: f + const Offset(0.03, 0),
          width: 0.16,
          height: 0.08,
        ),
        _shoe,
      );
    }
    c.drawLine(hip, shoulder, _shirt);
    final elbow = (shoulder + bar) / 2 + const Offset(-0.02, 0.08);
    c.drawLine(shoulder, elbow, _shirt..strokeWidth = 0.1);
    _shirt.strokeWidth = 0.17;
    c.drawLine(elbow, bar, _skin);
    // Kafa ve kask.
    c.drawCircle(head + const Offset(0.02, 0.03), 0.12, _face);
    c.drawArc(
      Rect.fromCircle(center: head, radius: 0.16),
      math.pi * 0.95,
      math.pi * 1.15,
      true,
      _helmet,
    );
    c.drawRect(
      Rect.fromLTWH(head.dx + 0.06, head.dy - 0.02, 0.12, 0.04),
      _visor,
    );
  }
}
