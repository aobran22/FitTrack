import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'entry_widgets.dart';

/// Forma za unos trčanja.
class RunEntryScreen extends ConsumerStatefulWidget {
  const RunEntryScreen({super.key});

  @override
  ConsumerState<RunEntryScreen> createState() => _RunEntryScreenState();
}

class _RunEntryScreenState extends ConsumerState<RunEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _distanceController = TextEditingController();
  final _durationController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _date = DateTime.now();
  RunType _runType = RunType.easy;
  bool _saving = false;

  @override
  void dispose() {
    _distanceController.dispose();
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Tempo iz trenutnog unosa, ili `null` dok udaljenost i trajanje nisu ispravni.
  Duration? get _currentPace {
    final distance = parseDistanceKm(_distanceController.text);
    final duration = parseDuration(_durationController.text);
    if (distance == null || duration == null) return null;
    return RunActivity(date: _date, duration: duration, distanceKm: distance)
        .pacePerKm;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final run = RunActivity(
      date: _date,
      duration: parseDuration(_durationController.text)!,
      distanceKm: parseDistanceKm(_distanceController.text)!,
      runType: _runType,
      notes: notesOrNull(_notesController),
    );
    await saveActivityAndRefresh(ref, run);

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Trčanje je spremljeno.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pace = _currentPace;

    return Scaffold(
      appBar: AppBar(title: const Text('Novo trčanje')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ActivityDateField(
                value: _date,
                onChanged: (date) => setState(() => _date = date),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _distanceController,
                decoration: const InputDecoration(labelText: 'Udaljenost (km)'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                validator: (value) => parseDistanceKm(value ?? '') == null
                    ? 'Upiši udaljenost veću od 0, npr. 5,2.'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _durationController,
                decoration: const InputDecoration(
                  labelText: 'Trajanje',
                  hintText: 'mm:ss ili h:mm:ss',
                ),
                keyboardType: TextInputType.datetime,
                onChanged: (_) => setState(() {}),
                validator: (value) => parseDuration(value ?? '') == null
                    ? 'Upiši trajanje, npr. 27:30.'
                    : null,
              ),
              const SizedBox(height: 12),
              Text(
                'Tempo: ${pace == null ? '-' : formatPace(pace)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              Text(
                'Vrsta treninga',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final type in RunType.values)
                    ChoiceChip(
                      label: Text(type.label),
                      selected: type == _runType,
                      onSelected: (_) => setState(() => _runType = type),
                    ),
                ],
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
}
