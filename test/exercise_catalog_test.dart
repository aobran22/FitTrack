import 'package:core/core.dart';
import 'package:fittrack/data/in_memory_exercise_repository.dart';
import 'package:fittrack/exercises/exercise_catalog_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('prikazuje vježbe grupirane po kategoriji', (tester) async {
    await pumpScreen(tester, const ExerciseCatalogScreen());

    expect(find.text('Potisak'), findsOneWidget);
    expect(find.text('Sklekovi'), findsOneWidget);
    expect(find.text('Trup'), findsOneWidget);
    expect(find.text('Plank'), findsOneWidget);
    expect(find.text('Mjeri se trajanjem'), findsOneWidget);
  });

  testWidgets('dodaje vlastitu vježbu u katalog', (tester) async {
    final exercises = InMemoryExerciseRepository(const [pushUp]);
    await pumpScreen(
      tester,
      const ExerciseCatalogScreen(),
      exercises: exercises,
    );

    await tapText(tester, 'Nova vježba');
    await enterField(tester, 'Naziv vježbe', 'Pištolj čučanj');
    await tapText(tester, 'Noge');
    await tapText(tester, 'Spremi');

    // Natrag na katalogu, s novom vježbom.
    expect(find.text('Pištolj čučanj'), findsOneWidget);
    final saved = (await exercises.getExercises())
        .firstWhere((e) => e.name == 'Pištolj čučanj');
    expect(saved.category, ExerciseCategory.legs);
    expect(saved.isTimed, isFalse);
  });

  testWidgets('vježba bez naziva se ne sprema', (tester) async {
    await pumpScreen(tester, const ExerciseCatalogScreen());

    await tapText(tester, 'Nova vježba');
    await tapText(tester, 'Spremi');

    expect(find.text('Upiši naziv vježbe.'), findsOneWidget);
  });
}
