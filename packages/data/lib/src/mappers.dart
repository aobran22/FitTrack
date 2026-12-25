/// Pretvorbe između modela iz `core` i redaka u bazi.
/// Interni dio paketa: ne izvozi se iz `data.dart`.
library;

import 'package:core/core.dart';

Map<String, Object?> exerciseToRow(Exercise exercise) => {
      'name': exercise.name,
      'category': exercise.category.name,
      'description': exercise.description,
      'is_timed': exercise.isTimed ? 1 : 0,
    };

/// [idColumn] je naziv stupca s identifikatorom vježbe (u spojenom upitu
/// sa serijama to je `exercise_id`).
Exercise exerciseFromRow(Map<String, Object?> row, {String idColumn = 'id'}) =>
    Exercise(
      id: row[idColumn] as int,
      name: row['name'] as String,
      category: ExerciseCategory.values.byName(row['category'] as String),
      description: row['description'] as String?,
      isTimed: (row['is_timed'] as int) == 1,
    );

Map<String, Object?> activityToRow(Activity activity) {
  final common = <String, Object?>{
    'date': activity.date.toIso8601String(),
    'duration_seconds': activity.duration.inSeconds,
    'notes': activity.notes,
  };
  return switch (activity) {
    WorkoutActivity(:final name) => {
        ...common,
        'type': 'workout',
        'name': name,
        'distance_km': null,
        'run_type': null,
      },
    RunActivity(:final distanceKm, :final runType) => {
        ...common,
        'type': 'run',
        'name': null,
        'distance_km': distanceKm,
        'run_type': runType.name,
      },
  };
}

Activity activityFromRow(Map<String, Object?> row, List<ExerciseSet> sets) {
  final id = row['id'] as int;
  final date = DateTime.parse(row['date'] as String);
  final duration = Duration(seconds: row['duration_seconds'] as int);
  final notes = row['notes'] as String?;

  return switch (row['type']) {
    'workout' => WorkoutActivity(
        id: id,
        date: date,
        duration: duration,
        notes: notes,
        name: row['name'] as String,
        sets: sets,
      ),
    'run' => RunActivity(
        id: id,
        date: date,
        duration: duration,
        notes: notes,
        distanceKm: (row['distance_km'] as num).toDouble(),
        runType: RunType.values.byName(row['run_type'] as String),
      ),
    final type => throw StateError('Nepoznata vrsta aktivnosti u bazi: $type'),
  };
}

Map<String, Object?> setToRow(ExerciseSet set, int activityId, int position) {
  final exerciseId = set.exercise.id;
  if (exerciseId == null) {
    throw ArgumentError(
      'Vježba "${set.exercise.name}" nije spremljena u bazu, pa se serija ne može spremiti.',
    );
  }
  return {
    'activity_id': activityId,
    'exercise_id': exerciseId,
    'position': position,
    'reps': set.reps,
    'duration_seconds': set.duration?.inSeconds,
  };
}

ExerciseSet setFromRow(Map<String, Object?> row) {
  final seconds = row['duration_seconds'] as int?;
  return ExerciseSet(
    exercise: exerciseFromRow(row, idColumn: 'exercise_id'),
    reps: row['reps'] as int?,
    duration: seconds == null ? null : Duration(seconds: seconds),
  );
}
