import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/subject.dart';

class SubjectRepository {
  final DatabaseHelper _databaseHelper;

  SubjectRepository({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  // 1. Menambahkan mata kuliah
  Future<int> insertSubject(SubjectModel subject) async {
    final db = await _databaseHelper.database;

    return await db.insert(
      'subjects',
      subject.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // 2. Mengambil semua mata kuliah
  Future<List<SubjectModel>> getSubjects() async {
    final db = await _databaseHelper.database;

    final result = await db.query('subjects', orderBy: 'name ASC');

    return result.map((map) => SubjectModel.fromMap(map)).toList();
  }

  // 3. Mengambil mata kuliah berdasarkan ID
  Future<SubjectModel?> getSubjectById(int id) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'subjects',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return SubjectModel.fromMap(result.first);
  }

  // 4. Mengubah data mata kuliah
  Future<int> updateSubject(SubjectModel subject) async {
    final db = await _databaseHelper.database;

    if (subject.id == null) {
      throw ArgumentError('ID mata kuliah tidak boleh kosong.');
    }

    return await db.update(
      'subjects',
      subject.toMap(),
      where: 'id = ?',
      whereArgs: [subject.id],
    );
  }

  // 5. Menghapus mata kuliah
  Future<int> deleteSubject(int id) async {
    final db = await _databaseHelper.database;

    return await db.delete('subjects', where: 'id = ?', whereArgs: [id]);
  }
}
