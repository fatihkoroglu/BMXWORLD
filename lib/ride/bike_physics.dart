import 'dart:math' as math;

import 'package:vector_math/vector_math.dart';

import 'bike_spec.dart';
import 'track.dart';

/// Bir tekerlek: Verlet entegrasyonlu nokta kütle.
class Wheel {
  Wheel(Vector2 p) : pos = p.clone(), prev = p.clone();

  Vector2 pos;
  Vector2 prev;
  bool grounded = false;
  Vector2 normal = Vector2(0, -1);

  /// Görsel jant dönüşü (radyan).
  double spin = 0;
}

/// Sürücü girdileri.
class RideInput {
  /// 1 pedal, -1 fren/geri, 0 boş.
  double throttle = 0;

  /// 1 arkaya yat (burun yukarı), -1 öne yat, 0 boş.
  double lean = 0;

  bool jumpRequested = false;
  bool turnRequested = false;
}

/// Basit, arcade tarzı bisiklet fiziği.
///
/// İki tekerlek, aralarında sabit uzunlukta bir bağ ve parkur çizgisiyle
/// çarpışma. Gövde ve sürücü bu iki noktadan türetilir. Saf Dart'tır;
/// Flame'e bağlı değildir ve test edilebilir.
class BikePhysics {
  BikePhysics({required this.spec, required this.track, Vector2? start}) {
    reset(start ?? Vector2(8, -radius - 0.05));
  }

  static const radius = 0.33;
  static const wheelBase = 1.05;
  static const gravity = 12.0;
  static const subStep = 1 / 240;
  static const contactSlop = 0.03;

  /// Kask merkezinin ve kalçanın bisiklet yerel koordinatları
  /// (x ileri, y aşağı, orijin iki göbeğin ortası).
  static final headLocal = Vector2(0.2, -1.45);
  static final hipLocal = Vector2(-0.18, -0.75);

  final BikeSpec spec;
  final Track track;
  final input = RideInput();

  /// a = arka tekerlek, b = ön tekerlek.
  late Wheel rear;
  late Wheel front;

  /// Sürücünün "yukarı" tarafı; 180 dönüşte bisiklet aynalanır.
  bool facingRight = true;
  bool crashed = false;
  double _jumpCooldown = 0;

  void reset(Vector2 mid, {bool faceRight = true}) {
    facingRight = faceRight;
    final half = Vector2(wheelBase / 2, 0);
    rear = faceRight ? Wheel(mid - half) : Wheel(mid + half);
    front = faceRight ? Wheel(mid + half) : Wheel(mid - half);
    crashed = false;
    input
      ..jumpRequested = false
      ..turnRequested = false;
  }

  Vector2 get mid => (rear.pos + front.pos) * 0.5;

  /// Arkadan öne birim vektör.
  Vector2 get axis => (front.pos - rear.pos)..normalize();

  /// Sürücünün kafasının olduğu taraf.
  Vector2 get up {
    final d = axis;
    return facingRight ? Vector2(d.y, -d.x) : Vector2(-d.y, d.x);
  }

  /// Gövde açısı (ekran koordinatında saat yönü pozitif).
  double get angle {
    final d = front.pos - rear.pos;
    return math.atan2(d.y, d.x);
  }

  bool get grounded => rear.grounded || front.grounded;

  Vector2 get velocity =>
      ((rear.pos - rear.prev) + (front.pos - front.prev)) * (0.5 / subStep);

  /// Açısal hız (rad/s, saat yönü pozitif).
  double get angularVelocity {
    final rel = front.pos - rear.pos;
    final relVel = (front.pos - front.prev) - (rear.pos - rear.prev);
    return rel.cross(relVel) / rel.length2 / subStep;
  }

  /// Yerel noktayı (x ileri, y aşağı) dünya koordinatına çevirir.
  Vector2 toWorld(Vector2 local) {
    final x = axis;
    final y = -up;
    return mid + x * local.x + y * local.y;
  }

  /// Bir kare kadar ilerletir; [dt] saniye.
  void update(double dt) {
    final steps = math.max(1, (math.min(dt, 1 / 20) / subStep).ceil());
    for (var i = 0; i < steps; i++) {
      _step(subStep);
    }
    if (!crashed) _checkCrash();
  }

