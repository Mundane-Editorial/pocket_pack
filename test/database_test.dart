import 'package:pocket_pack/game/engine/session.dart';

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pack/data/database/app_database.dart';
import 'package:pocket_pack/data/repositories/library.dart';
import 'package:pocket_pack/models/level.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  final factory = databaseFactoryFfi;
  test('Initial wallet, real asset and database constraints', () async {
    final db = await openPocketDatabase(factory, path: inMemoryDatabasePath);
    addTearDown(db.close);
    final library = LocalLibrary(db, rootBundle);
    expect(await library.coins(), 100);
    final level = await library.firstLevel();
    expect((level.rows, level.columns), (6, 6));
    expect(level.blocked, {(0, 5), (1, 5)});
    final game = Session(level);
    for (final _ in weekend) {
      game.place(game.hint()!);
    }
    await library.saves.write(game);
    final restored = Session.restore(
      level,
      (await library.saves.load(level.id))!,
    );
    expect(restored.board, game.board);
    expect((await db.query("level_progress")).single["stars"], 1);
    expect(await library.coins(), 100);
    await expectLater(
      db.insert('level_progress', {
        'player_id': 2,
        'level_id': 'x',
        'status': 'new',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });
  test('Upgrade profile without resetting balance', () async {
    final dir = await Directory.systemTemp.createTemp('pocket_test');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/profile.db';
    final old = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE player_profile(player_id INTEGER PRIMARY KEY, coins INTEGER, total_xp INTEGER, created_at TEXT)',
          );
          await db.execute(
            "INSERT INTO player_profile VALUES(1,42,0,'2026-12-18')",
          );
        },
      ),
    );
    await old.close();
    final db = await openPocketDatabase(factory, path: path);
    addTearDown(db.close);
    expect(await LocalLibrary(db, rootBundle).coins(), 42);
    expect(await db.query('level_progress'), isEmpty);
  });
  test('Reject invalid coordinates and unknown level versions', () {
    for (final source in [
      '{"schemaVersion":2}',
      '{"schemaVersion":1,"id":"a","title":"b","board":{"rows":1,"columns":1,"blockedCells":[[0,1]]}}',
    ]) {
      expect(() => Level.parse(source), throwsFormatException);
    }
  });
}
