import 'exercise.dart';

/// Jedna serija vježbe unutar treninga.
///
/// Za vježbe s ponavljanjima popunjava se [reps], a za vježbe na vrijeme [duration].
class ExerciseSet {
  const ExerciseSet({
    required this.exercise,
    this.reps,
    this.duration,
  }) : assert(reps != null || duration != null,
            'Serija mora imati broj ponavljanja ili trajanje.');

  final Exercise exercise;
  final int? reps;
  final Duration? duration;
}
