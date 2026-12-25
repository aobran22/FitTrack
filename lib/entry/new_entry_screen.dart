import 'package:flutter/material.dart';

/// Ekran za unos nove aktivnosti (trening ili trčanje).
///
/// Za sada samo nudi izbor vrste aktivnosti; forme za unos dolaze u epicima
/// Evidencija treninga i Evidencija trčanja.
class NewEntryScreen extends StatelessWidget {
  const NewEntryScreen({super.key});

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
              onPressed: null,
              icon: const Icon(Icons.fitness_center),
              label: const Text('Trening vlastitom težinom'),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: null,
              icon: const Icon(Icons.directions_run),
              label: const Text('Trčanje'),
            ),
          ],
        ),
      ),
    );
  }
}
