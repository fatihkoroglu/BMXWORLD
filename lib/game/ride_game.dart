import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show KeyEventResult;

import '../ride/bike_painter.dart';
import '../ride/bike_physics.dart';
import '../ride/bike_spec.dart';
import '../ride/track.dart';
import '../ride/trick_scorer.dart';

/// Arayüzün dinlediği oyun durumu.
class RideHud {
  final score = ValueNotifier<int>(0);
  final combo = ValueNotifier<int>(0);
  final pending = ValueNotifier<int>(0);
  final speed = ValueNotifier<double>(0);

  /// Son hareket metni (ör. "Backflip +1000"); boşsa gösterilmez.
  final trick = ValueNotifier<String>('');
  final crashed = ValueNotifier<bool>(false);
}

/// Kaykay parkında yandan görünüşlü BMX sürüşü.
class RideGame extends FlameGame with KeyboardEvents {
  RideGame({required this.spec, Track? track})
    : track = track ?? Track.skatepark();

  final BikeSpec spec;
  final Track track;
  final hud = RideHud();
  final scorer = TrickScorer();
  late final BikePhysics bike = BikePhysics(spec: spec, track: track);

  double _prevAngle = 0;
  double _crashTimer = 0;
  int _seenSerial = 0;
  double _trickTimer = 0;

  /// Kamera yüksekliği metre cinsinden (ekrana sığan dikey alan).
  static const viewHeight = 10.0;

  @override
  Color backgroundColor() => const Color(0xFF7EC8F2);

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = const Anchor(0.4, 0.55);
    world
      ..add(_TrackComponent(track))
      ..add(_BikeComponent(this));
    _prevAngle = bike.angle;
    camera.viewfinder.position = bike.mid;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    camera.viewfinder.zoom = size.y / viewHeight;
  }

  void restart() {
    scorer
      ..score = 0
      ..combo = 0
      ..pending = 0;
    _respawn(track.spawnXs.first, faceRight: true);
  }

  void _respawn(double x, {required bool faceRight}) {
    bike.reset(Vector2(x, -BikePhysics.radius - 0.05), faceRight: faceRight);
    _prevAngle = bike.angle;
    _crashTimer = 0;
    hud.crashed.value = false;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final turning = bike.input.turnRequested;
    bike.update(dt);

    var a = bike.angle;
    var delta = a - _prevAngle;
    if (turning) delta -= math.pi;
    delta = math.atan2(math.sin(delta), math.cos(delta));
    _prevAngle = a;

    if (bike.crashed) {
      if (!hud.crashed.value) {
        scorer.crash();
        hud.crashed.value = true;
      }
      _crashTimer += dt;
      if (_crashTimer > 1.6) {
        final x = bike.mid.x;
        final spawn = track.spawnXs.reduce(
          (p, c) => (c - x).abs() < (p - x).abs() ? c : p,
        );
        _respawn(spawn, faceRight: bike.facingRight);
      }
    } else {
      scorer.update(
        dt: dt,
        grounded: bike.grounded,
        rotationDelta: delta,
        y: bike.mid.y,
        noseUpSign: bike.facingRight ? -1 : 1,
        turned: turning,
      );
    }

    if (scorer.trickSerial != _seenSerial) {
      _seenSerial = scorer.trickSerial;
      hud.trick.value = scorer.lastTricks
          .map((t) => '${t.name} +${t.points}')
          .join('\n');
      _trickTimer = 2.2;
    } else if (_trickTimer > 0) {
      _trickTimer -= dt;
      if (_trickTimer <= 0) hud.trick.value = '';
    }

    hud
      ..score.value = scorer.score
      ..combo.value = scorer.combo
      ..pending.value = scorer.pending
      ..speed.value = bike.velocity.length;

    // Kamera bisikleti yumuşakça takip eder, gidiş yönüne biraz önden bakar.
    final v = bike.velocity;
    final target = bike.mid + Vector2(v.x * 0.25, v.y * 0.1 - 1);
    final cam = camera.viewfinder.position;
    camera.viewfinder.position = cam + (target - cam) * math.min(1, dt * 4);
  }

  @override
  void render(Canvas canvas) {
    _Backdrop.paint(canvas, size, camera.viewfinder.position);
    super.render(canvas);
  }

  // Klavye: tarayıcıda denerken.
  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    final i = bike.input;
    i.throttle = keysPressed.contains(LogicalKeyboardKey.arrowRight)
        ? 1
        : keysPressed.contains(LogicalKeyboardKey.arrowLeft)
        ? -1
        : 0;
    i.lean = keysPressed.contains(LogicalKeyboardKey.keyA)
        ? 1
        : keysPressed.contains(LogicalKeyboardKey.keyD)
        ? -1
        : 0;
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.space ||
          event.logicalKey == LogicalKeyboardKey.arrowUp) {
        i.jumpRequested = true;
      }
      if (event.logicalKey == LogicalKeyboardKey.keyS ||
          event.logicalKey == LogicalKeyboardKey.arrowDown) {
        i.turnRequested = true;
      }
    }
    return KeyEventResult.handled;
  }
}

