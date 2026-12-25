import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const pushUp = Exercise(name: 'Sklekovi', category: ExerciseCategory.push);
  const plank = Exercise(
    name: 'Plank',
    category: ExerciseCategory.core,
    isTimed: true,
  );

  group('RunActivity', () {
    test('računa tempo po kilometru', () {
      final run = RunActivity(
        date: DateTime(2027, 3, 5),
        duration: const Duration(minutes: 27, seconds: 30),
        distanceKm: 5,
      );

      expect(run.pacePerKm, const Duration(minutes: 5, seconds: 30));
    });

    test('vraća null tempo za udaljenost 0', () {
      final run = RunActivity(
        date: DateTime(2027, 3, 5),
        duration: const Duration(minutes: 10),
        distanceKm: 0,
      );

      expect(run.pacePerKm, isNull);
    });
  });

  group('WorkoutActivity', () {
    test('zbraja ponavljanja i preskače serije na vrijeme', () {
      final workout = WorkoutActivity(
        date: DateTime(2027, 3, 5),
        duration: const Duration(minutes: 40),
        name: 'Gornji dio tijela',
        sets: const [
          ExerciseSet(exercise: pushUp, reps: 15),
          ExerciseSet(exercise: pushUp, reps: 12),
          ExerciseSet(exercise: plank, duration: Duration(seconds: 60)),
        ],
      );

      expect(workout.totalReps, 27);
    });
  });

  group('formateri', () {
    test('formatiraju datum, trajanje i tempo', () {
      expect(formatDate(DateTime(2027, 3, 5)), '05.03.2027.');
      expect(formatDuration(const Duration(minutes: 45)), '45 min');
      expect(formatDuration(const Duration(minutes: 65)), '1 h 05 min');
      expect(formatPace(const Duration(minutes: 5, seconds: 7)), '5:07 /km');
    });
  });
}
