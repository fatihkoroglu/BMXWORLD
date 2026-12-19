import 'dart:math' as math;

import 'package:vector_math/vector_math.dart';

/// Parkur yüzeyinin tek bir doğru parçası.
class Segment {
  Segment(this.a, this.b) {
    final d = (b - a)..normalize();
    // Çizgi soldan sağa giderken açık taraf (hava) sol eldedir.
    normal = Vector2(d.y, -d.x);
  }

  final Vector2 a;
  final Vector2 b;

  /// Havaya (açık tarafa) bakan birim normal.
  late final Vector2 normal;

  /// [p] noktasına en yakın parça üzerindeki nokta.
  Vector2 closest(Vector2 p) => a + (b - a) * param(p);

  /// En yakın noktanın parça üzerindeki konumu (0 = a, 1 = b).
  double param(Vector2 p) {
    final ab = b - a;
    return ((p - a).dot(ab) / ab.length2).clamp(0.0, 1.0);
  }
}

/// Dekor öğesi: parkur boyunca çizilen ağaç, koni vb.
class Decoration {
  const Decoration(this.kind, this.x, this.y);
  final String kind;
  final double x;
  final double y;
}

/// Kaykay parkı parkuru. Koordinatlar metre; y aşağı doğru artar,
/// zemin y = 0'dadır. Yüzey soldan sağa tek bir çizgidir, altı doludur.
class Track {
  Track(this.points)
    : segments = [
        for (var i = 0; i < points.length - 1; i++)
          Segment(points[i], points[i + 1]),
      ];

  final List<Vector2> points;
  final List<Segment> segments;

  /// Düşünce yeniden doğulacak düz noktalar (x koordinatları).
  List<double> spawnXs = const [];
  List<Decoration> decorations = const [];
  double get minX => points.first.x;
  double get maxX => points.last.x;

  /// [p] noktasının yüzeye uzaklığı (yaklaşık, işaretsiz).
  double distanceTo(Vector2 p) {
    var best = double.infinity;
    for (final s in segments) {
      final d = (p - s.closest(p)).length;
      if (d < best) best = d;
    }
    return best;
  }

  /// Hazır kaykay parkı: iki ucta quarter pipe, arada kicker, funbox,
  /// atlama boşluğu ve pump dalgaları.
  factory Track.skatepark() {
    final pts = <Vector2>[];
    void add(double x, double y) => pts.add(Vector2(x, y));
    void arc(double cx, double cy, double r, double from, double to) {
      const steps = 18;
      for (var i = 0; i <= steps; i++) {
        final t = from + (to - from) * i / steps;
        add(cx + r * math.cos(t), cy + r * math.sin(t));
      }
    }

    void curve(double x0, double y0, double x1, double y1, {int steps = 8}) {
      // Yumuşak çıkış rampası (kicker): dibi düz, ucu dik.
      for (var i = 1; i <= steps; i++) {
        final t = i / steps;
        add(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t * t);
      }
    }

    // Sol duvar ve üst platform.
    add(-4, -30);
    add(-4, -5);
    add(0, -5);
    // Sol quarter pipe (yarıçap 5 m).
    arc(5, -5, 5, math.pi, math.pi / 2);
    // Düzlük -> küçük kicker.
    add(15, 0);
    curve(15, 0, 19, -1.6);
    add(19.05, 0);
    // Funbox.
    add(30, 0);
    add(34, -1.5);
    add(40, -1.5);
    add(44, 0);
    // Büyük atlama: kicker + masa (table top) + iniş rampası.
    add(52, 0);
    curve(52, 0, 56, -2, steps: 10);
    add(59, -2);
    add(65, 0);
    // Pump dalgaları.
    add(76, 0);
    for (var i = 1; i <= 24; i++) {
      final x = 76 + i * 0.5;
      add(x, -0.5 * (1 - math.cos(i / 24 * 4 * math.pi)) / 2 * 1.6);
    }
    add(96, 0);
    // Sağ quarter pipe ve platform.
    arc(96, -5, 5, math.pi / 2, 0);
    add(105, -5);
    add(105, -30);

    return Track(pts)
      ..spawnXs = const [8, 26, 48, 72, 92]
      ..decorations = const [
        Decoration('tree', 10, 0),
        Decoration('cone', 24, 0),
        Decoration('tree', 47, 0),
        Decoration('cone', 67, 0),
        Decoration('tree', 73, 0),
        Decoration('tree', 91, 0),
      ];
  }
}