class _BikeComponent extends Component {
  _BikeComponent(this.game) : painter = BikePainter(game.spec);

  final RideGame game;
  final BikePainter painter;
  double _crank = 0;

  @override
  void update(double dt) {
    final b = game.bike;
    if (b.input.throttle > 0 && b.rear.grounded) _crank += dt * 9;
  }

  @override
  void render(Canvas canvas) {
    final b = game.bike;
    final m = b.mid;
    canvas
      ..save()
      ..translate(m.x, m.y)
      ..rotate(b.angle);
    if (!b.facingRight) canvas.scale(1, -1);
    // Yüz aşağı dönmüşse: aynalı çizimde y yönü ters olur.
    painter.paint(
      canvas,
      rearSpin: b.rear.spin,
      frontSpin: b.front.spin,
      lean: b.input.lean,
      crashed: b.crashed,
      crank: _crank,
    );
    canvas.restore();
    if (b.crashed) _paintFallenRider(canvas, b);
  }

  void _paintFallenRider(Canvas canvas, BikePhysics b) {
    // Düşen sürücü: bisikletin yanında yerde yatan basit figür.
    final m = b.mid + Vector2(b.facingRight ? 1.1 : -1.1, 0);
    final paint = Paint()
      ..color = game.spec.shirtColor
      ..strokeWidth = 0.17
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(
        Offset(m.x - 0.5, m.y + 0.15),
        Offset(m.x + 0.4, m.y + 0.2),
        paint,
      )
      ..drawCircle(
        Offset(m.x + 0.6, m.y + 0.12),
        0.16,
        Paint()..color = game.spec.helmetColor,
      );
  }
}

class _TrackComponent extends Component {
  _TrackComponent(this.track) {
    final pts = track.points;
    _fill = Path()..moveTo(pts.first.x, pts.first.y);
    for (final p in pts.skip(1)) {
      _fill.lineTo(p.x, p.y);
    }
    _fill
      ..lineTo(pts.last.x, 30)
      ..lineTo(pts.first.x, 30)
      ..close();
    _edge = Path()..moveTo(pts.first.x, pts.first.y);
    for (final p in pts.skip(1)) {
      _edge.lineTo(p.x, p.y);
    }
  }

  final Track track;
  late final Path _fill;
  late final Path _edge;

  final _concrete = Paint()..color = const Color(0xFFB8C0CC);
  final _shade = Paint()..color = const Color(0xFF8E99A8);
  final _coping = Paint()
    ..color = const Color(0xFF3D4352)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.14
    ..strokeJoin = StrokeJoin.round;
  final _stripe = Paint()
    ..color = const Color(0x55FF2BD6)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.35;
  final _trunk = Paint()..color = const Color(0xFF7B4B2A);
  final _leaf = Paint()..color = const Color(0xFF3BB273);
  final _cone = Paint()..color = const Color(0xFFFF7F11);

