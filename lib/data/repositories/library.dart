import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../../models/level.dart';

abstract interface class Library {
  Future<Level> firstLevel();
  Future<int> coins();
}

class LocalLibrary implements Library {
  final Database db;
  final AssetBundle assets;
  LocalLibrary(this.db, this.assets);
  @override
  Future<Level> firstLevel() async =>
      Level.parse(await assets.loadString('assets/levels/travel_001.json'));
  @override
  Future<int> coins() async =>
      (await db.query(
            'player_profile',
            columns: ['coins'],
            where: 'player_id = ?',
            whereArgs: [1],
          )).single['coins']
          as int;
}
