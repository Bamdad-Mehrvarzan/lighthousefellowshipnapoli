import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../network/json_types.dart';

final class UserSermonNoteDraft {
  const UserSermonNoteDraft({
    required this.templateUuid,
    required this.filledBlanks,
    required this.personalNotes,
    required this.updatedAt,
  });

  final String templateUuid;
  final Map<String, String> filledBlanks;
  final String personalNotes;
  final DateTime updatedAt;
}

final class LocalDatabase {
  Database? _db;

  static const _dbName = 'lighthouse_napoli.db';
  static const _dbVersion = 1;
  static const _notesTable = 'user_sermon_notes';
  static const _cacheTable = 'api_cache';

  Future<Database> _open() async {
    if (_db != null) return _db!;

    final databasesPath = await getDatabasesPath();
    final path = p.join(databasesPath, _dbName);

    _db = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_notesTable (
            template_uuid TEXT PRIMARY KEY,
            blanks_json TEXT NOT NULL,
            personal_notes TEXT NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE $_cacheTable (
            cache_key TEXT PRIMARY KEY,
            payload_json TEXT NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  Future<UserSermonNoteDraft?> getSermonNoteDraft(String templateUuid) async {
    final db = await _open();
    final rows = await db.query(
      _notesTable,
      where: 'template_uuid = ?',
      whereArgs: [templateUuid],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final row = rows.first;
    final rawMap = jsonDecode(row['blanks_json']! as String) as JsonMap;
    final blanks = <String, String>{
      for (final entry in rawMap.entries) entry.key: entry.value.toString(),
    };

    return UserSermonNoteDraft(
      templateUuid: row['template_uuid']! as String,
      filledBlanks: blanks,
      personalNotes: row['personal_notes']! as String,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at']! as int),
    );
  }

  Future<void> saveSermonNoteDraft({
    required String templateUuid,
    required Map<String, String> filledBlanks,
    required String personalNotes,
  }) async {
    final db = await _open();
    await db.insert(
      _notesTable,
      {
        'template_uuid': templateUuid,
        'blanks_json': jsonEncode(filledBlanks),
        'personal_notes': personalNotes,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> putCache(String key, JsonMap payload) async {
    final db = await _open();
    await db.insert(
      _cacheTable,
      {
        'cache_key': key,
        'payload_json': jsonEncode(payload),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<JsonMap?> getCache(String key) async {
    final db = await _open();
    final rows = await db.query(
      _cacheTable,
      where: 'cache_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    try {
      return jsonDecode(rows.first['payload_json']! as String) as JsonMap;
    } catch (_) {
      return null;
    }
  }
}