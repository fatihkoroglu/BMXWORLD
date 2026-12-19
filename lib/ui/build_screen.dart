import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game/park_builder_game.dart';
import '../world/building_type.dart';
import '../world/world_repository.dart';
import '../world/world_state.dart';

/// "Dünyanı Kur" ekranı: Flame sahnesi + Flutter araç çubuğu.
class BuildScreen extends StatefulWidget {
  const BuildScreen({super.key, this.repository});

  final WorldRepository? repository;

  @override
  State<BuildScreen> createState() => _BuildScreenState();
}

class _BuildScreenState extends State<BuildScreen> {
  late final WorldRepository _repo = widget.repository ?? WorldRepository();
  WorldState? _state;
  ParkBuilderGame? _game;

  @override
  void initState() {
    super.initState();
    _repo.load().then((state) {
      if (!mounted) return;
      state.addListener(_onWorldChanged);
      setState(() {
        _state = state;
        _game = ParkBuilderGame(state: state, onMessage: _toast);
      });
    });
  }

  @override
  void dispose() {
    _state?.removeListener(_onWorldChanged);
    super.dispose();
  }

  void _onWorldChanged() {
    _repo.save(_state!);
    setState(() {});
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  Future<void> _confirmReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Araziyi sıfırla?'),
        content: const Text('Tüm yapılar silinir ve puanın başa döner.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    for (final b in _state!.buildings) {
      _state!.remove(b.id);
    }
    _state!.points = WorldState.startingPoints;
    _onWorldChanged();
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    final game = _game;
    if (state == null || game == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dünyanı Kur'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '⭐ ${state.points} puan',
                key: const Key('points'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Araziyi sıfırla',
            icon: const Icon(Icons.restart_alt),
            onPressed: _confirmReset,
          ),
        ],
      ),
      body: Stack(
        children: [
          GameWidget(game: game),
          if (!state.startersBuilt)
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: _StarterGoals(state: state),
            ),
          Positioned(
            right: 8,
            bottom: 140,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoomIn',
                  onPressed: () => game.zoomBy(1.2),
                  child: const Icon(Icons.zoom_in),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'zoomOut',
                  onPressed: () => game.zoomBy(1 / 1.2),
                  child: const Icon(Icons.zoom_out),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _Toolbar(game: game, onChanged: () => setState(() {})),
          ),
        ],
      ),
    );
  }
}

/// Başlangıç hedefleri: dört temel yapıyı kur.
class _StarterGoals extends StatelessWidget {
  const _StarterGoals({required this.state});

  final WorldState state;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black54,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              '🎯 İlk görev:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            for (final t in BuildingType.starters)
              Text(
                '${state.buildings.any((b) => b.type == t) ? '✅' : '⬜'} '
                '${t.name}',
              ),
          ],
        ),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.game, required this.onChanged});

  final ParkBuilderGame game;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final points = game.state.points;
    return Material(
      color: Colors.black87,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<BuildTool>(
                segments: const [
                  ButtonSegment(
                    value: BuildTool.place,
                    icon: Icon(Icons.add_business),
                    label: Text('Yerleştir'),
                  ),
                  ButtonSegment(
                    value: BuildTool.move,
                    icon: Icon(Icons.open_with),
                    label: Text('Taşı'),
                  ),
                  ButtonSegment(
                    value: BuildTool.remove,
                    icon: Icon(Icons.delete_outline),
                    label: Text('Kaldır'),
                  ),
                ],
                selected: {game.tool},
                onSelectionChanged: (s) {
                  game.setTool(s.first);
                  onChanged();
                },
              ),
            ),
            SizedBox(
              height: 84,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(8),
                children: [
                  for (final t in BuildingType.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        key: Key('chip_${t.id}'),
                        avatar: Text(t.emoji),
                        label: Text('${t.name} · ${t.cost}⭐'),
                        selected:
                            game.tool == BuildTool.place &&
                            game.selectedType == t,
                        onSelected: points >= t.cost
                            ? (_) {
                                game.selectedType = t;
                                game.setTool(BuildTool.place);
                                onChanged();
                              }
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
