import 'package:core/core.dart';

/// Implementacija repozitorija koja podatke drži u memoriji.
///
/// Aplikacija koristi SQLite implementaciju iz paketa `data`; ova se koristi
/// u testovima, gdje zamjenjuje bazu preko `activityRepositoryProvider`.
class InMemoryActivityRepository implements ActivityRepository {
  InMemoryActivityRepository([List<Activity> initial = const []]) {
    for (final activity in initial) {
      _activities[_nextId++] = activity;
    }
  }

  /// Repozitorij s nekoliko primjera aktivnosti, za isprobavanje prikaza.
  factory InMemoryActivityRepository.withSampleData() {
    const pushUp = Exercise(name: 'Sklekovi', category: ExerciseCategory.push);
    const pullUp = Exercise(name: 'Zgibovi', category: ExerciseCategory.pull);
    const squat = Exercise(name: 'Čučnjevi', category: ExerciseCategory.legs);
    final now = DateTime.now();

    return InMemoryActivityRepository([
      RunActivity(
        date: now.subtract(const Duration(days: 1)),
        duration: const Duration(minutes: 28, seconds: 10),
        distanceKm: 5,
        runType: RunType.easy,
      ),
      WorkoutActivity(
        date: now.subtract(const Duration(days: 2)),
        duration: const Duration(minutes: 40),
        name: 'Gornji dio tijela',
        sets: const [
          ExerciseSet(exercise: pushUp, reps: 20),
          ExerciseSet(exercise: pushUp, reps: 15),
          ExerciseSet(exercise: pullUp, reps: 8),
          ExerciseSet(exercise: pullUp, reps: 6),
        ],
      ),
      RunActivity(
        date: now.subtract(const Duration(days: 4)),
        duration: const Duration(minutes: 52),
        distanceKm: 10,
        runType: RunType.long,
        notes: 'Uz rijeku, lagani vjetar.',
      ),
      WorkoutActivity(
        date: now.subtract(const Duration(days: 5)),
        duration: const Duration(minutes: 30),
        name: 'Noge',
        sets: const [
          ExerciseSet(exercise: squat, reps: 25),
          ExerciseSet(exercise: squat, reps: 25),
        ],
      ),
    ]);
  }

  final Map<int, Activity> _activities = {};
  int _nextId = 1;

  @override
  Future<List<Activity>> getActivities({DateTime? from, DateTime? to}) async {
    return _activities.values
        .where((a) => from == null || !a.date.isBefore(from))
        .where((a) => to == null || !a.date.isAfter(to))
        .toList();
  }

  @override
  Future<Activity?> getActivity(int id) async => _activities[id];

  @override
  Future<int> saveActivity(Activity activity) async {
    final id = activity.id ?? _nextId++;
    _activities[id] = activity;
    return id;
  }

  @override
  Future<void> deleteActivity(int id) async {
    _activities.remove(id);
  }
}
