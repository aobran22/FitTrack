import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'history_modules.dart';
import 'history_providers.dart';

/// Ekran povijesti treninga.
///
/// Ne zna koji moduli prikaza postoje. Izbornik za odabir gradi iz liste
/// [historyModulesProvider], a sam prikaz prepušta aktivnom modulu.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modules = ref.watch(historyModulesProvider);
    final activeModule = ref.watch(activeHistoryModuleProvider);
    final history = ref.watch(activityHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Povijest treninga'),
        actions: [
          // Izbornik se prikazuje samo kad postoji više od jednog načina prikaza.
          if (modules.length > 1)
            PopupMenuButton<String>(
              tooltip: 'Način prikaza',
              icon: Icon(activeModule.icon),
              onSelected: (id) =>
                  ref.read(selectedHistoryModuleIdProvider.notifier).select(id),
              itemBuilder: (context) => [
                for (final module in modules)
                  PopupMenuItem<String>(
                    value: module.id,
                    child: ListTile(
                      leading: Icon(module.icon),
                      title: Text(module.displayName),
                      trailing: module.id == activeModule.id
                          ? const Icon(Icons.check)
                          : null,
                    ),
                  ),
              ],
            ),
        ],
      ),
      body: switch (history) {
        AsyncData(:final value) => activeModule.buildView(
            context,
            HistoryViewData(
              activities: value,
              onActivitySelected: (activity) =>
                  _showActivityDetails(context, activity),
            ),
          ),
        AsyncError(:final error) =>
          Center(child: Text('Greška pri učitavanju povijesti: $error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  void _showActivityDetails(BuildContext context, Activity activity) {
    final details = switch (activity) {
      WorkoutActivity(:final sets, :final totalReps) =>
        '${sets.length} serija · $totalReps ponavljanja',
      RunActivity(:final runType, :final pacePerKm) =>
        '${runType.label} · ${pacePerKm == null ? '-' : formatPace(pacePerKm)}',
    };

    showModalBottomSheet<void>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(activity.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              '${formatDate(activity.date)} · ${formatDuration(activity.duration)}',
            ),
            Text(details),
            if (activity.notes case final notes?) ...[
              const SizedBox(height: 8),
              Text(notes),
            ],
          ],
        ),
      ),
    );
  }
}
