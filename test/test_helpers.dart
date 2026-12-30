import 'package:core/core.dart';
import 'package:fittrack/data/in_memory_activity_repository.dart';
import 'package:fittrack/data/in_memory_exercise_repository.dart';
import 'package:fittrack/data/repository_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const pushUp = Exercise(
  id: 1,
  name: 'Sklekovi',
  category: ExerciseCategory.push,
);

const plank = Exercise(
  id: 2,
  name: 'Plank',
  category: ExerciseCategory.core,
  isTimed: true,
);

/// Prikazuje [screen] otvoren s početnog ekrana (kao u aplikaciji), uz
/// repozitorije u memoriji umjesto baze. Ekran se nakon spremanja može zatvoriti.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  ActivityRepository? activities,
  ExerciseRepository? exercises,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        activityRepositoryProvider.overrideWith(
          (ref) => activities ?? InMemoryActivityRepository(),
        ),
        exerciseRepositoryProvider.overrideWith(
          (ref) => exercises ?? InMemoryExerciseRepository(const [pushUp, plank]),
        ),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => screen),
                ),
                child: const Text('Otvori'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Otvori'));
  await tester.pumpAndSettle();
}

/// Upisuje tekst u polje forme s oznakom [label].
Future<void> enterField(WidgetTester tester, String label, String text) async {
  final field = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump();
}

/// Pritišće gumb ili tekst [text], nakon što ga pomakne u vidljivi dio ekrana.
Future<void> tapText(WidgetTester tester, String text) async {
  final target = find.text(text);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}
