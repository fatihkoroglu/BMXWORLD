import 'dart:math' as math;

/// Yere inişte kazanılan tek bir hareket.
class Trick {
  const Trick(this.name, this.points);
  final String name;
  final int points;
}

/// Havada yapılan hareketleri takip eder ve puanlar.
///
/// Saf Dart; her kare [update] ile beslenir.
class TrickScorer {
  int score = 0;
  int combo = 0;

  /// İnişte henüz bankaya geçmemiş puan (temiz iniş beklenir).
  int pending = 0;

  /// Son iniş için hareket listesi (arayüzde gösterilir).
  List<Trick> lastTricks = const [];

  /// Son yapılan hareketlerin metni değiştiğinde artar.
  int trickSerial = 0;

  bool _inAir = false;
  double _offGround = 0;
  double _rotation = 0;
  double _airTime = 0;
  double _takeoffY = 0;
  double _minY = 0;
  int _halfTurns = 0;
  double _groundTime = 0;
  double _landedFor = -1;

  /// [rotationDelta]: bu karede gövdenin dönüşü (saat yönü pozitif).
  /// [noseUpSign]: burun yukarı dönüşün işareti (sağa bakarken -1).
  void update({
    required double dt,
    required bool grounded,
    required double rotationDelta,
    required double y,
    required int noseUpSign,
    bool turned = false,
  }) {
    if (!grounded) {
      final justLeft = _offGround == 0;
      _offGround += dt;
      if (justLeft) {
        // Yerden yeni ayrıldı.
        _rotation = 0;
        _halfTurns = 0;
        _takeoffY = y;
        _minY = y;
      }
      _rotation += rotationDelta;
      if (turned) _halfTurns++;
      _minY = math.min(_minY, y);
      if (_offGround > 0.15) {
        _inAir = true;
        _airTime = _offGround;
      }
      return;
    }

    // Yerde.
    if (_inAir) {
      _land(noseUpSign);
      _inAir = false;
    }
    _offGround = 0;
    _groundTime += dt;
    if (_landedFor >= 0) {
      _landedFor += dt;
      if (_landedFor > 0.4) {
        score += pending;
        pending = 0;
        _landedFor = -1;
      }
    }
    if (_groundTime > 3 && pending == 0) combo = 0;
  }

  void _land(int noseUpSign) {
    final tricks = <Trick>[];
    final turns = (_rotation.abs() + 0.6) ~/ (2 * math.pi);
    if (turns > 0) {
      final back = _rotation * noseUpSign > 0;
      final base = back ? 'Backflip' : 'Frontflip';
      final prefix = switch (turns) {
        1 => '',
        2 => 'Double ',
        3 => 'Triple ',
        _ => '${turns}x ',
      };
      tricks.add(Trick('$prefix$base', 1000 * turns * turns));
    }
    if (_halfTurns > 0) {
      final deg = _halfTurns * 180;
      tricks.add(Trick('$deg', 300 * _halfTurns * _halfTurns));
    }
    final height = _takeoffY - _minY;
    if (height > 3) tricks.add(const Trick('Büyük Uçuş', 300));
    if (_airTime > 0.6) {
      tricks.add(
        Trick(
          'Havada ${_airTime.toStringAsFixed(1)} sn',
          (_airTime * 150).round(),
        ),
      );
    }
    if (tricks.isEmpty) return;
    final real = tricks.where((t) => !t.name.startsWith('Havada')).length;
    combo += real;
    final mult = math.max(1, combo);
    final sum = tricks.fold<int>(0, (s, t) => s + t.points);
    pending += sum * mult;
    lastTricks = tricks;
    trickSerial++;
    _groundTime = 0;
    _landedFor = 0;
  }

  /// Düşüş: bekleyen puan ve kombo kaybolur.
  void crash() {
    pending = 0;
    combo = 0;
    _inAir = false;
    _offGround = 0;
    _landedFor = -1;
  }
}
