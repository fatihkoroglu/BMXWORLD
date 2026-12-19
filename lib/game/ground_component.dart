import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../world/world_state.dart';
import 'iso.dart';

/// Boş arazi: çimen karelerden oluşan izometrik zemin.
///
/// Dokunma ve sürükleme olaylarını yakalar; ekranın her yerine dokunulabilir
/// olsun diye [containsLocalPoint] her zaman true döner.
class GroundComponent extends PositionComponent
    with TapCallbacks, DragCallbacks {
  GroundComponent({
    required this.world,
    required this.iso,
    required this.onTileTap,
    required this.onPan,
  }) : super(priority: -1000000);

  final WorldState world;
  final Iso iso;
  final void Function(int tx, int ty) onTileTap;
  final void Function(Vector2 screenDelta) onPan;

  final _grassA = Paint()..color = const Color(0xFF7BC950);
  final _grassB = Paint()..color = const Color(0xFF6DBB44);
  final _edge = Paint()
    ..color = const Color(0x22000000)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  final _dirtL = Paint()..color = const Color(0xFF9C6B3C);
  final _dirtR = Paint()..color = const Color(0xFF7F5530);

  /// Belirli bir kare vurgulanır (ör. taşınacak yapının yeri).
  (int, int)? highlight;
  final _highlight = Paint()..color = const Color(0x66FFFFFF);

  @override
  bool containsLocalPoint(Vector2 point) => true;

  Path _tile(int tx, int ty) {
    final top = iso.toWorld(tx.toDouble(), ty.toDouble());
    return Path()
      ..moveTo(top.x, top.y)
      ..lineTo(top.x + iso.halfW, top.y + iso.halfH)
      ..lineTo(top.x, top.y + iso.tileHeight)
      ..lineTo(top.x - iso.halfW, top.y + iso.halfH)
      ..close();
  }

  @override
  void render(Canvas canvas) {
    final c = world.columns.toDouble();
    final r = world.rows.toDouble();
    // Arazinin toprak kenarları (kalınlık hissi için).
    const thick = 14.0;
    final left = iso.toWorld(0, r);
    final bottom = iso.toWorld(c, r);
    final right = iso.toWorld(c, 0);
    canvas.drawPath(
      Path()
        ..moveTo(left.x, left.y)
        ..lineTo(bottom.x, bottom.y)
        ..lineTo(bottom.x, bottom.y + thick)
        ..lineTo(left.x, left.y + thick)
        ..close(),
      _dirtL,
    );
    canvas.drawPath(
      Path()
        ..moveTo(bottom.x, bottom.y)
        ..lineTo(right.x, right.y)
        ..lineTo(right.x, right.y + thick)
        ..lineTo(bottom.x, bottom.y + thick)
        ..close(),
      _dirtR,
    );

    for (var y = 0; y < world.rows; y++) {
      for (var x = 0; x < world.columns; x++) {
        final p = _tile(x, y);
        canvas.drawPath(p, (x + y).isEven ? _grassA : _grassB);
        canvas.drawPath(p, _edge);
      }
    }
    final h = highlight;
    if (h != null) canvas.drawPath(_tile(h.$1, h.$2), _highlight);
  }

  @override
  void onTapUp(TapUpEvent event) {
    final (tx, ty) = iso.tileAt(event.localPosition);
    if (tx >= 0 && ty >= 0 && tx < world.columns && ty < world.rows) {
      onTileTap(tx, ty);
    }
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    onPan(event.deviceDelta);
  }
}
