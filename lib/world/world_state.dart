import 'package:flutter/foundation.dart';

import 'building_type.dart';

/// Haritaya yerleştirilmiş tek bir yapı.
@immutable
class PlacedBuilding {
  const PlacedBuilding({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
  });

  final int id;
  final BuildingType type;

  /// Sol-üst köşenin kare koordinatı.
  final int x;
  final int y;

  bool occupies(int tx, int ty) =>
      tx >= x && tx < x + type.width && ty >= y && ty < y + type.depth;

  PlacedBuilding moveTo(int nx, int ny) =>
      PlacedBuilding(id: id, type: type, x: nx, y: ny);

  Map<String, Object> toJson() => {'id': id, 'type': type.id, 'x': x, 'y': y};

  factory PlacedBuilding.fromJson(Map<String, dynamic> json) => PlacedBuilding(
    id: json['id'] as int,
    type: BuildingType.fromId(json['type'] as String),
    x: json['x'] as int,
    y: json['y'] as int,
  );
}

/// Bir yerleştirme denemesinin sonucu.
enum PlaceResult { ok, outOfBounds, occupied, notEnoughPoints }

/// Oyuncunun kendi dünyası: boş arazi, üzerindeki yapılar ve puanı.
///
/// Motordan bağımsızdır; Flame sahnesi ve Flutter arayüzü bu sınıfı dinler.
class WorldState extends ChangeNotifier {
  WorldState({
    this.columns = 20,
    this.rows = 20,
    this.points = startingPoints,
    List<PlacedBuilding>? buildings,
  }) : _buildings = [...?buildings] {
    _nextId = _buildings.fold(0, (m, b) => b.id > m ? b.id : m) + 1;
  }

  static const startingPoints = 1200;

  final int columns;
  final int rows;
  int points;
  final List<PlacedBuilding> _buildings;
  late int _nextId;

  List<PlacedBuilding> get buildings => List.unmodifiable(_buildings);

  bool inBounds(int x, int y, BuildingType type) =>
      x >= 0 && y >= 0 && x + type.width <= columns && y + type.depth <= rows;

  PlacedBuilding? buildingAt(int tx, int ty) {
    for (final b in _buildings) {
      if (b.occupies(tx, ty)) return b;
    }
    return null;
  }

  /// [type] yapısı (x, y) konumuna sığar mı? [ignoreId] taşıma sırasında
  /// yapının kendi eski yerini yok saymak için kullanılır.
  PlaceResult check(BuildingType type, int x, int y, {int? ignoreId}) {
    if (!inBounds(x, y, type)) return PlaceResult.outOfBounds;
    for (final b in _buildings) {
      if (b.id == ignoreId) continue;
      final overlap =
          x < b.x + b.type.width &&
          x + type.width > b.x &&
          y < b.y + b.type.depth &&
          y + type.depth > b.y;
      if (overlap) return PlaceResult.occupied;
    }
    return PlaceResult.ok;
  }

  PlaceResult place(BuildingType type, int x, int y) {
    if (points < type.cost) return PlaceResult.notEnoughPoints;
    final result = check(type, x, y);
    if (result != PlaceResult.ok) return result;
    _buildings.add(PlacedBuilding(id: _nextId++, type: type, x: x, y: y));
    points -= type.cost;
    notifyListeners();
    return PlaceResult.ok;
  }

  PlaceResult move(int id, int x, int y) {
    final i = _buildings.indexWhere((b) => b.id == id);
    if (i < 0) return PlaceResult.occupied;
    final b = _buildings[i];
    final result = check(b.type, x, y, ignoreId: id);
    if (result != PlaceResult.ok) return result;
    _buildings[i] = b.moveTo(x, y);
    notifyListeners();
    return PlaceResult.ok;
  }

  /// Yapıyı kaldırır ve fiyatının tamamını iade eder.
  bool remove(int id) {
    final i = _buildings.indexWhere((b) => b.id == id);
    if (i < 0) return false;
    points += _buildings.removeAt(i).type.cost;
    notifyListeners();
    return true;
  }

  /// Dört temel yapının (BMX, kaykay, atölye, kafeterya) kurulup kurulmadığı.
  bool get startersBuilt =>
      BuildingType.starters.every((t) => _buildings.any((b) => b.type == t));

  Map<String, Object> toJson() => {
    'version': 1,
    'columns': columns,
    'rows': rows,
    'points': points,
    'buildings': [for (final b in _buildings) b.toJson()],
  };

  factory WorldState.fromJson(Map<String, dynamic> json) => WorldState(
    columns: json['columns'] as int,
    rows: json['rows'] as int,
    points: json['points'] as int,
    buildings: [
      for (final b in json['buildings'] as List)
        PlacedBuilding.fromJson(b as Map<String, dynamic>),
    ],
  );
}
