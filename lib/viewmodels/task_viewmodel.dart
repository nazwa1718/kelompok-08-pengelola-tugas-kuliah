import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../repositories/task_repository.dart';

enum TaskFilter { all, active, completed, overdue }

class TaskViewModel extends ChangeNotifier {
  final TaskRepository _repository;

  TaskViewModel({TaskRepository? repository})
    : _repository = repository ?? TaskRepository();

  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  TaskFilter _filter = TaskFilter.all;
  int? _selectedSubjectId;

  // ---------- State ----------
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  TaskFilter get filter => _filter;
  int? get selectedSubjectId => _selectedSubjectId;

  /// Semua tugas tanpa pencarian/filter.
  List<TaskModel> get allTasks => List.unmodifiable(_tasks);

  /// Belum ada tugas sama sekali.
  bool get isEmpty => !_isLoading && _errorMessage == null && _tasks.isEmpty;

  /// Ada tugas, tetapi hasil pencarian/filter kosong.
  bool get isFilteredEmpty => !_isLoading && _tasks.isNotEmpty && tasks.isEmpty;

  // ---------- Aturan overdue ----------
  /// Terlambat = belum selesai DAN tanggal deadline sudah lewat
  /// (dibandingkan per tanggal, jadi deadline hari ini belum terlambat).
  bool isOverdue(TaskModel task) {
    if (task.isCompleted) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final deadlineDay = DateTime(
      task.deadline.year,
      task.deadline.month,
      task.deadline.day,
    );
    return deadlineDay.isBefore(today);
  }

  // ---------- Pencarian + filter ----------
  /// Daftar tugas setelah pencarian dan filter, urut deadline terdekat.
  List<TaskModel> get tasks {
    final query = _searchQuery.trim().toLowerCase();

    final result =
        _tasks.where((task) {
          if (_selectedSubjectId != null &&
              task.subjectId != _selectedSubjectId) {
            return false;
          }

          switch (_filter) {
            case TaskFilter.all:
              break;
            case TaskFilter.active:
              if (task.isCompleted) return false;
              break;
            case TaskFilter.completed:
              if (!task.isCompleted) return false;
              break;
            case TaskFilter.overdue:
              if (!isOverdue(task)) return false;
              break;
          }

          if (query.isNotEmpty) {
            final inTitle = task.title.toLowerCase().contains(query);
            final inDesc = (task.description ?? '').toLowerCase().contains(
              query,
            );
            if (!inTitle && !inDesc) return false;
          }
          return true;
        }).toList();

    result.sort((a, b) => a.deadline.compareTo(b.deadline));
    return result;
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setFilter(TaskFilter value) {
    _filter = value;
    notifyListeners();
  }

  void setSubjectFilter(int? subjectId) {
    _selectedSubjectId = subjectId;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _filter = TaskFilter.all;
    _selectedSubjectId = null;
    notifyListeners();
  }

  // ---------- Statistik Dashboard ----------
  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get activeCount => _tasks.where((t) => !t.isCompleted).length;
  int get overdueCount => _tasks.where(isOverdue).length;

  int countBySubject(int subjectId) =>
      _tasks.where((t) => t.subjectId == subjectId).length;

  /// Tugas aktif dengan deadline terdekat (untuk Dashboard).
  List<TaskModel> upcomingTasks({int limit = 5}) {
    final list =
        _tasks.where((t) => !t.isCompleted).toList()
          ..sort((a, b) => a.deadline.compareTo(b.deadline));
    return list.take(limit).toList();
  }

  // ---------- Validasi (return pesan error, atau null jika valid) ----------
  String? validateTitle(String? title) {
    final value = title?.trim() ?? '';
    if (value.isEmpty) return 'Judul tugas tidak boleh kosong';
    if (value.length < 3) return 'Judul tugas minimal 3 karakter';
    if (value.length > 100) return 'Judul tugas maksimal 100 karakter';
    return null;
  }

  String? validateDescription(String? description) {
    if ((description ?? '').length > 500) {
      return 'Deskripsi maksimal 500 karakter';
    }
    return null;
  }

  String? validateDeadline(DateTime? deadline) {
    if (deadline == null) return 'Deadline harus dipilih';
    return null;
  }

  String? validateSubject(int? subjectId) {
    if (subjectId == null || subjectId <= 0) {
      return 'Mata kuliah harus dipilih';
    }
    return null;
  }

  String? validateTask(TaskModel task) {
    return validateTitle(task.title) ??
        validateDescription(task.description) ??
        validateSubject(task.subjectId);
  }

  // ---------- Load ----------
  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _repository.getTasks();
    } catch (e) {
      _errorMessage = 'Gagal memuat tugas: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  // ---------- CRUD (return true jika berhasil) ----------
  Future<bool> addTask(TaskModel task) async {
    final error = validateTask(task);
    if (error != null) return _fail(error);
    return _run(() => _repository.insertTask(task));
  }

  Future<bool> updateTask(TaskModel task) async {
    final error = validateTask(task);
    if (error != null) return _fail(error);
    return _run(() => _repository.updateTask(task));
  }

  Future<bool> deleteTask(int id) {
    return _run(() => _repository.deleteTask(id));
  }

  /// Tandai selesai / belum selesai.
  Future<bool> toggleCompleted(TaskModel task) {
    final updated = TaskModel(
      id: task.id,
      subjectId: task.subjectId,
      title: task.title,
      description: task.description,
      deadline: task.deadline,
      isCompleted: !task.isCompleted,
    );
    return _run(() => _repository.updateTask(updated));
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ---------- Helper ----------
  bool _fail(String message) {
    _errorMessage = message;
    notifyListeners();
    return false;
  }

  Future<bool> _run(Future<void> Function() action) async {
    _errorMessage = null;
    try {
      await action();
      await loadTasks();
      return true;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
      notifyListeners();
      return false;
    }
  }
}
