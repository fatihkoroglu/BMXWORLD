import 'dart:math' as math;

import 'package:flame/components.dart';

/// İzometrik (2:1) koordinat dönüşümleri.
///
/// Kare (tile) koordinatı (tx, ty), dünya düzleminde bir eşkenar dörtgenin
/// üst köşesine karşılık gelir.
class Iso {
  const Iso({this.tileWidth = 64, this.tileHeight = 32});

  final double tileWidth;
  final double tileHeight;

  double get halfW => tileWidth / 2;
  double get halfH => tileHeight / 2;

  /// Kare koordinatını dünya (ekran düzlemi) koordinatına çevirir.
  Vector2 toWorld(double tx, double ty) =>
      Vector2((tx - ty) * halfW, (tx + ty) * halfH);

  /// Dünya koordinatını kesirli kare koordinatına çevirir.
  Vector2 toTile(Vector2 world) {
    final a = world.x / halfW;
    final b = world.y / halfH;
    return Vector2((a + b) / 2, (b - a) / 2);
  }

  /// Dünya koordinatının üstünde bulunduğu karenin tam sayı koordinatı.
  (int, int) tileAt(Vector2 world) {
    final t = toTile(world);
    return (t.x.floor(), t.y.floor());
  }

  /// Bir noktanın ekranda öne/arkaya göre sıralama değeri.
  static int depth(num tx, num ty) => ((tx + ty) * 10).round();

  static double clampZoom(double z) => math.min(2.5, math.max(0.4, z));
}
