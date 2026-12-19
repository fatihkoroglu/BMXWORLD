import 'dart:math' as math;

import 'package:bmx_world/ride/bike_physics.dart';
import 'package:bmx_world/ride/bike_spec.dart';
import 'package:bmx_world/ride/track.dart';
import 'package:bmx_world/ride/trick_scorer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math.dart';

void main() {
  const dt = 1 / 60;

  test('bisiklet düzlükte durur, zeminden geçmez', () {
    final bike = BikePhysics(spec: BikeSpec.classic, track: Track.skatepark());
    for (var i = 0; i < 120; i++) {
      bike.update(dt);
    }
    expect(bike.grounded, isTrue);
    expect(bike.crashed, isFalse);
    expect(bike.mid.y, closeTo(-BikePhysics.radius, 0.05));
    expect(bike.velocity.length, lessThan(0.2));
  });

  test('pedal ileri götürür, hız sınırı aşılmaz', () {
    final bike = BikePhysics(spec: BikeSpec.classic, track: Track.skatepark());
    bike.input.throttle = 1;
    for (var i = 0; i < 60; i++) {
      bike.update(dt);
    }
    expect(bike.mid.x, greaterThan(10));
    expect(bike.velocity.x, lessThanOrEqualTo(BikeSpec.classic.maxSpeed + 1));
  });

  test('zıplama havaya kaldırır', () {
    final bike = BikePhysics(spec: BikeSpec.classic, track: Track.skatepark());
    for (var i = 0; i < 30; i++) {
      bike.update(dt);
    }
    bike.input.jumpRequested = true;
    var minY = 0.0;
    for (var i = 0; i < 60; i++) {
      bike.update(dt);
      minY = math.min(minY, bike.mid.y);
    }
    expect(minY, lessThan(-1.2));
    expect(bike.crashed, isFalse);
  });

  test('kafa üstü düşünce kaza algılanır', () {
    final bike = BikePhysics(spec: BikeSpec.classic, track: Track.skatepark());
    bike.reset(Vector2(8, -2.2));
    bike.input.lean = 1;
    var crashed = false;
    for (var i = 0; i < 240 && !crashed; i++) {
      bike.update(dt);
      crashed = bike.crashed;
    }
    expect(crashed, isTrue);
  });

  test('kicker\'dan arkaya takla atılınca Backflip puanlanır', () {
    final track = Track.skatepark();
    // En iyi takla zamanlamasını ara: farklı yatma süreleri dene.
    String? found;
    for (final spec in BikeSpec.all) {
      for (var hold = 0.3; hold < 1.2 && found == null; hold += 0.05) {
        final bike = BikePhysics(spec: spec, track: track)
          ..reset(Vector2(45, -0.38));
        final scorer = TrickScorer();
        var prev = bike.angle;
        var airT = 0.0;
        for (var i = 0; i < 60 * 6; i++) {
          final x = bike.mid.x;
          bike.input.throttle = x < 55 ? 1 : 0;
          if (!bike.grounded && x > 55) {
            airT += dt;
            bike.input.lean = airT < hold ? 1 : 0;
          } else {
            bike.input.lean = 0;
          }
          bike.update(dt);
          if (bike.crashed) break;
          var d = bike.angle - prev;
          d = math.atan2(math.sin(d), math.cos(d));
          prev = bike.angle;
          scorer.update(
            dt: dt,
            grounded: bike.grounded,
            rotationDelta: d,
            y: bike.mid.y,
            noseUpSign: -1,
          );
        }
        if (!bike.crashed &&
            scorer.lastTricks.any((t) => t.name == 'Backflip')) {
          found = '${spec.id} hold=$hold score=${scorer.score}';
        }
      }
    }
    // ignore: avoid_print
    print('Backflip: $found');
    expect(found, isNotNull);
  });
}
