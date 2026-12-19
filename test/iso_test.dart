import 'package:bmx_world/game/iso.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('kare <-> dünya dönüşümü tutarlı', () {
    const iso = Iso();
    for (var x = 0; x < 6; x++) {
      for (var y = 0; y < 6; y++) {
        // Karenin merkezi o kareye geri dönmeli.
        final center = iso.toWorld(x + 0.5, y + 0.5);
        expect(iso.tileAt(center), (x, y));
      }
    }
  });
}
