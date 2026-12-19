import 'package:bmx_world/world/building_type.dart';
import 'package:bmx_world/world/world_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('yerleştirme puan düşer, çakışma ve sınır kontrol edilir', () {
    final w = WorldState(columns: 10, rows: 10, points: 1000);
    expect(w.place(BuildingType.bmxPark, 0, 0), PlaceResult.ok);
    expect(w.points, 1000 - BuildingType.bmxPark.cost);
    expect(w.place(BuildingType.cafe, 2, 1), PlaceResult.occupied);
    expect(w.place(BuildingType.cafe, 9, 9), PlaceResult.outOfBounds);
    expect(w.place(BuildingType.cafe, 4, 0), PlaceResult.ok);
  });

  test('puan yetmezse yerleştirilmez', () {
    final w = WorldState(points: 100);
    expect(w.place(BuildingType.bmxPark, 0, 0), PlaceResult.notEnoughPoints);
    expect(w.buildings, isEmpty);
  });

  test('taşıma kendi eski yerini yok sayar, kaldırma iade eder', () {
    final w = WorldState(columns: 10, rows: 10, points: 1000);
    w.place(BuildingType.skatePark, 0, 0);
    final id = w.buildings.single.id;
    expect(w.move(id, 1, 1), PlaceResult.ok);
    expect(w.buildingAt(3, 3)?.id, id);
    expect(w.remove(id), isTrue);
    expect(w.points, 1000);
  });

  test('başlangıç yapıları ve JSON kaydı', () {
    final w = WorldState(columns: 20, rows: 20, points: 2000);
    w
      ..place(BuildingType.bmxPark, 0, 0)
      ..place(BuildingType.skatePark, 5, 0)
      ..place(BuildingType.artStudio, 0, 5)
      ..place(BuildingType.cafe, 5, 5);
    expect(w.startersBuilt, isTrue);
    final copy = WorldState.fromJson(w.toJson());
    expect(copy.points, w.points);
    expect(copy.buildings.length, 4);
    expect(copy.startersBuilt, isTrue);
    // Yeni kimlikler eskilerle çakışmamalı.
    copy.place(BuildingType.tree, 10, 10);
    expect(copy.buildings.map((b) => b.id).toSet().length, 5);
  });
}
