import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'add_exercise_screen.dart';
import 'exercise_providers.dart';

/// Pregled kataloga vježbi, grupiranih po kategoriji.
class ExerciseCatalogScreen extends ConsumerWidget {
  const ExerciseCatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercises = ref.watch(exercisesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Katalog vježbi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const AddExerciseScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Nova vježba'),
      ),
      body: switch (exercises) {
        AsyncData(:final value) => _ExerciseList(exercises: value),
        AsyncError(:final error) =>
          Center(child: Text('Greška pri učitavanju vježbi: $error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _ExerciseList extends StatelessWidget {
  const _ExerciseList({required this.exercises});

  final List<Exercise> exercises;

  @override
  Widget build(BuildContext context) {
    if (exercises.isEmpty) {
      return const Center(child: Text('Katalog je prazan.'));
    }

    final headerStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        );

    return ListView(
      // Razmak na dnu da gumb za dodavanje ne prekriva zadnju vježbu.
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        for (final category in ExerciseCategory.values)
          if (exercises.any((e) => e.category == category)) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(category.label, style: headerStyle),
            ),
            for (final exercise in exercises.where((e) => e.category == category))
              ListTile(
                title: Text(exercise.name),
                subtitle: Text(
                  exercise.isTimed
                      ? 'Mjeri se trajanjem'
                      : 'Mjeri se ponavljanjima',
                ),
              ),
          ],
      ],
    );
  }
}
