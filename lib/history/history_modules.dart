import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:history_list/history_list.dart';

/// JEDINO mjesto u aplikaciji gdje se navode moduli prikaza povijesti (composition root).
///
/// Novi modul se dodaje ovako:
///   1. napravi paket u `packages/` koji implementira [HistoryViewModule] iz `core`,
///   2. dodaj ga kao ovisnost u `pubspec.yaml` aplikacije,
///   3. dodaj jedan redak u listu ispod.
/// Ekran povijesti i izbornik za odabir prikaza ostaju nepromijenjeni.
final historyModulesProvider = Provider<List<HistoryViewModule>>(
  (ref) => const [
    ListHistoryModule(),
    // CalendarHistoryModule(),  // packages/history_calendar
    // TimelineHistoryModule(),  // ideja za treći modul: vremenska crta
  ],
);
