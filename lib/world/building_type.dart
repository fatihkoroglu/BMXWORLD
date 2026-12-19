import 'dart:ui';

/// Dünyaya yerleştirilebilen yapı türleri.
///
/// Bu dosya motordan bağımsızdır: Flame'e ya da Flutter widget'larına
/// dayanmaz, böylece ileride 3D bir motora geçilse bile aynı kalabilir.
enum BuildingType {
  bmxPark(
    id: 'bmx_park',
    name: 'BMX Parkı',
    emoji: '🚲',
    width: 4,
    depth: 3,
    height: 18,
    cost: 300,
    color: Color(0xFFFF6B35),
  ),
  skatePark(
    id: 'skate_park',
    name: 'Kaykay Parkı',
    emoji: '🛹',
    width: 3,
    depth: 3,
    height: 14,
    cost: 250,
    color: Color(0xFF00B4D8),
  ),
  artStudio(
    id: 'art_studio',
    name: 'Sanat Atölyesi',
    emoji: '🎨',
    width: 2,
    depth: 2,
    height: 46,
    cost: 200,
    color: Color(0xFFB5179E),
  ),
  cafe(
    id: 'cafe',
    name: 'Kafeterya',
    emoji: '🍔',
    width: 2,
    depth: 2,
    height: 38,
    cost: 150,
    color: Color(0xFFFFB703),
  ),
  ramp(
    id: 'ramp',
    name: 'Rampa',
    emoji: '⛰️',
    width: 1,
    depth: 2,
    height: 22,
    cost: 50,
    color: Color(0xFF8D99AE),
  ),
  tree(
    id: 'tree',
    name: 'Ağaç',
    emoji: '🌳',
    width: 1,
    depth: 1,
    height: 30,
    cost: 10,
    color: Color(0xFF2D6A4F),
  );

  const BuildingType({
    required this.id,
    required this.name,
    required this.emoji,
    required this.width,
    required this.depth,
    required this.height,
    required this.cost,
    required this.color,
  });

  /// Kayıt dosyasında kullanılan sabit kimlik.
  final String id;
  final String name;
  final String emoji;

  /// Kare (tile) cinsinden taban boyutu.
  final int width;
  final int depth;

  /// Ekranda çizilen yükseklik (piksel, zoom öncesi).
  final double height;

  /// Puan cinsinden fiyat.
  final int cost;
  final Color color;

  /// Oyunun başında kurulması gereken temel yapılar.
  static const starters = [bmxPark, skatePark, artStudio, cafe];

  static BuildingType fromId(String id) => values.firstWhere((t) => t.id == id);
}
