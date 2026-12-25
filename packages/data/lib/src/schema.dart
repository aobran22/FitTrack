/// Shema baze podataka (verzija 1) i početni katalog vježbi.
///
/// Sve aktivnosti (treninzi i trčanja) spremaju se u jednu tablicu `activities`
/// sa stupcem `type`. Stupci koji pripadaju samo jednoj vrsti (`name` za trening,
/// `distance_km` i `run_type` za trčanje) kod druge vrste ostaju prazni.
/// Za dvije vrste aktivnosti to je jednostavnije od zasebnih tablica,
/// a povijest se dohvaća jednim upitom sortiranim po datumu.
library;

const int schemaVersion = 1;

const List<String> createStatements = [
  '''
  CREATE TABLE exercises (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    description TEXT,
    is_timed INTEGER NOT NULL DEFAULT 0
  )
  ''',
  '''
  CREATE TABLE activities (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    type TEXT NOT NULL CHECK (type IN ('workout', 'run')),
    date TEXT NOT NULL,
    duration_seconds INTEGER NOT NULL,
    notes TEXT,
    name TEXT,
    distance_km REAL,
    run_type TEXT
  )
  ''',
  'CREATE INDEX idx_activities_date ON activities (date)',
  '''
  CREATE TABLE exercise_sets (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    activity_id INTEGER NOT NULL REFERENCES activities (id) ON DELETE CASCADE,
    exercise_id INTEGER NOT NULL REFERENCES exercises (id),
    position INTEGER NOT NULL,
    reps INTEGER,
    duration_seconds INTEGER
  )
  ''',
  // Tjedni plan (koristi se u epiku Planiranje treninga): jedan plan koji se
  // ponavlja svaki tjedan, weekday je 1 (ponedjeljak) do 7 (nedjelja).
  '''
  CREATE TABLE plan_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    weekday INTEGER NOT NULL CHECK (weekday BETWEEN 1 AND 7),
    activity_type TEXT NOT NULL CHECK (activity_type IN ('workout', 'run')),
    title TEXT NOT NULL,
    target_distance_km REAL
  )
  ''',
];

/// Početni katalog vježbi vlastitom težinom: (naziv, kategorija, mjeri se trajanjem).
const List<(String, String, bool)> seedExercises = [
  ('Sklekovi', 'push', false),
  ('Sklekovi na koljenima', 'push', false),
  ('Propadanja', 'push', false),
  ('Zgibovi', 'pull', false),
  ('Australski zgibovi', 'pull', false),
  ('Čučnjevi', 'legs', false),
  ('Iskoraci', 'legs', false),
  ('Bugarski čučanj', 'legs', false),
  ('Plank', 'core', true),
  ('Trbušnjaci', 'core', false),
  ('Podizanje nogu', 'core', false),
  ('Burpees', 'fullBody', false),
  ('Penjači', 'fullBody', false),
];
