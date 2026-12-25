import 'package:core/core.dart';
import 'package:flutter/material.dart';

/// Prikazuje povijest kao kronološku listu, od najnovije aktivnosti prema najstarijoj.
class ListHistoryModule implements HistoryViewModule {
  const ListHistoryModule();

  @override
  String get id => 'list';

  @override
  String get displayName => 'Lista';

  @override
  IconData get icon => Icons.view_list;

  @override
  Widget buildView(BuildContext context, HistoryViewData data) =>
      _ActivityList(data: data);
}

class _ActivityList extends StatelessWidget {
  const _ActivityList({required this.data});

  final HistoryViewData data;

  @override
  Widget build(BuildContext context) {
    if (data.activities.isEmpty) {
      return const Center(child: Text('Još nema evidentiranih aktivnosti.'));
    }

    return ListView.separated(
      itemCount: data.activities.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final activity = data.activities[index];
        return ListTile(
          leading: Icon(_iconFor(activity)),
          title: Text(activity.title),
          subtitle: Text(
            '${formatDate(activity.date)} · ${formatDuration(activity.duration)}',
          ),
          trailing: Text(_summaryFor(activity)),
          onTap: () => data.onActivitySelected(activity),
        );
      },
    );
  }

  IconData _iconFor(Activity activity) => switch (activity) {
        WorkoutActivity() => Icons.fitness_center,
        RunActivity() => Icons.directions_run,
      };

  String _summaryFor(Activity activity) => switch (activity) {
        WorkoutActivity(:final totalReps) => '$totalReps pon.',
        RunActivity(:final pacePerKm) =>
          pacePerKm == null ? '' : formatPace(pacePerKm),
      };
}
