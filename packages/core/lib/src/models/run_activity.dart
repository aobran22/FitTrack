part of 'activity.dart';

/// Vrsta trčanja.
enum RunType {
  easy('Lagano'),
  tempo('Tempo'),
  interval('Intervali'),
  long('Dugo trčanje');

  const RunType(this.label);

  /// Naziv vrste za prikaz u sučelju.
  final String label;
}

/// Evidentirano trčanje.
final class RunActivity extends Activity {
  const RunActivity({
    super.id,
    required super.date,
    required super.duration,
    super.notes,
    required this.distanceKm,
    this.runType = RunType.easy,
  });

  final double distanceKm;
  final RunType runType;

  @override
  String get title => 'Trčanje ${distanceKm.toStringAsFixed(1)} km';

  /// Prosječni tempo (vrijeme po kilometru); `null` ako udaljenost nije veća od nule.
  Duration? get pacePerKm {
    if (distanceKm <= 0) return null;
    return Duration(seconds: (duration.inSeconds / distanceKm).round());
  }
}
