/// Zajedničke funkcije za formatiranje, da svi moduli prikazuju podatke na isti način.
library;

String _twoDigits(int n) => n.toString().padLeft(2, '0');

/// Datum u hrvatskom obliku, npr. `05.03.2027.`
String formatDate(DateTime date) =>
    '${_twoDigits(date.day)}.${_twoDigits(date.month)}.${date.year}.';

/// Trajanje u obliku `1 h 05 min` ili `45 min`.
String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  if (hours > 0) return '$hours h ${_twoDigits(minutes)} min';
  return '$minutes min';
}

/// Tempo u obliku `5:30 /km`.
String formatPace(Duration pacePerKm) {
  final minutes = pacePerKm.inMinutes;
  final seconds = pacePerKm.inSeconds.remainder(60);
  return '$minutes:${_twoDigits(seconds)} /km';
}
