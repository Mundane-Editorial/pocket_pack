import 'package:sqflite/sqflite.dart';

import '../../game/engine/session.dart';

abstract interface class Saves {
  Future<String?> load(String id);
  Future<void> write(Session session);
}

class SqlSaves implements Saves {
  final Database db;
  SqlSaves(this.db);
  @override
  Future<String?> load(String id) async {
    final rows = await db.query(
      'active_session',
      where: 'level_id=?',
      whereArgs: [id],
    );
    return rows.firstOrNull?['snapshot'] as String?;
  }

  @override
  Future<void> write(Session session) {
    final snapshot = session.encode(), id = session.level.id;
    final stars = session.stars, time = session.elapsed;
    return db.transaction((txn) async {
      await txn.insert('active_session', {
        'level_id': id,
        'snapshot': snapshot,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      if (stars > 0) {
        await txn.rawInsert(
          '''INSERT INTO level_progress(player_id,level_id,stars,best_time_ms,status)
 VALUES(1,?,?,?,'completed') ON CONFLICT(player_id,level_id) DO UPDATE SET
 stars=max(stars,excluded.stars),best_time_ms=min(coalesce(best_time_ms,excluded.best_time_ms),excluded.best_time_ms),status='completed' ''',
          [id, stars, time],
        );
      }
    });
  }
}
