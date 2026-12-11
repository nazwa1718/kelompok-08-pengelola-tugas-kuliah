import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  final String? _customPath;
  Database? _testingDatabase;

  DatabaseHelper._init() : _customPath = null;

  // Constructor khusus untuk pengujian otomatis.
  DatabaseHelper.forTesting(String path) : _customPath = path;

  Future<Database> get database async {
    if (_customPath != null) {
      if (_testingDatabase != null) return _testingDatabase!;
      _testingDatabase = await _initDB('study_task_test.db');
      return _testingDatabase!;
    }

    if (_database != null) return _database!;
    _database = await _initDB('study_task.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = _customPath ?? join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE subjects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        lecturer TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        deadline TEXT NOT NULL,
        status INTEGER NOT NULL DEFAULT 0
          CHECK(status IN (0, 1)),
        FOREIGN KEY (subject_id)
          REFERENCES subjects(id)
          ON DELETE RESTRICT
          ON UPDATE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_tasks_subject
      ON tasks(subject_id)
    ''');
  }

  // Menutup database khusus pengujian.
  Future<void> closeForTesting() async {
    await _testingDatabase?.close();
    _testingDatabase = null;
  }
}