  @override
  void render(Canvas canvas) {
    for (final d in track.decorations) {
      switch (d.kind) {
        case 'tree':
          canvas
            ..drawRect(Rect.fromLTWH(d.x - 0.15, d.y - 2.2, 0.3, 2.2), _trunk)
            ..drawCircle(Offset(d.x, d.y - 2.8), 1.1, _leaf)
            ..drawCircle(Offset(d.x - 0.7, d.y - 2.2), 0.7, _leaf)
            ..drawCircle(Offset(d.x + 0.7, d.y - 2.3), 0.75, _leaf);
        case 'cone':
          canvas.drawPath(
            Path()
              ..moveTo(d.x - 0.25, d.y)
              ..lineTo(d.x, d.y - 0.7)
              ..lineTo(d.x + 0.25, d.y)
              ..close(),
            _cone,
          );
      }
    }
    canvas
      ..drawPath(_fill, _concrete)
      ..save()
      ..clipPath(_fill)
      ..drawRect(const Rect.fromLTWH(-10, 1.2, 130, 40), _shade)
      ..drawPath(_edge.shift(const Offset(0, 0.5)), _stripe)
      ..restore()
      ..drawPath(_edge, _coping);
  }
}

/// Gökyüzü ve paralaks şehir silueti (ekran koordinatlarında).
class _Backdrop {
  static final _layers = [
    _Layer(0.15, const Color(0xFFA9D6F5), 140, 260, 3),
    _Layer(0.35, const Color(0xFF8BB8DD), 90, 180, 11),
  ];

  static void paint(Canvas canvas, Vector2 size, Vector2 cam) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = Gradient.linear(Offset.zero, Offset(0, size.y), const [
          Color(0xFF4FA3E0),
          Color(0xFFBFE6FF),
        ]),
    );
    canvas.drawCircle(
      Offset(size.x * 0.8, size.y * 0.18),
      size.y * 0.07,
      Paint()..color = const Color(0xFFFFF1A8),
    );
    for (final l in _layers) {
      l.paint(canvas, size, cam);
    }
  }
}

class _Layer {
  _Layer(this.factor, this.color, double minH, double maxH, int seed) {
    final rnd = math.Random(seed);
    var x = 0.0;
    while (x < period) {
      final w = 50 + rnd.nextDouble() * 90;
      buildings.add(Rect.fromLTWH(x, 0, w, minH + rnd.nextDouble() * maxH));
      x += w + rnd.nextDouble() * 20;
    }
  }

  static const period = 2400.0;
  final double factor;
  final Color color;
  final buildings = <Rect>[];

  void paint(Canvas canvas, Vector2 size, Vector2 cam) {
    final paint = Paint()..color = color;
    final window = Paint()..color = const Color(0x33FFFFFF);
    final scale = size.y / 700;
    final offset = (cam.x * 40 * factor) % period;
    final baseY = size.y * 0.72 - cam.y * 6 * factor;
    for (var rep = -1; rep <= (size.x / (period * scale)).ceil() + 1; rep++) {
      for (final b in buildings) {
        final left = (b.left - offset + rep * period) * scale;
        if (left > size.x || left + b.width * scale < 0) continue;
        final r = Rect.fromLTWH(
          left,
          baseY - b.height * scale,
          b.width * scale,
          b.height * scale + size.y,
        );
        canvas.drawRect(r, paint);
        for (var wy = r.top + 12 * scale; wy < baseY - 10; wy += 26 * scale) {
          canvas.drawRect(
            Rect.fromLTWH(
              r.left + 8 * scale,
              wy,
              r.width - 16 * scale,
              8 * scale,
            ),
            window,
          );
        }
      }
    }
  }
}
