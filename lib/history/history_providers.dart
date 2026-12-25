import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repository_providers.dart';
import 'history_modules.dart';

/// Sve aktivnosti, poredane od najnovije prema najstarijoj. Ovo su ulazni podaci
/// koje dobiva svaki modul prikaza.
final activityHistoryProvider = FutureProvider<List<Activity>>((ref) async {
  final repository = ref.watch(activityRepositoryProvider);
  final activities = await repository.getActivities();
  return [...activities]..sort((a, b) => b.date.compareTo(a.date));
});

/// Identifikator modula prikaza koji je korisnik odabrao (`null` = zadani, prvi u listi).
class SelectedHistoryModuleNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String moduleId) => state = moduleId;
}

final selectedHistoryModuleIdProvider =
    NotifierProvider<SelectedHistoryModuleNotifier, String?>(
  SelectedHistoryModuleNotifier.new,
);

/// Trenutno aktivni modul prikaza. Ako odabrani modul ne postoji, koristi se prvi registrirani.
final activeHistoryModuleProvider = Provider<HistoryViewModule>((ref) {
  final modules = ref.watch(historyModulesProvider);
  final selectedId = ref.watch(selectedHistoryModuleIdProvider);
  return modules.firstWhere(
    (module) => module.id == selectedId,
    orElse: () => modules.first,
  );
});
