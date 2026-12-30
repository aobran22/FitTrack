/// Pretvaranje korisničkog unosa iz formi u vrijednosti modela.
///
/// Sve funkcije vraćaju `null` za neispravan unos, pa ih forme koriste
/// i za validaciju i za čitanje vrijednosti.
library;

/// Udaljenost u kilometrima: `"5"`, `"5.2"` ili `"5,2"`. Mora biti veća od nule.
double? parseDistanceKm(String input) {
  final value = double.tryParse(input.trim().replaceAll(',', '.'));
  if (value == null || value.isNaN || value.isInfinite || value <= 0) {
    return null;
  }
  return value;
}

/// Trajanje u obliku `"45"` (minute), `"27:30"` (minute:sekunde)
/// ili `"1:05:30"` (sati:minute:sekunde). Mora biti dulje od nule.
Duration? parseDuration(String input) {
  final parts = input.trim().split(':');
  if (parts.length > 3 || parts.any((part) => part.isEmpty)) return null;

  final numbers = parts.map(int.tryParse).toList();
  if (numbers.any((n) => n == null || n < 0)) return null;

  final Duration duration;
  switch (numbers.cast<int>()) {
    case [final minutes]:
      duration = Duration(minutes: minutes);
    case [final minutes, final seconds] when seconds < 60:
      duration = Duration(minutes: minutes, seconds: seconds);
    case [final hours, final minutes, final seconds]
        when minutes < 60 && seconds < 60:
      duration = Duration(hours: hours, minutes: minutes, seconds: seconds);
    default:
      return null;
  }
  return duration > Duration.zero ? duration : null;
}

/// Cijeli broj veći od nule (broj ponavljanja, sekunde, minute).
int? parsePositiveInt(String input) {
  final value = int.tryParse(input.trim());
  return (value == null || value <= 0) ? null : value;
}
