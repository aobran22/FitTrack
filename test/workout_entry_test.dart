import 'package:core/core.dart';
import 'package:fittrack/data/in_memory_activity_repository.dart';
import 'package:fittrack/entry/workout_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('trening bez serija se ne sprema', (tester) async {
    final activities = InMemoryActivityRepository();
    await pumpScreen(tester, const WorkoutEntryScreen(), activities: activities);

    await enterField(tester, 'Naziv treninga', 'Gornji dio tijela');
    await enterField(tester, 'Trajanje (min)', '40');
    await tapText(tester, 'Spremi');

    expect(find.text('Dodaj barem jednu seriju.'), findsOneWidget);
    expect(await activities.getActivities(), isEmpty);
  });

  testWidgets('dodaje serije i sprema trening', (tester) async {
    final activities = InMemoryActivityRepository();
    await pumpScreen(tester, const WorkoutEntryScreen(), activities: activities);

    await enterField(tester, 'Naziv treninga', 'Gornji dio tijela');
    await enterField(tester, 'Trajanje (min)', '40');

    // Serija s ponavljanjima.
    await tapText(tester, 'Dodaj seriju');
    await tester.tap(find.text('Sklekovi'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Broj ponavljanja'),
      '15',
    );
    await tester.tap(find.text('Dodaj'));
    await tester.pumpAndSettle();

    // Serija na vrijeme.
    await tapText(tester, 'Dodaj seriju');
    await tester.tap(find.text('Plank'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Trajanje (s)'), '60');
    await tester.tap(find.text('Dodaj'));
    await tester.pumpAndSettle();

    expect(find.text('15 ponavljanja'), findsOneWidget);
    expect(find.text('60 s'), findsOneWidget);

    await tapText(tester, 'Spremi');

    final saved = await activities.getActivities();
    expect(saved, hasLength(1));
    final workout = saved.single as WorkoutActivity;
    expect(workout.name, 'Gornji dio tijela');
    expect(workout.duration, const Duration(minutes: 40));
    expect(workout.sets.map((s) => s.exercise.name), ['Sklekovi', 'Plank']);
    expect(workout.totalReps, 15);
    expect(workout.sets[1].duration, const Duration(seconds: 60));
  });

  testWidgets('serija traži broj veći od nule', (tester) async {
    await pumpScreen(tester, const WorkoutEntryScreen());

    await tapText(tester, 'Dodaj seriju');
    await tester.tap(find.text('Sklekovi'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Broj ponavljanja'),
      '0',
    );
    await tester.tap(find.text('Dodaj'));
    await tester.pumpAndSettle();

    expect(find.text('Upiši cijeli broj veći od 0.'), findsOneWidget);
  });
}
