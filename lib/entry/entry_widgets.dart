import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repository_providers.dart';
import '../history/history_providers.dart';

/// Sprema aktivnost i osvježava povijest, da se nova aktivnost odmah vidi.
Future<void> saveActivityAndRefresh(WidgetRef ref, Activity activity) async {
  await ref.read(activityRepositoryProvider).saveActivity(activity);
  ref.invalidate(activityHistoryProvider);
}

/// Redak s datumom aktivnosti koji otvara izbornik datuma.
///
/// Mijenja se samo dan; vrijeme ostaje ono iz [value], da aktivnosti
/// istog dana zadrže redoslijed unosa.
class ActivityDateField extends StatelessWidget {
  const ActivityDateField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    onChanged(DateTime(
      picked.year,
      picked.month,
      picked.day,
      value.hour,
      value.minute,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event),
      title: const Text('Datum'),
      subtitle: Text(formatDate(value)),
      trailing: const Icon(Icons.edit_calendar),
      onTap: () => _pick(context),
    );
  }
}

/// Polje za bilješke, zajedničko za trening i trčanje.
class NotesField extends StatelessWidget {
  const NotesField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(labelText: 'Bilješke (nije obavezno)'),
      textCapitalization: TextCapitalization.sentences,
      minLines: 2,
      maxLines: 4,
    );
  }
}

/// Bilješka iz polja ili `null` ako je polje prazno.
String? notesOrNull(TextEditingController controller) {
  final text = controller.text.trim();
  return text.isEmpty ? null : text;
}
