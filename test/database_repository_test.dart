import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../lib/database/database_helper.dart';
import '../lib/models/subject.dart';
import '../lib/models/task.dart';
import '../lib/repositories/subject_repository.dart';
import '../lib/repositories/task_repository.dart';

void main() {
  late Directory temporaryDirectory;
  late DatabaseHelper databaseHelper;
  late SubjectRepository subjectRepository;
  late TaskRepository taskRepository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'study_task_test_',
    );

    final databasePath = join(temporaryDirectory.path, 'study_task_test.db');

    databaseHelper = DatabaseHelper.forTesting(databasePath);

    subjectRepository = SubjectRepository(databaseHelper: databaseHelper);

    taskRepository = TaskRepository(databaseHelper: databaseHelper);
  });

  tearDown(() async {
    await databaseHelper.closeForTesting();
    await temporaryDirectory.delete(recursive: true);
  });

  test('CRUD mata kuliah berhasil', () async {
    // CREATE
    final subjectId = await subjectRepository.insertSubject(
      SubjectModel(name: 'Pemrograman Mobile', lecturer: 'Pak Budi'),
    );

    expect(subjectId, greaterThan(0));

    // READ
    var subjects = await subjectRepository.getSubjects();

    expect(subjects.length, 1);
    expect(subjects.first.name, 'Pemrograman Mobile');

    // UPDATE
    await subjectRepository.updateSubject(
      SubjectModel(
        id: subjectId,
        name: 'Pemrograman Flutter',
        lecturer: 'Pak Budi',
      ),
    );

    final updatedSubject = await subjectRepository.getSubjectById(subjectId);

    expect(updatedSubject?.name, 'Pemrograman Flutter');

    // DELETE
    await subjectRepository.deleteSubject(subjectId);

    subjects = await subjectRepository.getSubjects();

    expect(subjects, isEmpty);
  });

  test('Tugas tersimpan dan terhubung dengan mata kuliah', () async {
    final subjectId = await subjectRepository.insertSubject(
      SubjectModel(name: 'Basis Data', lecturer: 'Bu Siti'),
    );

    final taskId = await taskRepository.insertTask(
      TaskModel(
        subjectId: subjectId,
        title: 'Mengerjakan laporan',
        description: 'Laporan praktikum SQLite',
        deadline: DateTime(2026, 12, 20),
      ),
    );

    expect(taskId, greaterThan(0));

    final tasks = await taskRepository.getTasksBySubject(subjectId);

    expect(tasks.length, 1);
    expect(tasks.first.title, 'Mengerjakan laporan');
    expect(tasks.first.subjectId, subjectId);
    expect(tasks.first.isCompleted, false);
  });

  test('Database menolak tugas dengan mata kuliah yang tidak ada', () async {
    expect(
      () => taskRepository.insertTask(
        TaskModel(
          subjectId: 9999,
          title: 'Tugas tanpa mata kuliah',
          deadline: DateTime(2026, 12, 20),
        ),
      ),
      throwsA(isA<DatabaseException>()),
    );
  });
}
