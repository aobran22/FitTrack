import 'package:core/core.dart';
import 'package:fittrack/data/in_memory_activity_repository.dart';
import 'package:fittrack/data/repository_providers.dart';
import 'package:fittrack/history/history_modules.dart';
import 'package:fittrack/history/history_providers.dart';
import 'package:fittrack/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lažni modul za testove: pokazuje da aplikacija radi s bilo kojom implementacijom sučelja.
class FakeHistoryModule implements HistoryViewModule {
  FakeHistoryModule(this.id);

  @override
  final String id;

  @override
  String get displayName => 'Lažni $id';

  @override
  IconData get icon => Icons.science;

  @override
  Widget buildView(BuildContext context, HistoryViewData data) =>
      Text('Modul $id: ${data.activities.length} aktivnosti');
}

void main() {
  group('activeHistoryModuleProvider', () {
    test('bez odabira vraća prvi registrirani modul', () {
      final container = ProviderContainer(
        overrides: [
          historyModulesProvider.overrideWith(
            (ref) => [FakeHistoryModule('a'), FakeHistoryModule('b')],
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(activeHistoryModuleProvider).id, 'a');
    });

    test('vraća modul koji je korisnik odabrao', () {
      final container = ProviderContainer(
        overrides: [
          historyModulesProvider.overrideWith(
            (ref) => [FakeHistoryModule('a'), FakeHistoryModule('b')],
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(selectedHistoryModuleIdProvider.notifier).select('b');

      expect(container.read(activeHistoryModuleProvider).id, 'b');
    });
  });

  testWidgets('ekran povijesti nudi odabir za svaki registrirani modul',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Repozitorij s dvije aktivnosti, da test ne ovisi o primjerima podataka.
          activityRepositoryProvider.overrideWith(
            (ref) => InMemoryActivityRepository([
              RunActivity(
                date: DateTime(2027, 3, 1),
                duration: const Duration(minutes: 30),
                distanceKm: 5,
              ),
              WorkoutActivity(
                date: DateTime(2027, 3, 2),
                duration: const Duration(minutes: 40),
                name: 'Gornji dio tijela',
              ),
            ]),
          ),
          historyModulesProvider.overrideWith(
            (ref) => [
              FakeHistoryModule('a'),
              FakeHistoryModule('b'),
              FakeHistoryModule('c'),
            ],
          ),
        ],
        child: const FitTrackApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Modul a: 2 aktivnosti'), findsOneWidget);

    await tester.tap(find.byTooltip('Način prikaza'));
    await tester.pumpAndSettle();

    expect(find.text('Lažni a'), findsOneWidget);
    expect(find.text('Lažni b'), findsOneWidget);
    expect(find.text('Lažni c'), findsOneWidget);

    await tester.tap(find.text('Lažni c'));
    await tester.pumpAndSettle();

    expect(find.text('Modul c: 2 aktivnosti'), findsOneWidget);
  });
}
