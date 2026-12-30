import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../exercises/exercise_providers.dart';

/// Donji izbornik za dodavanje serije: prvo se odabere vježba, zatim se upiše
/// broj ponavljanja ili trajanje u sekundama (ovisno o vrsti vježbe).
/// Zatvara se s novom [ExerciseSet] ili bez rezultata.
class AddSetSheet extends ConsumerStatefulWidget {
  const AddSetSheet({super.key});

  @override
  ConsumerState<AddSetSheet> createState() => _AddSetSheetState();
}

class _AddSetSheetState extends ConsumerState<AddSetSheet> {
  final _amountController = TextEditingController();
  Exercise? _exercise;
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final exercise = _exercise!;
    final amount = parsePositiveInt(_amountController.text);
    if (amount == null) {
      setState(() => _error = 'Upiši cijeli broj veći od 0.');
      return;
    }
    Navigator.of(context).pop(
      exercise.isTimed
          ? ExerciseSet(exercise: exercise, duration: Duration(seconds: amount))
          : ExerciseSet(exercise: exercise, reps: amount),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Pomiče sadržaj iznad tipkovnice.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: _exercise == null ? _buildExerciseList() : _buildAmountForm(),
      ),
    );
  }

  Widget _buildExerciseList() {
    final exercises = ref.watch(exercisesProvider);

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.6,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Odaberi vježbu',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Expanded(
            child: switch (exercises) {
              AsyncData(:final value) => ListView(
                  children: [
                    for (final exercise in value)
                      ListTile(
                        title: Text(exercise.name),
                        subtitle: Text(exercise.category.label),
                        onTap: () => setState(() => _exercise = exercise),
                      ),
                  ],
                ),
              AsyncError(:final error) =>
                Center(child: Text('Greška pri učitavanju vježbi: $error')),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAmountForm() {
    final exercise = _exercise!;
    final label = exercise.isTimed ? 'Trajanje (s)' : 'Broj ponavljanja';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(exercise.name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: label, errorText: _error),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => setState(() {
                  _exercise = null;
                  _error = null;
                  _amountController.clear();
                }),
                child: const Text('Natrag'),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: _submit, child: const Text('Dodaj')),
            ],
          ),
        ],
      ),
    );
  }
}
