import 'package:flutter_test/flutter_test.dart';

import '../lib/models/subject.dart';
import '../lib/models/task.dart';
import '../lib/repositories/subject_repository.dart';
import '../lib/repositories/task_repository.dart';
import '../lib/viewmodels/subject_viewmodel.dart';
import '../lib/viewmodels/task_viewmodel.dart';

/// Repository palsu (in-memory) agar test tidak membutuhkan database asli.
class FakeTaskRepository extends Fake implements TaskRepository {
  final List<TaskModel> data = [];
  int _nextId = 1;

  @override
  Future<List<TaskModel>> getTasks() async => List.of(data);

  @override
  Future<int> insertTask(TaskModel task) async {
    final id = _nextId++;
    data.add(TaskModel(
      id: id,
      subjectId: task.subjectId,
      title: task.title,
      description: task.description,
      deadline: task.deadline,
      isCompleted: task.isCompleted,
    ));
    return id;
  }

  @override
  Future<int> updateTask(TaskModel task) async {
    final i = data.indexWhere((t) => t.id == task.id);
    if (i != -1) data[i] = task;
    return 1;
  }

  @override
  Future<int> deleteTask(int id) async {
    data.removeWhere((t) => t.id == id);
    return 1;
  }
}

class FakeSubjectRepository extends Fake implements SubjectRepository {
  final List<SubjectModel> data = [];
  int _nextId = 1;

  @override
  Future<List<SubjectModel>> getSubjects() async => List.of(data);

  @override
  Future<int> insertSubject(SubjectModel subject) async {
    final id = _nextId++;
    data.add(SubjectModel(
        id: id, name: subject.name, lecturer: subject.lecturer));
    return id;
  }
}

TaskModel makeTask({
  int? id,
  String title = 'Tugas Interoperabilitas',
  DateTime? deadline,
  bool isCompleted = false,
  int subjectId = 1,
}) {
  return TaskModel(
    id: id,
    subjectId: subjectId,
    title: title,
    deadline: deadline ?? DateTime.now().add(const Duration(days: 3)),
    isCompleted: isCompleted,
  );
}

void main() {
  group('TaskViewModel', () {
    late FakeTaskRepository repo;
    late TaskViewModel vm;

    setUp(() {
      repo = FakeTaskRepository();
      vm = TaskViewModel(repository: repo);
    });

    test('kondisi data kosong setelah load', () async {
      await vm.loadTasks();
      expect(vm.isEmpty, true);
    });

    test('addTask berhasil jika data valid', () async {
      final ok = await vm.addTask(makeTask());
      expect(ok, true);
      expect(vm.totalCount, 1);
    });

    test('addTask gagal jika judul kosong', () async {
      final ok = await vm.addTask(makeTask(title: ''));
      expect(ok, false);
      expect(vm.errorMessage, isNotNull);
      expect(vm.totalCount, 0);
    });

    test('addTask gagal jika mata kuliah belum dipilih', () async {
      final ok = await vm.addTask(makeTask(subjectId: 0));
      expect(ok, false);
    });

    test('tugas lewat deadline dan belum selesai = overdue', () async {
      final late = makeTask(
        deadline: DateTime.now().subtract(const Duration(days: 2)),
      );
      final lateDone = makeTask(
        deadline: DateTime.now().subtract(const Duration(days: 2)),
        isCompleted: true,
      );
      final today = makeTask(deadline: DateTime.now());

      expect(vm.isOverdue(late), true);
      expect(vm.isOverdue(lateDone), false);
      expect(vm.isOverdue(today), false);
    });

    test('pencarian berdasarkan judul', () async {
      await vm.addTask(makeTask(title: 'Laporan REST API'));
      await vm.addTask(makeTask(title: 'Makalah JSON'));

      vm.setSearchQuery('rest');
      expect(vm.tasks.length, 1);
      expect(vm.tasks.first.title, 'Laporan REST API');
    });

    test('filter selesai hanya menampilkan tugas selesai', () async {
      await vm.addTask(makeTask(title: 'Tugas A', isCompleted: true));
      await vm.addTask(makeTask(title: 'Tugas B'));

      vm.setFilter(TaskFilter.completed);
      expect(vm.tasks.length, 1);
      expect(vm.tasks.first.isCompleted, true);
    });

    test('toggleCompleted mengubah status tugas', () async {
      await vm.addTask(makeTask());
      await vm.toggleCompleted(vm.allTasks.first);
      expect(vm.completedCount, 1);
    });

    test('deleteTask menghapus data', () async {
      await vm.addTask(makeTask());
      await vm.deleteTask(vm.allTasks.first.id!);
      expect(vm.totalCount, 0);
    });
  });

  group('SubjectViewModel', () {
    late FakeSubjectRepository repo;
    late SubjectViewModel vm;

    setUp(() {
      repo = FakeSubjectRepository();
      vm = SubjectViewModel(repository: repo);
    });

    test('addSubject berhasil jika valid', () async {
      final ok = await vm.addSubject(
          SubjectModel(name: 'Interoperabilitas', lecturer: 'Pak Budi'));
      expect(ok, true);
      expect(vm.totalSubjects, 1);
    });

    test('addSubject gagal jika nama kosong', () async {
      final ok = await vm.addSubject(
          SubjectModel(name: '', lecturer: 'Pak Budi'));
      expect(ok, false);
      expect(vm.errorMessage, isNotNull);
    });

    test('addSubject gagal jika nama duplikat', () async {
      await vm.addSubject(
          SubjectModel(name: 'Interoperabilitas', lecturer: 'Pak Budi'));
      final ok = await vm.addSubject(
          SubjectModel(name: 'interoperabilitas', lecturer: 'Bu Sari'));
      expect(ok, false);
      expect(vm.totalSubjects, 1);
    });
  });
}