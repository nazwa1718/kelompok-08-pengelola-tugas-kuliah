import 'package:flutter/foundation.dart';

import '../models/subject.dart';
import '../repositories/subject_repository.dart';

class SubjectViewModel extends ChangeNotifier {
  final SubjectRepository _repository;

  SubjectViewModel({SubjectRepository? repository})
    : _repository = repository ?? SubjectRepository();

  List<SubjectModel> _subjects = [];
  bool _isLoading = false;
  String? _errorMessage;

  // ---------- State ----------
  List<SubjectModel> get subjects => List.unmodifiable(_subjects);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalSubjects => _subjects.length;

  /// Belum ada data mata kuliah sama sekali.
  bool get isEmpty => !_isLoading && _errorMessage == null && _subjects.isEmpty;

  SubjectModel? getById(int? id) {
    if (id == null) return null;
    for (final s in _subjects) {
      if (s.id == id) return s;
    }
    return null;
  }

  // ---------- Validasi (return pesan error, atau null jika valid) ----------
  String? validateName(String? name, {int? ignoreId}) {
    final value = name?.trim() ?? '';
    if (value.isEmpty) return 'Nama mata kuliah tidak boleh kosong';
    if (value.length < 3) return 'Nama mata kuliah minimal 3 karakter';
    if (value.length > 100) return 'Nama mata kuliah maksimal 100 karakter';

    final duplicate = _subjects.any(
      (s) => s.name.toLowerCase() == value.toLowerCase() && s.id != ignoreId,
    );
    if (duplicate) return 'Mata kuliah sudah ada';
    return null;
  }

  String? validateLecturer(String? lecturer) {
    final value = lecturer?.trim() ?? '';
    if (value.isEmpty) return 'Nama dosen tidak boleh kosong';
    if (value.length < 3) return 'Nama dosen minimal 3 karakter';
    if (value.length > 100) return 'Nama dosen maksimal 100 karakter';
    return null;
  }

  String? validateSubject(SubjectModel subject) {
    return validateName(subject.name, ignoreId: subject.id) ??
        validateLecturer(subject.lecturer);
  }

  // ---------- Load ----------
  Future<void> loadSubjects() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _subjects = await _repository.getSubjects();
    } catch (e) {
      _errorMessage = 'Gagal memuat mata kuliah: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  // ---------- CRUD (return true jika berhasil) ----------
  Future<bool> addSubject(SubjectModel subject) async {
    final error = validateSubject(subject);
    if (error != null) return _fail(error);
    return _run(() => _repository.insertSubject(subject));
  }

  Future<bool> updateSubject(SubjectModel subject) async {
    final error = validateSubject(subject);
    if (error != null) return _fail(error);
    return _run(() => _repository.updateSubject(subject));
  }

  /// Foreign key memakai ON DELETE RESTRICT, jadi mata kuliah yang masih
  /// punya tugas tidak bisa dihapus dan akan mengembalikan pesan error.
  Future<bool> deleteSubject(int id) async {
    return _run(() => _repository.deleteSubject(id), isDelete: true);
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

  Future<bool> _run(
    Future<void> Function() action, {
    bool isDelete = false,
  }) async {
    _errorMessage = null;
    try {
      await action();
      await loadSubjects();
      return true;
    } catch (e) {
      if (isDelete && e.toString().toUpperCase().contains('FOREIGN KEY')) {
        _errorMessage =
            'Mata kuliah tidak bisa dihapus karena masih memiliki tugas. '
            'Hapus tugasnya terlebih dahulu.';
      } else {
        _errorMessage = 'Terjadi kesalahan: $e';
      }
      notifyListeners();
      return false;
    }
  }
}
