import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:history_calendar/history_calendar.dart';

void main() {
  final run = RunActivity(
    date: DateTime(2027, 3, 5, 18),
    duration: const Duration(minutes: 30),
    distanceKm: 5,
  );
  final workout = WorkoutActivity(
    date: DateTime(2027, 3, 8, 19),
    duration: const Duration(minutes: 40),
    name: 'Gornji dio tijela',
  );

  Activity? selected;

  Future<void> pumpCalendar(WidgetTester tester) async {
    selected = null;
    // "Danas" je 10. ožujka 2027., da test ne ovisi o stvarnom datumu.
    final module = CalendarHistoryModule(now: () => DateTime(2027, 3, 10));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => module.buildView(
              context,
              HistoryViewData(
                activities: [workout, run],
                onActivitySelected: (activity) => selected = activity,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('prikazuje tekući mjesec i označava dane s aktivnostima',
      (tester) async {
    await pumpCalendar(tester);

    expect(find.text('Ožujak 2027.'), findsOneWidget);
    expect(find.byKey(const Key('run-marker')), findsOneWidget);
    expect(find.byKey(const Key('workout-marker')), findsOneWidget);
    expect(find.text('Nema aktivnosti za 10.03.2027.'), findsOneWidget);
  });

  testWidgets('dodir na dan prikazuje aktivnosti, a dodir na aktivnost je vraća',
      (tester) async {
    await pumpCalendar(tester);

    await tester.tap(find.text('8'));
    await tester.pump();
    expect(find.text('Gornji dio tijela'), findsOneWidget);

    await tester.tap(find.text('Gornji dio tijela'));
    expect(selected, same(workout));
  });

  testWidgets('strelice mijenjaju mjesec', (tester) async {
    await pumpCalendar(tester);

    await tester.tap(find.byTooltip('Sljedeći mjesec'));
    await tester.pump();
    expect(find.text('Travanj 2027.'), findsOneWidget);
    expect(find.byKey(const Key('run-marker')), findsNothing);

    await tester.tap(find.byTooltip('Prethodni mjesec'));
    await tester.pump();
    await tester.tap(find.byTooltip('Prethodni mjesec'));
    await tester.pump();
    expect(find.text('Veljača 2027.'), findsOneWidget);
  });

  test('modul ima vlastiti identifikator i naziv', () {
    const module = CalendarHistoryModule();
    expect(module.id, 'calendar');
    expect(module.displayName, 'Kalendar');
  });
}
