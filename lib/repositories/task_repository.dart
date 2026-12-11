import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/task.dart';

class TaskRepository {
  final DatabaseHelper _databaseHelper;

  TaskRepository({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  // 1. Menambahkan tugas
  Future<int> insertTask(TaskModel task) async {
    final db = await _databaseHelper.database;

    return await db.insert(
      'tasks',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // 2. Mengambil semua tugas
  Future<List<TaskModel>> getTasks() async {
    final db = await _databaseHelper.database;

    final result = await db.query('tasks', orderBy: 'deadline ASC');

    return result.map((map) => TaskModel.fromMap(map)).toList();
  }

  // 3. Mengambil tugas berdasarkan ID
  Future<TaskModel?> getTaskById(int id) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return TaskModel.fromMap(result.first);
  }

  // 4. Mengambil tugas berdasarkan mata kuliah
  Future<List<TaskModel>> getTasksBySubject(int subjectId) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'tasks',
      where: 'subject_id = ?',
      whereArgs: [subjectId],
      orderBy: 'deadline ASC',
    );

    return result.map((map) => TaskModel.fromMap(map)).toList();
  }

  // 5. Mengambil tugas berdasarkan status
  Future<List<TaskModel>> getTasksByStatus(bool isCompleted) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'tasks',
      where: 'status = ?',
      whereArgs: [isCompleted ? 1 : 0],
      orderBy: 'deadline ASC',
    );

    return result.map((map) => TaskModel.fromMap(map)).toList();
  }

  // 6. Mencari tugas berdasarkan judul
  Future<List<TaskModel>> searchTasks(String keyword) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'tasks',
      where: 'title LIKE ?',
      whereArgs: ['%$keyword%'],
      orderBy: 'deadline ASC',
    );

    return result.map((map) => TaskModel.fromMap(map)).toList();
  }

  // 7. Mengubah data tugas
  Future<int> updateTask(TaskModel task) async {
    final db = await _databaseHelper.database;

    if (task.id == null) {
      throw ArgumentError('ID tugas tidak boleh kosong.');
    }

    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // 8. Menghapus tugas
  Future<int> deleteTask(int id) async {
    final db = await _databaseHelper.database;

    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}
