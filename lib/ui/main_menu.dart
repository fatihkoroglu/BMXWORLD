import 'package:material_ui/material_ui.dart';

import 'bike_select_screen.dart';
import 'build_screen.dart';

/// Ana menü. Henüz yapılmamış bölümler "Yakında" olarak görünür.
class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3A0CA3), Color(0xFFF72585), Color(0xFFFF9E00)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🚲 🛹', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 8),
                  Text(
                    'BMX WORLD',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 4,
                    ),
                  ),
                  const Text(
                    'Kendi dünyanı kur, sür, keşfet',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 32),
                  _MenuButton(
                    key: const Key('play'),
                    icon: Icons.directions_bike,
                    label: 'OYNA',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const BikeSelectScreen(),
                      ),
                    ),
                  ),
                  _MenuButton(
                    icon: Icons.construction,
                    label: 'Parkını Kur',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const BuildScreen(),
                      ),
                    ),
                  ),
                  const _MenuButton(icon: Icons.person, label: 'Karakter'),
                  const _MenuButton(
                    icon: Icons.location_city,
                    label: 'Şehri Keşfet',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final soon = onPressed == null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SizedBox(
        width: 280,
        height: 56,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(soon ? '$label  (Yakında)' : label),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF3A0CA3),
            disabledBackgroundColor: Colors.white24,
            disabledForegroundColor: Colors.white70,
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