  void _step(double h) {
    _jumpCooldown = math.max(0, _jumpCooldown - h);
    for (final w in [rear, front]) {
      final v = (w.pos - w.prev) * 0.9995;
      w.prev = w.pos.clone();
      w.pos += v + Vector2(0, gravity * h * h);
    }
    if (!crashed) _applyInput(h);
    var rg = false;
    var fg = false;
    for (var k = 0; k < 2; k++) {
      _constrain();
      rg = _collide(rear, h) || rg;
      fg = _collide(front, h) || fg;
    }
    rear.grounded = rg;
    front.grounded = fg;
    _constrain();
    for (final w in [rear, front]) {
      final along = (w.pos - w.prev).dot(axis);
      w.spin += along / radius * (facingRight ? 1 : -1);
    }
  }

  void _applyInput(double h) {
    final hv = 1 / h;
    // Pedal: arka tekerlek yerdeyse zemin boyunca it.
    if (input.throttle != 0 && rear.grounded) {
      final n = rear.normal;
      var t = Vector2(-n.y, n.x);
      if (t.dot(axis) < 0) t = -t;
      final v = (rear.pos - rear.prev).dot(t) * hv;
      double accel = 0;
      if (input.throttle > 0 && v < spec.maxSpeed) {
        accel = spec.acceleration;
      } else if (input.throttle < 0) {
        accel = v > 0.5 ? -spec.acceleration * 1.4 : (v > -3 ? -3 : 0);
      }
      final dv = t * (accel * h * h);
      rear.pos += dv;
      front.pos += dv;
    }
    // Zıpla (bunny hop).
    if (input.jumpRequested) {
      input.jumpRequested = false;
      if (grounded && _jumpCooldown == 0) {
        final n =
            (rear.grounded ? rear.normal : Vector2.zero()) +
            (front.grounded ? front.normal : Vector2.zero());
        n.normalize();
        final dv = n * (spec.jumpSpeed * h);
        rear.prev -= dv;
        front.prev -= dv;
        _jumpCooldown = 0.35;
      }
    }
    // 180 dönüş: bisikleti aynala (yönü ters çevir).
    if (input.turnRequested) {
      input.turnRequested = false;
      final r = rear;
      rear = front;
      front = r;
      facingRight = !facingRight;
    }
    // Öne/arkaya yat: orta nokta etrafında döndür.
    if (input.lean != 0) {
      final noseUp = facingRight ? -1.0 : 1.0;
      final dir = input.lean * noseUp;
      final w = angularVelocity;
      if (w * dir < spec.maxSpin) {
        final alpha = spec.spinAcceleration * (grounded ? 0.55 : 1.0);
        _rotate(dir * alpha * h * h);
      }
    }
  }

  void _rotate(double delta) {
    final c = mid;
    final cs = math.cos(delta);
    final sn = math.sin(delta);
    for (final w in [rear, front]) {
      final r = w.pos - c;
      w.pos = c + Vector2(r.x * cs - r.y * sn, r.x * sn + r.y * cs);
    }
  }

  void _constrain() {
    final delta = front.pos - rear.pos;
    final len = delta.length;
    if (len < 1e-9) return;
    final diff = (len - wheelBase) / len * 0.5;
    rear.pos += delta * diff;
    front.pos -= delta * diff;
  }

  bool _collide(Wheel w, double h) {
    var hit = false;
    for (final s in track.segments) {
      final t = s.param(w.pos);
      final q = s.a + (s.b - s.a) * t;
      final interior = t > 0 && t < 1;
      final d = w.pos - q;
      final dist = d.length;
      if (dist >= radius + contactSlop) continue;
      if (dist >= radius && (!interior || d.dot(s.normal) >= 0)) {
        // Yüzeye değiyor ama gömülmemiş: yerde say, itme.
        w.normal = d / dist;
        hit = true;
        continue;
      }
      Vector2 n;
      double push;
      if (dist < 1e-6 || (interior && d.dot(s.normal) < 0)) {
        // İçeri gömülmüş: yüzey normaline göre dışarı it.
        n = s.normal.clone();
        push = radius + (dist < 1e-6 ? 0 : dist);
      } else {
        n = d / dist;
        push = radius - dist;
      }
      w.pos += n * push;
      // Hızı normal ve teğet bileşenlerine ayır.
      final v = w.pos - w.prev;
      final vn = v.dot(n);
      final vt = v - n * vn;
      final newV =
          vt * (crashed ? 0.97 : 0.9995) + (vn < 0 ? n * (-vn * 0.05) : n * vn);
      w.prev = w.pos - newV;
      w.normal = n;
      hit = true;
    }
    return hit;
  }

  void _checkCrash() {
    final head = toWorld(headLocal);
    final hip = toWorld(hipLocal);
    if (track.distanceTo(head) < 0.2 || track.distanceTo(hip) < 0.16) {
      crashed = true;
    }
  }
}
