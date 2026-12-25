import 'package:flutter/widgets.dart';

import '../models/activity.dart';

/// Ugovor koji mora ispuniti svaki način prikaza povijesti treninga
/// (lista, kalendar, vremenska crta…).
///
/// Ekran povijesti u aplikaciji poznaje samo ovo sučelje. Ne zna koji moduli postoje
/// ni kako koji modul crta podatke. Zato se novi modul može dodati bez izmjena ekrana.
abstract interface class HistoryViewModule {
  /// Jedinstveni identifikator modula, npr. `list` ili `calendar`.
  String get id;

  /// Naziv koji se korisniku prikazuje pri odabiru načina prikaza.
  String get displayName;

  /// Ikona za izbornik odabira načina prikaza.
  IconData get icon;

  /// Gradi prikaz povijesti iz zajedničkih podataka.
  Widget buildView(BuildContext context, HistoryViewData data);
}

/// Podaci koje svi moduli prikaza dobivaju jednako.
class HistoryViewData {
  const HistoryViewData({
    required this.activities,
    required this.onActivitySelected,
  });

  /// Ulaz: sve evidentirane aktivnosti, poredane od najnovije prema najstarijoj.
  final List<Activity> activities;

  /// Izlaz: modul ga poziva kad korisnik odabere aktivnost.
  final ValueChanged<Activity> onActivitySelected;
}
