import 'dart:ui';

/// Seçilebilir bisikletler ve sürüş özellikleri.
///
/// Değerler metre/saniye cinsindendir ve doğrudan fiziğe beslenir.
class BikeSpec {
  const BikeSpec({
    required this.id,
    required this.name,
    required this.description,
    required this.frameColor,
    required this.rimColor,
    required this.helmetColor,
    required this.shirtColor,
    required this.maxSpeed,
    required this.acceleration,
    required this.jumpSpeed,
    required this.spinAcceleration,
    required this.maxSpin,
  });

  final String id;
  final String name;
  final String description;
  final Color frameColor;
  final Color rimColor;
  final Color helmetColor;
  final Color shirtColor;

  /// Pedalla ulaşılabilen en yüksek hız (m/s).
  final double maxSpeed;

  /// Pedal ivmesi (m/s²).
  final double acceleration;

  /// Zıplama anında eklenen hız (m/s).
  final double jumpSpeed;

  /// Havada öne/arkaya yatarken dönme ivmesi (rad/s²).
  final double spinAcceleration;

  /// Havada ulaşılabilen en yüksek dönüş hızı (rad/s).
  final double maxSpin;

  static const classic = BikeSpec(
    id: 'classic',
    name: 'Klasik BMX',
    description: 'Dengeli, her işe yarar. İlk sürüş için ideal.',
    frameColor: Color(0xFFFF5A1F),
    rimColor: Color(0xFFFFD23F),
    helmetColor: Color(0xFF1B98E0),
    shirtColor: Color(0xFF2EC4B6),
    maxSpeed: 12,
    acceleration: 9,
    jumpSpeed: 6.5,
    spinAcceleration: 20,
    maxSpin: 7.5,
  );

  static const racer = BikeSpec(
    id: 'racer',
    name: 'Yarış Bisikleti',
    description: 'Çok hızlı, uzun atlayışlar. Dönüşleri biraz ağır.',
    frameColor: Color(0xFFE63946),
    rimColor: Color(0xFFF1FAEE),
    helmetColor: Color(0xFF1D3557),
    shirtColor: Color(0xFFE63946),
    maxSpeed: 15,
    acceleration: 12,
    jumpSpeed: 6,
    spinAcceleration: 15,
    maxSpin: 6.5,
  );

  static const neon = BikeSpec(
    id: 'neon',
    name: 'Neon Freestyle',
    description: 'Hafif ve çevik. Takla ve dönüşlerin ustası.',
    frameColor: Color(0xFF39FF14),
    rimColor: Color(0xFFFF2BD6),
    helmetColor: Color(0xFFFF2BD6),
    shirtColor: Color(0xFF7B2CFF),
    maxSpeed: 11,
    acceleration: 8.5,
    jumpSpeed: 7.5,
    spinAcceleration: 26,
    maxSpin: 9,
  );

  static const all = [classic, racer, neon];
}
