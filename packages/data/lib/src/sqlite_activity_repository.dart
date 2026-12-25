import 'package:core/core.dart';
import 'package:sqflite/sqflite.dart';

import 'fittrack_database.dart';
import 'mappers.dart';

/// Implementacija [ActivityRepository] nad SQLite bazom.
class SqliteActivityRepository implements ActivityRepository {
  SqliteActivityRepository(this._database);

  final FitTrackDatabase _database;

  Database get _db => _database.database;

  @override
  Future<List<Activity>> getActivities({DateTime? from, DateTime? to}) async {
    final conditions = <String>[];
    final args = <Object>[];
    if (from != null) {
      conditions.add('date >= ?');
      args.add(from.toIso8601String());
    }
    if (to != null) {
      conditions.add('date <= ?');
      args.add(to.toIso8601String());
    }

    final rows = await _db.query(
      'activities',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date DESC',
    );
    return _toActivities(rows);
  }

  @override
  Future<Activity?> getActivity(int id) async {
    final rows = await _db.query(
      'activities',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    final activities = await _toActivities(rows);
    return activities.isEmpty ? null : activities.first;
  }

  @override
  Future<int> saveActivity(Activity activity) {
    // Aktivnost i njezine serije spremaju se u jednoj transakciji:
    // ili se spremi sve, ili ništa.
    return _db.transaction((txn) async {
      final values = activityToRow(activity);
      final int id;
      if (activity.id == null) {
        id = await txn.insert('activities', values);
      } else {
        id = activity.id!;
        final updated = await txn.update(
          'activities',
          values,
          where: 'id = ?',
          whereArgs: [id],
        );
        if (updated == 0) {
          await txn.insert('activities', {...values, 'id': id});
        }
      }

      // Serije se uvijek zapisuju iznova, tako da izmjena treninga
      // ne ostavlja stare serije u bazi.
      await txn.delete(
        'exercise_sets',
        where: 'activity_id = ?',
        whereArgs: [id],
      );
      if (activity is WorkoutActivity) {
        for (var i = 0; i < activity.sets.length; i++) {
          await txn.insert('exercise_sets', setToRow(activity.sets[i], id, i));
        }
      }
      return id;
    });
  }

  @override
  Future<void> deleteActivity(int id) async {
    // Serije se brišu automatski (ON DELETE CASCADE).
    await _db.delete('activities', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Activity>> _toActivities(List<Map<String, Object?>> rows) async {
    final workoutIds = [
      for (final row in rows)
        if (row['type'] == 'workout') row['id'] as int,
    ];
    final setsByActivity = await _loadSets(workoutIds);
    return [
      for (final row in rows)
        activityFromRow(row, setsByActivity[row['id']] ?? const []),
    ];
  }

  /// Dohvaća serije za više treninga odjednom (jedan upit umjesto jednog po treningu).
  Future<Map<int, List<ExerciseSet>>> _loadSets(List<int> activityIds) async {
    if (activityIds.isEmpty) return {};

    final placeholders = List.filled(activityIds.length, '?').join(', ');
    final rows = await _db.rawQuery(
      '''
      SELECT s.activity_id, s.reps, s.duration_seconds,
             e.id AS exercise_id, e.name, e.category, e.description, e.is_timed
      FROM exercise_sets s
      JOIN exercises e ON e.id = s.exercise_id
      WHERE s.activity_id IN ($placeholders)
      ORDER BY s.activity_id, s.position
      ''',
      activityIds,
    );

    final result = <int, List<ExerciseSet>>{};
    for (final row in rows) {
      final activityId = row['activity_id'] as int;
      (result[activityId] ??= []).add(setFromRow(row));
    }
    return result;
  }
}
