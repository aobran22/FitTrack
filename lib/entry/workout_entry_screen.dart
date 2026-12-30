import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'add_set_sheet.dart';
import 'entry_widgets.dart';

/// Forma za unos treninga vlastitom težinom sa serijama.
class WorkoutEntryScreen extends ConsumerStatefulWidget {
  const WorkoutEntryScreen({super.key});

  @override
  ConsumerState<WorkoutEntryScreen> createState() => _WorkoutEntryScreenState();
}

class _WorkoutEntryScreenState extends ConsumerState<WorkoutEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _durationController = TextEditingController();
  final _notesController = TextEditingController();
  final List<ExerciseSet> _sets = [];
  DateTime _date = DateTime.now();
  String? _setsError;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addSet() async {
    final set = await showModalBottomSheet<ExerciseSet>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AddSetSheet(),
    );
    if (set == null) return;
    setState(() {
      _sets.add(set);
      _setsError = null;
    });
  }

  Future<void> _save() async {
    final formValid = _formKey.currentState!.validate();
    final hasSets = _sets.isNotEmpty;
    setState(() => _setsError = hasSets ? null : 'Dodaj barem jednu seriju.');
    if (!formValid || !hasSets) return;

    setState(() => _saving = true);
    final workout = WorkoutActivity(
      date: _date,
      duration: Duration(minutes: parsePositiveInt(_durationController.text)!),
      name: _nameController.text.trim(),
      sets: List.unmodifiable(_sets),
      notes: notesOrNull(_notesController),
    );
    await saveActivityAndRefresh(ref, workout);

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Trening je spremljen.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Novi trening')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Naziv treninga',
                  hintText: 'npr. Gornji dio tijela',
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Upiši naziv treninga.'
                    : null,
              ),
              const SizedBox(height: 8),
              ActivityDateField(
                value: _date,
                onChanged: (date) => setState(() => _date = date),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _durationController,
                decoration: const InputDecoration(labelText: 'Trajanje (min)'),
                keyboardType: TextInputType.number,
                validator: (value) => parsePositiveInt(value ?? '') == null
                    ? 'Upiši trajanje u minutama.'
                    : null,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text('Serije', style: theme.textTheme.titleMedium),
                  ),
                  TextButton.icon(
                    onPressed: _addSet,
                    icon: const Icon(Icons.add),
                    label: const Text('Dodaj seriju'),
                  ),
                ],
              ),
              if (_sets.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('Još nema serija.'),
                ),
              for (final (index, set) in _sets.indexed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  title: Text(set.exercise.name),
                  subtitle: Text(_describeSet(set)),
                  trailing: IconButton(
                    tooltip: 'Ukloni seriju',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => setState(() => _sets.removeAt(index)),
                  ),
                ),
              if (_setsError case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    error,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              const SizedBox(height: 24),
              NotesField(controller: _notesController),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text('Spremi'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _describeSet(ExerciseSet set) {
    if (set.reps case final reps?) return '$reps ponavljanja';
    return '${set.duration!.inSeconds} s';
  }
}
