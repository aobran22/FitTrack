part of 'activity.dart';

/// Trening vlastitom težinom sastavljen od serija vježbi.
final class WorkoutActivity extends Activity {
  const WorkoutActivity({
    super.id,
    required super.date,
    required super.duration,
    super.notes,
    required this.name,
    this.sets = const [],
  });

  /// Naziv treninga, npr. "Gornji dio tijela".
  final String name;
  final List<ExerciseSet> sets;

  @override
  String get title => name;

  /// Ukupan broj ponavljanja u svim serijama (serije na vrijeme se ne broje).
  int get totalReps => sets.fold(0, (sum, set) => sum + (set.reps ?? 0));
}
