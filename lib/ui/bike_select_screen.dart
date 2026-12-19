import 'package:material_ui/material_ui.dart';

import '../ride/bike_painter.dart';
import '../ride/bike_spec.dart';
import 'ride_screen.dart';

/// Oyunun başında bisiklet seçimi.
class BikeSelectScreen extends StatefulWidget {
  const BikeSelectScreen({super.key});

  @override
  State<BikeSelectScreen> createState() => _BikeSelectScreenState();
}

class _BikeSelectScreenState extends State<BikeSelectScreen> {
  BikeSpec _selected = BikeSpec.classic;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B1F3B),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Bisikletini Seç'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth > 700;
            final cards = [
              for (final b in BikeSpec.all)
                _BikeCard(
                  spec: b,
                  selected: b == _selected,
                  onTap: () => setState(() => _selected = b),
                ),
              const _SkateCard(),
            ];
            return Column(
              children: [
                Expanded(
                  child: wide
                      ? Row(
                          children: [
                            for (final card in cards) Expanded(child: card),
                          ],
                        )
                      : ListView(children: cards),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: 320,
                    height: 56,
                    child: FilledButton.icon(
                      key: const Key('ride'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFF5A1F),
                        foregroundColor: Colors.white,
                        textStyle: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow),
                      label: Text('${_selected.name} ile Sür!'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RideScreen(spec: _selected),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BikeCard extends StatelessWidget {
  const _BikeCard({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  final BikeSpec spec;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: selected ? const Color(0xFF2D3561) : const Color(0xFF252A4A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected ? spec.frameColor : Colors.transparent,
            width: 3,
          ),
        ),
        child: InkWell(
          key: Key('bike_${spec.id}'),
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 110,
                  width: double.infinity,
                  child: CustomPaint(painter: _BikePreview(spec)),
                ),
                Text(
                  spec.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  spec.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 8),
                _Stat('Hız', spec.maxSpeed / 15),
                _Stat('Zıplama', spec.jumpSpeed / 7.5),
                _Stat('Takla', spec.spinAcceleration / 26),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkateCard extends StatelessWidget {
  const _SkateCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2340),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 30),
            Icon(Icons.lock, color: Colors.white38, size: 40),
            SizedBox(height: 30),
            Text(
              'Kaykay',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text('Yakında', style: TextStyle(color: Colors.white38)),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value.clamp(0, 1),
                minHeight: 8,
                backgroundColor: Colors.white12,
                color: const Color(0xFFFFD23F),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BikePreview extends CustomPainter {
  _BikePreview(this.spec) : painter = BikePainter(spec);

  final BikeSpec spec;
  final BikePainter painter;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height / 2.0;
    canvas
      ..save()
      ..translate(size.width / 2, size.height * 0.8)
      ..scale(scale);
    painter.paint(canvas, crank: 0.6);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BikePreview old) => old.spec != spec;
}
