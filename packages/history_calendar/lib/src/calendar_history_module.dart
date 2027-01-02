import 'package:core/core.dart';
import 'package:flutter/material.dart';

import 'calendar_utils.dart';

/// Prikazuje povijest kao mjesečni kalendar. Dani s aktivnostima imaju oznake
/// (trening, trčanje), a dodir na dan prikazuje aktivnosti tog dana.
class CalendarHistoryModule implements HistoryViewModule {
  /// [now] određuje početni mjesec i današnji dan; u testovima se zadaje fiksni datum.
  const CalendarHistoryModule({this.now = DateTime.now});

  final DateTime Function() now;

  @override
  String get id => 'calendar';

  @override
  String get displayName => 'Kalendar';

  @override
  IconData get icon => Icons.calendar_month;

  @override
  Widget buildView(BuildContext context, HistoryViewData data) =>
      _CalendarView(data: data, today: dayOf(now()));
}

class _CalendarView extends StatefulWidget {
  const _CalendarView({required this.data, required this.today});

  final HistoryViewData data;
  final DateTime today;

  @override
  State<_CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<_CalendarView> {
  late DateTime _month = monthOf(widget.today);
  late DateTime _selectedDay = widget.today;

  void _changeMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final byDay = activitiesByDay(widget.data.activities);
    final cells = monthGrid(_month);
    final selectedActivities = byDay[_selectedDay] ?? const <Activity>[];

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Prethodni mjesec',
              icon: const Icon(Icons.chevron_left),
              onPressed: () => _changeMonth(-1),
            ),
            Expanded(
              child: Text(
                monthTitle(_month),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Sljedeći mjesec',
              icon: const Icon(Icons.chevron_right),
              onPressed: () => _changeMonth(1),
            ),
          ],
        ),
        Row(
          children: [
            for (final label in weekdayLabels)
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall,
                ),
              ),
          ],
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisExtent: 48,
          ),
          itemCount: cells.length,
          itemBuilder: (context, index) {
            final day = cells[index];
            if (day == null) return const SizedBox.shrink();
            return _DayCell(
              day: day,
              activities: byDay[day] ?? const [],
              isSelected: day == _selectedDay,
              isToday: day == widget.today,
              onTap: () => setState(() => _selectedDay = day),
            );
          },
        ),
        const Divider(height: 1),
        Expanded(
          child: selectedActivities.isEmpty
              ? Center(
                  child: Text(
                    'Nema aktivnosti za ${formatDate(_selectedDay)}',
                  ),
                )
              : ListView(
                  children: [
                    for (final activity in selectedActivities)
                      ListTile(
                        leading: Icon(_iconFor(activity)),
                        title: Text(activity.title),
                        subtitle: Text(formatDuration(activity.duration)),
                        onTap: () => widget.data.onActivitySelected(activity),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.activities,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime day;
  final List<Activity> activities;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasWorkout = activities.any((a) => a is WorkoutActivity);
    final hasRun = activities.any((a) => a is RunActivity);

    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected ? colors.primaryContainer : null,
          border: isToday ? Border.all(color: colors.primary) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${day.day}'),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (hasWorkout)
                  _Marker(key: const Key('workout-marker'), color: colors.primary),
                if (hasRun)
                  _Marker(key: const Key('run-marker'), color: colors.tertiary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

IconData _iconFor(Activity activity) => switch (activity) {
      WorkoutActivity() => Icons.fitness_center,
      RunActivity() => Icons.directions_run,
    };
