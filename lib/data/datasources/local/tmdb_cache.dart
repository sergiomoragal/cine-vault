import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../../core/error/exceptions.dart';

/// Caché local de respuestas JSON (modo offline).
///
/// Almacena pares clave -> JSON en SQLite con TTL.
class TmdbCache {
  TmdbCache._internal();

  static final TmdbCache instance = TmdbCache._internal();

  Database? _db;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'tmdb_cache.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE cache(
          key TEXT PRIMARY KEY,
          payload TEXT NOT NULL,
          saved_at INTEGER NOT NULL
        )
      '''),
    );
    return _db!;
  }

  /// Lee una clave cacheada. Devuelve null si no existe o expiró.
  Future<String?> get(String key, {Duration ttl = const Duration(days: 1)}) async {
    try {
      final db = await _database;
      final rows = await db.query(
        'cache',
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      final savedAt = rows.first['saved_at'] as int;
      final age = DateTime.now().millisecondsSinceEpoch - savedAt;
      if (age > ttl.inMilliseconds) {
        await db.delete('cache', where: 'key = ?', whereArgs: [key]);
        return null;
      }
      return rows.first['payload'] as String?;
    } on Exception {
      throw const CacheException();
    }
  }

  Future<void> put(String key, String payload) async {
    try {
      final db = await _database;
      await db.insert(
        'cache',
        {
          'key': key,
          'payload': payload,
          'saved_at': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } on Exception {
      throw const CacheException();
    }
  }

  Future<void> clear() async {
    final db = await _database;
    await db.delete('cache');
  }
}
