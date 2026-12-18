import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

// Append in version order. sqflite wraps upgrades in a transaction.
final _migrations = <Future<void> Function(Database)>[
  (db) async {
    await db.execute('''CREATE TABLE player_profile(
 player_id INTEGER PRIMARY KEY, coins INTEGER NOT NULL CHECK(coins >= 0),
 total_xp INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL)''');
    await db.insert('player_profile', {
      'player_id': 1,
      'coins': 100,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  },
  (db) => db.execute('''CREATE TABLE level_progress(
 player_id INTEGER NOT NULL REFERENCES player_profile(player_id),
 level_id TEXT NOT NULL, stars INTEGER NOT NULL DEFAULT 0 CHECK(stars BETWEEN 0 AND 3),
 attempts INTEGER NOT NULL DEFAULT 0, best_time_ms INTEGER, status TEXT NOT NULL,
 PRIMARY KEY(player_id,level_id))'''),
  (db) => db.execute(
    "CREATE TABLE active_session(level_id TEXT PRIMARY KEY, snapshot TEXT NOT NULL)",
  ),
];

Future<Database> openPocketDatabase(
  DatabaseFactory factory, {
  String? path,
}) async {
  Future<void> migrate(Database db, int old, int target) async {
    for (var i = old; i < target; i++) {
      await _migrations[i](db);
    }
  }

  return factory.openDatabase(
    path ?? p.join(await factory.getDatabasesPath(), 'pocket_pack.db'),
    options: OpenDatabaseOptions(
      version: _migrations.length,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, v) => migrate(db, 0, v),
      onUpgrade: migrate,
      onDowngrade: (db, old, target) async =>
          throw StateError('Newer Pocket Pack database'),
    ),
  );
}
