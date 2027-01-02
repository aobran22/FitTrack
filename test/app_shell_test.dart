import 'package:fittrack/data/in_memory_activity_repository.dart';
import 'package:fittrack/data/repository_providers.dart';
import 'package:fittrack/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        // Bez prave baze: aplikacija dobiva praznu implementaciju u memoriji.
        overrides: [
          activityRepositoryProvider
              .overrideWith((ref) => InMemoryActivityRepository()),
        ],
        child: const FitTrackApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('aplikacija se otvara na ekranu povijesti', (tester) async {
    await pumpApp(tester);

    expect(find.text('Povijest treninga'), findsOneWidget);
    expect(find.text('Još nema evidentiranih aktivnosti.'), findsOneWidget);
  });

  testWidgets('povijest nudi prikaz kao listu i kao kalendar', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Način prikaza'));
    await tester.pumpAndSettle();
    expect(find.text('Lista'), findsOneWidget);
    expect(find.text('Kalendar'), findsOneWidget);

    await tester.tap(find.text('Kalendar'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Sljedeći mjesec'), findsOneWidget);
  });

  testWidgets('navigacijska traka otvara sve ekrane', (tester) async {
    await pumpApp(tester);

    final screens = {
      'Unos': 'Nova aktivnost',
      'Plan': 'Tjedni plan',
      'Statistika': 'Statistika',
      'Povijest': 'Povijest treninga',
    };

    for (final MapEntry(key: tab, value: title) in screens.entries) {
      await tester.tap(find.widgetWithText(NavigationDestination, tab));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, title), findsOneWidget);
    }
  });
}
