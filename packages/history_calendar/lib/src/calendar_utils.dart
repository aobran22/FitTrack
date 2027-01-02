// Pomoćne funkcije kalendara, odvojene od prikaza da se mogu testirati.

import 'package:core/core.dart';

const List<String> weekdayLabels = ['Pon', 'Uto', 'Sri', 'Čet', 'Pet', 'Sub', 'Ned'];

const List<String> _monthNames = [
  'Siječanj', 'Veljača', 'Ožujak', 'Travanj', 'Svibanj', 'Lipanj',
  'Srpanj', 'Kolovoz', 'Rujan', 'Listopad', 'Studeni', 'Prosinac',
];

/// Naslov mjeseca, npr. `Ožujak 2027.`
String monthTitle(DateTime month) =>
    '${_monthNames[month.month - 1]} ${month.year}.';

/// Datum bez vremena, za usporedbu i grupiranje po danima.
DateTime dayOf(DateTime dateTime) =>
    DateTime(dateTime.year, dateTime.month, dateTime.day);

/// Prvi dan mjeseca u kojem je [date].
DateTime monthOf(DateTime date) => DateTime(date.year, date.month);

/// Polja kalendara za mjesec u kojem je [month], po tjednima od ponedjeljka.
///
/// `null` su prazna polja prije prvog i nakon zadnjeg dana mjeseca, tako da
/// broj polja uvijek bude djeljiv sa 7.
List<DateTime?> monthGrid(DateTime month) {
  final first = monthOf(month);
  final daysInMonth = DateTime(first.year, first.month + 1, 0).day;
  final leadingEmpty = first.weekday - DateTime.monday;

  final cells = <DateTime?>[
    for (var i = 0; i < leadingEmpty; i++) null,
    for (var day = 1; day <= daysInMonth; day++)
      DateTime(first.year, first.month, day),
  ];
  while (cells.length % 7 != 0) {
    cells.add(null);
  }
  return cells;
}

/// Aktivnosti grupirane po danu; unutar dana zadržavaju zadani redoslijed.
Map<DateTime, List<Activity>> activitiesByDay(List<Activity> activities) {
  final result = <DateTime, List<Activity>>{};
  for (final activity in activities) {
    (result[dayOf(activity.date)] ??= []).add(activity);
  }
  return result;
}
