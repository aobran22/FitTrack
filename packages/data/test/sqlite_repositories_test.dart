import 'package:core/core.dart';
import 'package:data/data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late FitTrackDatabase database;
  late SqliteActivityRepository activities;
  late SqliteExerciseRepository exercises;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    // Svaki test dobiva novu, praznu bazu u memoriji.
    database = await FitTrackDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    activities = SqliteActivityRepository(database);
    exercises = SqliteExerciseRepository(database);
  });

  tearDown(() => database.close());

  Future<Exercise> exerciseNamed(String name) async =>
      (await exercises.getExercises()).firstWhere((e) => e.name == name);

  group('SqliteExerciseRepository', () {
    test('nova baza sadrži početni katalog vježbi', () async {
      final all = await exercises.getExercises();

      expect(all, isNotEmpty);
      expect(all.map((e) => e.name), containsAll(['Sklekovi', 'Plank']));
      expect((await exerciseNamed('Plank')).isTimed, isTrue);
    });

    test('sprema vlastitu vježbu', () async {
      final id = await exercises.saveExercise(
        const Exercise(name: 'Pištolj čučanj', category: ExerciseCategory.legs),
      );

      final saved = (await exercises.getExercises()).firstWhere((e) => e.id == id);
      expect(saved.name, 'Pištolj čučanj');
      expect(saved.category, ExerciseCategory.legs);
    });
  });

  group('SqliteActivityRepository', () {
    test('sprema i čita trčanje', () async {
      final id = await activities.saveActivity(
        RunActivity(
          date: DateTime(2027, 3, 5, 18, 30),
          duration: const Duration(minutes: 27, seconds: 30),
          distanceKm: 5,
          runType: RunType.tempo,
          notes: 'Uz rijeku',
        ),
      );

      final run = await activities.getActivity(id) as RunActivity;
      expect(run.id, id);
      expect(run.date, DateTime(2027, 3, 5, 18, 30));
      expect(run.distanceKm, 5);
      expect(run.runType, RunType.tempo);
      expect(run.notes, 'Uz rijeku');
      expect(run.pacePerKm, const Duration(minutes: 5, seconds: 30));
    });

    test('sprema i čita trening sa serijama istim redoslijedom', () async {
      final pushUp = await exerciseNamed('Sklekovi');
      final plank = await exerciseNamed('Plank');

      final id = await activities.saveActivity(
        WorkoutActivity(
          date: DateTime(2027, 3, 6),
          duration: const Duration(minutes: 40),
          name: 'Gornji dio tijela',
          sets: [
            ExerciseSet(exercise: pushUp, reps: 15),
            ExerciseSet(exercise: plank, duration: const Duration(seconds: 60)),
            ExerciseSet(exercise: pushUp, reps: 12),
          ],
        ),
      );

      final workout = await activities.getActivity(id) as WorkoutActivity;
      expect(workout.name, 'Gornji dio tijela');
      expect(workout.sets.map((s) => s.exercise.name),
          ['Sklekovi', 'Plank', 'Sklekovi']);
      expect(workout.sets[1].duration, const Duration(seconds: 60));
      expect(workout.totalReps, 27);
    });

    test('vraća aktivnosti od najnovije i filtrira po razdoblju', () async {
      for (final day in [1, 10, 20]) {
        await activities.saveActivity(
          RunActivity(
            date: DateTime(2027, 3, day),
            duration: const Duration(minutes: 30),
            distanceKm: day.toDouble(),
          ),
        );
      }

      final all = await activities.getActivities();
      expect(all.map((a) => a.date.day), [20, 10, 1]);

      final march5to15 = await activities.getActivities(
        from: DateTime(2027, 3, 5),
        to: DateTime(2027, 3, 15),
      );
      expect(march5to15.map((a) => a.date.day), [10]);
    });

    test('izmjena treninga zamjenjuje stare serije', () async {
      final squat = await exerciseNamed('Čučnjevi');
      final original = WorkoutActivity(
        date: DateTime(2027, 3, 7),
        duration: const Duration(minutes: 30),
        name: 'Noge',
        sets: [
          ExerciseSet(exercise: squat, reps: 20),
          ExerciseSet(exercise: squat, reps: 20),
        ],
      );
      final id = await activities.saveActivity(original);

      await activities.saveActivity(
        WorkoutActivity(
          id: id,
          date: original.date,
          duration: original.duration,
          name: 'Noge (izmijenjeno)',
          sets: [ExerciseSet(exercise: squat, reps: 30)],
        ),
      );

      final updated = await activities.getActivity(id) as WorkoutActivity;
      expect(updated.name, 'Noge (izmijenjeno)');
      expect(updated.sets, hasLength(1));
      expect(updated.totalReps, 30);
    });

    test('brisanje treninga briše i njegove serije', () async {
      final squat = await exerciseNamed('Čučnjevi');
      final id = await activities.saveActivity(
        WorkoutActivity(
          date: DateTime(2027, 3, 8),
          duration: const Duration(minutes: 20),
          name: 'Noge',
          sets: [ExerciseSet(exercise: squat, reps: 25)],
        ),
      );

      await activities.deleteActivity(id);

      expect(await activities.getActivity(id), isNull);
      final remainingSets =
          await database.database.rawQuery('SELECT COUNT(*) AS n FROM exercise_sets');
      expect(remainingSets.first['n'], 0);
    });

    test('odbija seriju s vježbom koja nije spremljena u bazu', () async {
      const unsaved = Exercise(name: 'Nepostojeća', category: ExerciseCategory.core);

      await expectLater(
        activities.saveActivity(
          WorkoutActivity(
            date: DateTime(2027, 3, 9),
            duration: const Duration(minutes: 10),
            name: 'Test',
            sets: const [ExerciseSet(exercise: unsaved, reps: 10)],
          ),
        ),
        throwsArgumentError,
      );
      // Transakcija je poništena: trening nije spremljen.
      expect(await activities.getActivities(), isEmpty);
    });
  });
}
