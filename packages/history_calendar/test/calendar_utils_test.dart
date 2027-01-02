import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:history_calendar/history_calendar.dart';

void main() {
  group('monthGrid', () {
    test('mjesec koji počinje ponedjeljkom nema praznih polja na početku', () {
      // 1. ožujka 2027. je ponedjeljak; ožujak ima 31 dan.
      final cells = monthGrid(DateTime(2027, 3, 15));

      expect(cells.first, DateTime(2027, 3, 1));
      expect(cells.whereType<DateTime>(), hasLength(31));
      expect(cells.length % 7, 0);
    });

    test('mjesec koji počinje četvrtkom ima tri prazna polja na početku', () {
      // 1. travnja 2027. je četvrtak.
      final cells = monthGrid(DateTime(2027, 4));

      expect(cells.take(3), everyElement(isNull));
      expect(cells[3], DateTime(2027, 4, 1));
      expect(cells.whereType<DateTime>(), hasLength(30));
      expect(cells.length % 7, 0);
    });

    test('veljača u prijestupnoj godini ima 29 dana', () {
      expect(monthGrid(DateTime(2028, 2)).whereType<DateTime>(), hasLength(29));
    });
  });

  test('activitiesByDay grupira aktivnosti po danu bez obzira na vrijeme', () {
    final morning = RunActivity(
      date: DateTime(2027, 3, 5, 7),
      duration: const Duration(minutes: 30),
      distanceKm: 5,
    );
    final evening = WorkoutActivity(
      date: DateTime(2027, 3, 5, 19),
      duration: const Duration(minutes: 40),
      name: 'Večernji trening',
    );
    final nextDay = RunActivity(
      date: DateTime(2027, 3, 6, 8),
      duration: const Duration(minutes: 30),
      distanceKm: 5,
    );

    final byDay = activitiesByDay([morning, evening, nextDay]);

    expect(byDay[DateTime(2027, 3, 5)], [morning, evening]);
    expect(byDay[DateTime(2027, 3, 6)], [nextDay]);
  });

  test('monthTitle daje hrvatski naziv mjeseca', () {
    expect(monthTitle(DateTime(2027, 3)), 'Ožujak 2027.');
    expect(monthTitle(DateTime(2027, 12)), 'Prosinac 2027.');
  });
}
