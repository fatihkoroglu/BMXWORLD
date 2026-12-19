import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/painting.dart' show Color;

import '../world/building_type.dart';
import '../world/world_state.dart';
import 'building_component.dart';
import 'ground_component.dart';
import 'iso.dart';

/// Arazide yapılırken hangi araç seçili.
enum BuildTool { place, move, remove }

/// "Kendi Dünyanı Kur" sahnesi: izometrik arazi, yapı yerleştirme,
/// taşıma ve kaldırma.
class ParkBuilderGame extends FlameGame {
  ParkBuilderGame({required this.state, required this.onMessage});

  final WorldState state;

  /// Arayüze kısa bilgi mesajı göstermek için (ör. "Yer dolu").
  final void Function(String message) onMessage;

  final iso = const Iso();
  late final GroundComponent _ground;
  final Map<int, BuildingComponent> _components = {};

  BuildTool tool = BuildTool.place;
  BuildingType selectedType = BuildingType.bmxPark;

  /// Taşıma aracında seçilmiş yapının kimliği.
  int? movingId;

  @override
  Color backgroundColor() => const Color(0xFF8ED1FC);

  @override
  Future<void> onLoad() async {
    _ground = GroundComponent(
      world: state,
      iso: iso,
      onTileTap: handleTileTap,
      onPan: (d) => camera.viewfinder.position -= d / camera.viewfinder.zoom,
    );
    world.add(_ground);
    camera.viewfinder
      ..anchor = Anchor.center
      ..position = iso.toWorld(state.columns / 2, state.rows / 2)
      ..zoom = 0.8;
    _sync();
    state.addListener(_sync);
  }

  @override
  void onRemove() {
    state.removeListener(_sync);
    super.onRemove();
  }

  void zoomBy(double factor) {
    camera.viewfinder.zoom = Iso.clampZoom(camera.viewfinder.zoom * factor);
  }

  void setTool(BuildTool t) {
    tool = t;
    _setMoving(null);
  }

  /// Sahnedeki bileşenleri [state] ile eşitler.
  void _sync() {
    final live = {for (final b in state.buildings) b.id: b};
    for (final id in _components.keys.toList()) {
      final c = _components[id]!;
      if (live[id] != c.building) {
        c.removeFromParent();
        _components.remove(id);
      }
    }
    for (final b in live.values) {
      if (_components.containsKey(b.id)) continue;
      final c = BuildingComponent(building: b, iso: iso)
        ..selected = b.id == movingId;
      _components[b.id] = c;
      world.add(c);
    }
  }

  void _setMoving(int? id) {
    movingId = id;
    for (final c in _components.values) {
      c.selected = c.building.id == id;
    }
  }

  void handleTileTap(int tx, int ty) {
    final hit = state.buildingAt(tx, ty);
    switch (tool) {
      case BuildTool.place:
        if (hit != null) {
          onMessage(
            '${hit.type.name} burada. Taşımak için "Taşı" aracını seç.',
          );
          return;
        }
        // Dokunulan kare, yapının ortasına denk gelsin.
        final x = tx - (selectedType.width - 1) ~/ 2;
        final y = ty - (selectedType.depth - 1) ~/ 2;
        _report(state.place(selectedType, x, y), selectedType);
      case BuildTool.move:
        final id = movingId;
        if (id == null) {
          if (hit != null) {
            _setMoving(hit.id);
            onMessage('${hit.type.name} seçildi. Yeni yerine dokun.');
          }
          return;
        }
        if (hit?.id == id) {
          _setMoving(null);
          return;
        }
        final b = state.buildings.firstWhere((b) => b.id == id);
        final x = tx - (b.type.width - 1) ~/ 2;
        final y = ty - (b.type.depth - 1) ~/ 2;
        final result = state.move(id, x, y);
        _report(result, b.type);
        if (result == PlaceResult.ok) _setMoving(null);
      case BuildTool.remove:
        if (hit != null && state.remove(hit.id)) {
          onMessage('${hit.type.name} kaldırıldı, ${hit.type.cost} puan iade.');
        }
    }
  }

  void _report(PlaceResult r, BuildingType type) {
    switch (r) {
      case PlaceResult.ok:
        break;
      case PlaceResult.outOfBounds:
        onMessage('${type.name} arazinin dışına taşıyor.');
      case PlaceResult.occupied:
        onMessage('Orası dolu, başka bir yer dene.');
      case PlaceResult.notEnoughPoints:
        onMessage('Yeterli puan yok (${type.cost} gerekli).');
    }
  }
}
