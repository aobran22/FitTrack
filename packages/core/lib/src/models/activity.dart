import 'exercise_set.dart';

part 'run_activity.dart';
part 'workout_activity.dart';

/// Zajednička nadklasa svih evidentiranih aktivnosti (trening vlastitom težinom ili trčanje).
///
/// Klasa je `sealed`, pa prevoditelj zna sve njezine podklase. Zbog toga `switch` nad
/// aktivnošću mora obraditi svaku vrstu, inače se kod ne prevodi.
sealed class Activity {
  const Activity({
    this.id,
    required this.date,
    required this.duration,
    this.notes,
  });

  /// Identifikator iz baze; `null` dok aktivnost nije spremljena.
  final int? id;

  /// Datum i vrijeme početka aktivnosti.
  final DateTime date;

  /// Ukupno trajanje aktivnosti.
  final Duration duration;

  /// Slobodne bilješke korisnika.
  final String? notes;

  /// Kratki naslov za prikaz u povijesti.
  String get title;
}
