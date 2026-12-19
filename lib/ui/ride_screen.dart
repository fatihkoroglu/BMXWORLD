import 'dart:async';

import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/ride_game.dart';
import '../ride/bike_spec.dart';

/// Sürüş ekranı: oyun + skor + dokunmatik kontroller.
class RideScreen extends StatefulWidget {
  const RideScreen({super.key, required this.spec});

  final BikeSpec spec;

  @override
  State<RideScreen> createState() => _RideScreenState();
}

class _RideScreenState extends State<RideScreen> {
  late final RideGame game = RideGame(spec: widget.spec);
  int _best = 0;
  bool _showHelp = true;
  Timer? _helpTimer;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _best = p.getInt('best_score') ?? 0);
    });
    game.hud.score.addListener(_onScore);
    _helpTimer = Timer(const Duration(seconds: 7), () {
      if (mounted) setState(() => _showHelp = false);
    });
  }

  void _onScore() {
    final s = game.hud.score.value;
    if (s > _best) {
      setState(() => _best = s);
      SharedPreferences.getInstance().then((p) => p.setInt('best_score', s));
    }
  }

  @override
  void dispose() {
    _helpTimer?.cancel();
    game.hud.score.removeListener(_onScore);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final input = game.bike.input;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: GameWidget(game: game, autofocus: true)),
          SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 8,
                  left: 8,
                  child: Row(
                    children: [
                      _RoundButton(
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 8),
                      _RoundButton(icon: Icons.replay, onTap: game.restart),
                    ],
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 12,
                  child: _ScoreBoard(hud: game.hud, best: _best),
                ),
                Positioned(
                  top: 70,
                  left: 0,
                  right: 0,
                  child: _TrickPopup(hud: game.hud),
                ),
                if (_showHelp)
                  const Positioned(top: 140, left: 0, right: 0, child: _Help()),
                // Sol: pedal ve fren.
                Positioned(
                  left: 16,
                  bottom: 16,
                  child: Row(
                    children: [
                      _HoldButton(
                        key: const Key('brake'),
                        label: '◀',
                        caption: 'Fren',
                        onChanged: (d) => input.throttle = d ? -1 : 0,
                      ),
                      const SizedBox(width: 12),
                      _HoldButton(
                        key: const Key('pedal'),
                        label: '▶',
                        caption: 'Pedal',
                        big: true,
                        color: const Color(0xFF2EC4B6),
                        onChanged: (d) => input.throttle = d ? 1 : 0,
                      ),
                    ],
                  ),
                ),
                // Sağ: yatma, zıplama, 180.
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _HoldButton(
                        key: const Key('leanBack'),
                        label: '⟲',
                        caption: 'Arkaya',
                        onChanged: (d) => input.lean = d ? 1 : 0,
                      ),
                      const SizedBox(width: 10),
                      _HoldButton(
                        key: const Key('leanFwd'),
                        label: '⟳',
                        caption: 'Öne',
                        onChanged: (d) => input.lean = d ? -1 : 0,
                      ),
                      const SizedBox(width: 10),
                      Column(
                        children: [
                          _HoldButton(
                            key: const Key('turn'),
                            label: '180',
                            caption: 'Dön',
                            small: true,
                            onChanged: (d) {
                              if (d) input.turnRequested = true;
                            },
                          ),
                          const SizedBox(height: 10),
                          _HoldButton(
                            key: const Key('jump'),
                            label: '⤒',
                            caption: 'Zıpla',
                            big: true,
                            color: const Color(0xFFFF5A1F),
                            onChanged: (d) {
                              if (d) input.jumpRequested = true;
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreBoard extends StatelessWidget {
  const _ScoreBoard({required this.hud, required this.best});

  final RideHud hud;
  final int best;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        hud.score,
        hud.combo,
        hud.pending,
        hud.crashed,
      ]),
      builder: (context, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${hud.score.value}',
              key: const Key('score'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (hud.pending.value > 0)
              Text(
                '+${hud.pending.value}',
                style: const TextStyle(color: Color(0xFFFFD23F)),
              ),
            if (hud.combo.value > 1)
              Text(
                'Kombo x${hud.combo.value}',
                style: const TextStyle(
                  color: Color(0xFF39FF14),
                  fontWeight: FontWeight.bold,
                ),
              ),
            Text(
              'En iyi: $best',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrickPopup extends StatelessWidget {
  const _TrickPopup({required this.hud});

  final RideHud hud;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([hud.trick, hud.crashed]),
      builder: (context, _) {
        final text = hud.crashed.value ? 'Düştün! 💥' : hud.trick.value;
        return AnimatedOpacity(
          opacity: text.isEmpty ? 0 : 1,
          duration: const Duration(milliseconds: 150),
          child: Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: hud.crashed.value
                    ? const Color(0xFFFF4D4D)
                    : const Color(0xFFFFD23F),
                shadows: const [Shadow(blurRadius: 6, color: Colors.black)],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Help extends StatelessWidget {
  const _Help();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          '▶ ile pedal çevir, rampalardan uç.\n'
          'Havada ⟲ ⟳ ile takla at, düz in!\n'
          'Klavye: ← → sür, Boşluk zıpla, A/D takla, S 180',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 15),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black45,
      shape: const CircleBorder(),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onTap,
      ),
    );
  }
}

/// Basılı tutulan dokunmatik tuş. Çoklu dokunuşla birlikte çalışır.
class _HoldButton extends StatefulWidget {
  const _HoldButton({
    super.key,
    required this.label,
    required this.caption,
    required this.onChanged,
    this.big = false,
    this.small = false,
    this.color = const Color(0xFF3A3F58),
  });

  final String label;
  final String caption;
  final ValueChanged<bool> onChanged;
  final bool big;
  final bool small;
  final Color color;

  @override
  State<_HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<_HoldButton> {
  int _pointers = 0;

  void _set(int delta) {
    final was = _pointers > 0;
    _pointers = (_pointers + delta).clamp(0, 10);
    final now = _pointers > 0;
    if (was != now) {
      widget.onChanged(now);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.big ? 84.0 : (widget.small ? 52.0 : 68.0);
    final down = _pointers > 0;
    return Listener(
      onPointerDown: (_) => _set(1),
      onPointerUp: (_) => _set(-1),
      onPointerCancel: (_) => _set(-1),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 60),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: down ? 1 : 0.75),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white70, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              widget.label,
              style: TextStyle(
                color: Colors.white,
                fontSize: widget.small ? 18 : 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            widget.caption,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              shadows: [Shadow(blurRadius: 3, color: Colors.black)],
            ),
          ),
        ],
      ),
    );
  }
}
