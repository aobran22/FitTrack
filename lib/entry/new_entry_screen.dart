import 'package:flutter/material.dart';

import '../exercises/exercise_catalog_screen.dart';
import 'run_entry_screen.dart';
import 'workout_entry_screen.dart';

/// Početni ekran za unos: odabir vrste aktivnosti i pristup katalogu vježbi.
class NewEntryScreen extends StatelessWidget {
  const NewEntryScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova aktivnost')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: () => _open(context, const WorkoutEntryScreen()),
              icon: const Icon(Icons.fitness_center),
              label: const Text('Trening vlastitom težinom'),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: () => _open(context, const RunEntryScreen()),
              icon: const Icon(Icons.directions_run),
              label: const Text('Trčanje'),
            ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: () => _open(context, const ExerciseCatalogScreen()),
              icon: const Icon(Icons.list_alt),
              label: const Text('Katalog vježbi'),
            ),
          ],
        ),
      ),
    );
  }
}
