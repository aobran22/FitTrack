import 'package:core/core.dart';

/// Katalog vježbi u memoriji, za testove.
class InMemoryExerciseRepository implements ExerciseRepository {
  InMemoryExerciseRepository([List<Exercise> initial = const []]) {
    for (final exercise in initial) {
      _store(exercise);
    }
  }

  final Map<int, Exercise> _exercises = {};
  int _nextId = 1;

  int _store(Exercise exercise) {
    final id = exercise.id ?? _nextId++;
    if (id >= _nextId) _nextId = id + 1;
    _exercises[id] = Exercise(
      id: id,
      name: exercise.name,
      category: exercise.category,
      description: exercise.description,
      isTimed: exercise.isTimed,
    );
    return id;
  }

  @override
  Future<List<Exercise>> getExercises() async => _exercises.values.toList();

  @override
  Future<int> saveExercise(Exercise exercise) async => _store(exercise);

  @override
  Future<void> deleteExercise(int id) async {
    _exercises.remove(id);
  }
}
