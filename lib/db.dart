import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'models.dart';

/// Local SQLite database. Everything stays on the phone (no internet needed).
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'dengueguard.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        final flagCols = allDefs.map((d) => '${d.key} INTEGER NOT NULL DEFAULT 0').join(', ');
        await db.execute('''
          CREATE TABLE daily_logs(
            date TEXT PRIMARY KEY,
            temperature REAL NOT NULL,
            $flagCols,
            note TEXT NOT NULL DEFAULT ''
          )''');
        await db.execute('''
          CREATE TABLE checklist(
            week TEXT NOT NULL,
            item INTEGER NOT NULL,
            done INTEGER NOT NULL DEFAULT 0,
            PRIMARY KEY (week, item)
          )''');
        await db.execute('CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)');
      },
    );
  }

  // ---- Daily logs ----

  Future<void> upsertLog(DailyLog log) async {
    final db = await _database;
    await db.insert('daily_logs', log.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<DailyLog?> getLog(String date) async {
    final db = await _database;
    final rows = await db.query('daily_logs', where: 'date = ?', whereArgs: [date], limit: 1);
    return rows.isEmpty ? null : DailyLog.fromMap(rows.first);
  }

  /// Newest first.
  Future<List<DailyLog>> getLogs() async {
    final db = await _database;
    final rows = await db.query('daily_logs', orderBy: 'date DESC');
    return rows.map(DailyLog.fromMap).toList();
  }

  Future<void> deleteLog(String date) async {
    final db = await _database;
    await db.delete('daily_logs', where: 'date = ?', whereArgs: [date]);
  }

  // ---- Weekly checklist ----

  Future<Set<int>> doneItems(String week) async {
    final db = await _database;
    final rows = await db.query('checklist', where: 'week = ? AND done = 1', whereArgs: [week]);
    return rows.map((r) => r['item'] as int).toSet();
  }

  Future<void> setItem(String week, int item, bool done) async {
    final db = await _database;
    await db.insert(
      'checklist',
      {'week': week, 'item': item, 'done': done ? 1 : 0},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---- Settings ----

  Future<String?> getSetting(String key) async {
    final db = await _database;
    final rows = await db.query('settings', where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await _database;
    await db.insert('settings', {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
