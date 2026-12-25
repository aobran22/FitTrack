import '../models/exercise.dart';

/// Pristup katalogu vježbi.
abstract interface class ExerciseRepository {
  Future<List<Exercise>> getExercises();

  /// Sprema novu ili ažurira postojeću vježbu i vraća njezin identifikator.
  Future<int> saveExercise(Exercise exercise);

  Future<void> deleteExercise(int id);
}
