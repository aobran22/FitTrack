import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'schema.dart';

/// Otvorena SQLite baza aplikacije.
///
/// Repozitoriji dobivaju ovaj objekt kroz konstruktor, pa se u testovima
/// može otvoriti baza u memoriji umjesto baze na uređaju.
class FitTrackDatabase {
  FitTrackDatabase._(this.database);

  /// Otvara bazu i, ako ne postoji, stvara tablice i puni početni katalog vježbi.
  ///
  /// [factory] i [path] postavljaju se u testovima (npr. `databaseFactoryFfi`
  /// i `inMemoryDatabasePath`). U aplikaciji se koriste zadane vrijednosti.
  static Future<FitTrackDatabase> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath =
        path ?? p.join(await dbFactory.getDatabasesPath(), 'fittrack.db');

    final database = await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _onCreate,
        // Svaka baza u memoriji (u testovima) mora biti zasebna.
        singleInstance: dbPath != inMemoryDatabasePath,
      ),
    );
    return FitTrackDatabase._(database);
  }

  final Database database;

  Future<void> close() => database.close();

  static Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();
    for (final statement in createStatements) {
      batch.execute(statement);
    }
    for (final (name, category, isTimed) in seedExercises) {
      batch.insert('exercises', {
        'name': name,
        'category': category,
        'is_timed': isTimed ? 1 : 0,
      });
    }
    await batch.commit(noResult: true);
  }
}
