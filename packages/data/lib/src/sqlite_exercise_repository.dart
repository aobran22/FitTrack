import 'package:core/core.dart';

import 'fittrack_database.dart';
import 'mappers.dart';

/// Implementacija [ExerciseRepository] nad SQLite bazom.
class SqliteExerciseRepository implements ExerciseRepository {
  SqliteExerciseRepository(this._database);

  final FitTrackDatabase _database;

  @override
  Future<List<Exercise>> getExercises() async {
    final rows = await _database.database.query(
      'exercises',
      orderBy: 'category, name',
    );
    return rows.map(exerciseFromRow).toList();
  }

  @override
  Future<int> saveExercise(Exercise exercise) async {
    final values = exerciseToRow(exercise);
    final id = exercise.id;
    if (id == null) {
      return _database.database.insert('exercises', values);
    }
    await _database.database.update(
      'exercises',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    return id;
  }

  /// Briše vježbu. Vježba koja se koristi u nekoj seriji ne može se obrisati
  /// (baza tada javlja grešku zbog stranog ključa).
  @override
  Future<void> deleteExercise(int id) async {
    await _database.database
        .delete('exercises', where: 'id = ?', whereArgs: [id]);
  }
}
