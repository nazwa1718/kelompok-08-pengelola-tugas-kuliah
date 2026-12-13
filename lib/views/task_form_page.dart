import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/subject_viewmodel.dart';
import '../theme/app_colors.dart';

class TaskFormPage extends StatefulWidget {
  final TaskModel? task;

  const TaskFormPage({super.key, this.task});

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  int? _selectedSubjectId;
  DateTime? _selectedDeadline;
  bool _isSaving = false;

  bool get isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.task?.title ?? '');

    _descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );

    _selectedSubjectId = widget.task?.subjectId;
    _selectedDeadline = widget.task?.deadline;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Pilih Deadline Tugas',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null && mounted) {
      setState(() {
        _selectedDeadline = selected;
      });
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih deadline tugas.')),
      );
      return;
    }

    if (_selectedSubjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih mata kuliah.')),
      );
      return;
    }

    final taskVM = context.read<TaskViewModel>();

    final task = TaskModel(
      id: widget.task?.id,
      subjectId: _selectedSubjectId!,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      deadline: _selectedDeadline!,
      isCompleted: widget.task?.isCompleted ?? false,
    );

    setState(() {
      _isSaving = true;
    });

    final success = isEditing
        ? await taskVM.updateTask(task)
        : await taskVM.addTask(task);

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Tugas berhasil diperbarui.'
                : 'Tugas berhasil ditambahkan.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(taskVM.errorMessage ?? 'Gagal menyimpan tugas.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final subjectVM = context.watch<SubjectViewModel>();
    final subjects = subjectVM.subjects;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Tugas' : 'Tambah Tugas'),
        backgroundColor: AppColors.background,
      ),
      body: SafeArea(
        child: subjectVM.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : subjectVM.errorMessage != null
            ? Center(child: Text(subjectVM.errorMessage!))
            : subjects.isEmpty
            ? _noSubjectView()
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.edit_note_rounded,
                              color: Color(0xFFE8C49F),
                              size: 32,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Rencanakan Tugasmu',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Catat detail tugas agar tidak ada\npekerjaan kuliah yang terlewat.',
                              style: TextStyle(
                                color: Color(0xFFE4EBE3),
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'Informasi Tugas',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        'Lengkapi informasi tugas di bawah ini.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 20),

                      _fieldLabel('Judul Tugas'),

                      const SizedBox(height: 8),

                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          hintText: 'Masukkan nama tugas',
                          prefixIcon: Icon(Icons.assignment_outlined),
                        ),
                        validator: (value) =>
                            context.read<TaskViewModel>().validateTitle(value),
                      ),

                      const SizedBox(height: 20),

                      _fieldLabel('Mata Kuliah'),

                      const SizedBox(height: 8),

                      DropdownButtonFormField<int>(
                        initialValue:
                            subjects.any((s) => s.id == _selectedSubjectId)
                            ? _selectedSubjectId
                            : null,
                        decoration: const InputDecoration(
                          hintText: 'Pilih mata kuliah',
                          prefixIcon: Icon(Icons.menu_book_rounded),
                        ),
                        items: subjects.map((subject) {
                          return DropdownMenuItem<int>(
                            value: subject.id,
                            child: Text(subject.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedSubjectId = value;
                          });
                        },
                        validator: (value) => context
                            .read<TaskViewModel>()
                            .validateSubject(value),
                      ),

                      const SizedBox(height: 20),

                      _fieldLabel('Deskripsi'),

                      const SizedBox(height: 8),

                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        maxLength: 500,
                        decoration: const InputDecoration(
                          hintText: 'Tuliskan detail tugas (opsional)',
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(bottom: 65),
                            child: Icon(Icons.notes_rounded),
                          ),
                          alignLabelWithHint: true,
                        ),
                        validator: (value) => context
                            .read<TaskViewModel>()
                            .validateDescription(value),
                      ),

                      const SizedBox(height: 15),

                      _fieldLabel('Deadline Tugas'),

                      const SizedBox(height: 8),

                      InkWell(
                        onTap: _pickDeadline,
                        borderRadius: BorderRadius.circular(15),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(17),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.softOrange,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.calendar_month_rounded,
                                  color: AppColors.accent,
                                ),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Tanggal Pengumpulan',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _selectedDeadline == null
                                          ? 'Pilih tanggal deadline'
                                          : DateFormat(
                                              'EEEE, dd MMMM yyyy',
                                              'id_ID',
                                            ).format(_selectedDeadline!),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 15,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (_selectedDeadline == null)
                        const Padding(
                          padding: EdgeInsets.only(top: 7, left: 10),
                          child: Text(
                            'Deadline harus dipilih.',
                            style: TextStyle(
                              color: AppColors.danger,
                              fontSize: 11,
                            ),
                          ),
                        ),

                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: _isSaving ? null : _saveTask,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_rounded),
                          label: Text(
                            _isSaving
                                ? 'Menyimpan...'
                                : isEditing
                                ? 'Simpan Perubahan'
                                : 'Simpan Tugas',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _noSubjectView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                color: AppColors.softGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                size: 42,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Belum Ada Mata Kuliah',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tambahkan mata kuliah terlebih dahulu '
              'sebelum membuat tugas.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 15),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }
}
