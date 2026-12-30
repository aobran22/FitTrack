import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repository_providers.dart';

/// Sve vježbe iz kataloga. Nakon dodavanja vježbe provider se poništava
/// (`ref.invalidate`), pa se popis ponovno učita.
final exercisesProvider = FutureProvider<List<Exercise>>((ref) {
  return ref.watch(exerciseRepositoryProvider).getExercises();
});
