import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Écran temporaire, remplacé au fil des PR par les vrais écrans.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🧊', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 16),
            Text(
              'Frigo Zéro',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2),
      ),
    );
  }
}