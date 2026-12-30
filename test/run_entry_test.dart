import 'package:core/core.dart';
import 'package:fittrack/data/in_memory_activity_repository.dart';
import 'package:fittrack/entry/run_entry_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('prazna forma prikazuje greške i ne sprema trčanje',
      (tester) async {
    final activities = InMemoryActivityRepository();
    await pumpScreen(tester, const RunEntryScreen(), activities: activities);

    await tapText(tester, 'Spremi');

    expect(find.text('Upiši udaljenost veću od 0, npr. 5,2.'), findsOneWidget);
    expect(find.text('Upiši trajanje, npr. 27:30.'), findsOneWidget);
    expect(await activities.getActivities(), isEmpty);
  });

  testWidgets('prikazuje tempo i sprema ispravno trčanje', (tester) async {
    final activities = InMemoryActivityRepository();
    await pumpScreen(tester, const RunEntryScreen(), activities: activities);

    await enterField(tester, 'Udaljenost (km)', '5');
    await enterField(tester, 'Trajanje', '27:30');
    expect(find.text('Tempo: 5:30 /km'), findsOneWidget);

    await tapText(tester, 'Tempo');
    await tapText(tester, 'Spremi');

    final saved = await activities.getActivities();
    expect(saved, hasLength(1));
    final run = saved.single as RunActivity;
    expect(run.distanceKm, 5);
    expect(run.duration, const Duration(minutes: 27, seconds: 30));
    expect(run.runType, RunType.tempo);
    expect(find.text('Trčanje je spremljeno.'), findsOneWidget);
  });
}
