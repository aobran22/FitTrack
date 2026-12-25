import 'package:core/core.dart';
import 'package:data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Otvorena baza podataka.
///
/// Baza se otvara asinkrono u `main()` prije pokretanja aplikacije i ovdje
/// se postavlja preko `overrides` u `ProviderScope`.
final databaseProvider = Provider<FitTrackDatabase>(
  (ref) => throw UnimplementedError(
    'databaseProvider mora biti postavljen u main() preko overrides.',
  ),
);

/// Repozitorij aktivnosti koji koristi cijela aplikacija.
///
/// Ostatak aplikacije ovisi samo o sučelju [ActivityRepository]. U testovima se
/// ovaj provider zamjenjuje implementacijom u memoriji.
final activityRepositoryProvider = Provider<ActivityRepository>(
  (ref) => SqliteActivityRepository(ref.watch(databaseProvider)),
);

/// Repozitorij kataloga vježbi.
final exerciseRepositoryProvider = Provider<ExerciseRepository>(
  (ref) => SqliteExerciseRepository(ref.watch(databaseProvider)),
);
