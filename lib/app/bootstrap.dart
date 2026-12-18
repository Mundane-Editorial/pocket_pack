import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../data/database/app_database.dart';
import '../data/repositories/library.dart';
import '../models/level.dart';
import '../services/services.dart';

final settingsProvider = Provider<Settings>((ref) => LocalSettings());
final libraryProvider = FutureProvider<Library>((ref) async {
  final db = await openPocketDatabase(databaseFactory);
  if (!ref.mounted) {
    await db.close();
    throw StateError('Startup cancelled');
  }
  ref.onDispose(db.close);
  return LocalLibrary(db, rootBundle);
});
typedef HomeData = ({Level level, int coins, bool sound});
final startupProvider = FutureProvider<HomeData>((ref) async {
  final settings = ref.watch(settingsProvider);
  final library = await ref.watch(libraryProvider.future);
  return (
    level: await library.firstLevel(),
    coins: await library.coins(),
    sound: await settings.soundEnabled(),
  );
});
