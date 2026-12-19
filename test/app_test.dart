import 'package:bmx_world/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('ana menüden kurma ekranına geçilir', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const BmxWorldApp());
    expect(find.text('BMX WORLD'), findsOneWidget);

    await tester.tap(find.text('Dünyanı Kur'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('points')), findsOneWidget);
    expect(find.textContaining('1200'), findsOneWidget);
    expect(find.byKey(const Key('chip_bmx_park')), findsOneWidget);
  });
}
