import '../models/activity.dart';

/// Pristup evidentiranim aktivnostima.
///
/// Aplikacija ovisi samo o ovom sučelju. Konkretna implementacija (SQLite, u memoriji,
/// lažna za testove) ubacuje se izvana, što je primjena DIP principa.
abstract interface class ActivityRepository {
  /// Vraća aktivnosti, po želji ograničene na razdoblje [from]–[to] (uključivo).
  Future<List<Activity>> getActivities({DateTime? from, DateTime? to});

  Future<Activity?> getActivity(int id);

  /// Sprema novu ili ažurira postojeću aktivnost i vraća njezin identifikator.
  Future<int> saveActivity(Activity activity);

  Future<void> deleteActivity(int id);
}
