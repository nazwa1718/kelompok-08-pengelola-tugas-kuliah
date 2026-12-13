import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/subject_viewmodel.dart';

class TaskFormPage extends StatefulWidget {
  final TaskModel? task;

  const TaskFormPage({super.key, this.task});

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  static const Color primaryColor = Color(0xFF8064D8);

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
    );

    if (selected != null) {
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

    final taskVM = context.read<TaskViewModel>();

    final task = TaskModel(
      id: widget.task?.id,
      subjectId: _selectedSubjectId!,
      title: _titleController.text.trim(),
      description:
          _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
      deadline: _selectedDeadline!,
      isCompleted: widget.task?.isCompleted ?? false,
    );

    setState(() {
      _isSaving = true;
    });

    final success =
        isEditing ? await taskVM.updateTask(task) : await taskVM.addTask(task);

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
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Tugas' : 'Tambah Tugas',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF29243A),
        elevation: 0,
      ),
      body: SafeArea(
        child:
            subjectVM.isLoading
                ? const Center(child: CircularProgressIndicator())
                : subjectVM.errorMessage != null
                ? Center(child: Text(subjectVM.errorMessage!))
                : subjects.isEmpty
                ? _noSubjectView()
                : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi Tugas',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextFormField(
                          controller: _titleController,
                          decoration: _inputDecoration(
                            'Judul Tugas',
                            'Masukkan nama tugas',
                            Icons.assignment_outlined,
                          ),
                          validator:
                              (value) => context
                                  .read<TaskViewModel>()
                                  .validateTitle(value),
                        ),

                        const SizedBox(height: 18),

                        DropdownButtonFormField<int>(
                          initialValue:
                              subjects.any((s) => s.id == _selectedSubjectId)
                                  ? _selectedSubjectId
                                  : null,
                          decoration: _inputDecoration(
                            'Mata Kuliah',
                            'Pilih mata kuliah',
                            Icons.book_outlined,
                          ),
                          items:
                              subjects.map((subject) {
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
                          validator:
                              (value) => context
                                  .read<TaskViewModel>()
                                  .validateSubject(value),
                        ),

                        const SizedBox(height: 18),

                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          maxLength: 500,
                          decoration: _inputDecoration(
                            'Deskripsi',
                            'Masukkan deskripsi tugas (opsional)',
                            Icons.description_outlined,
                          ),
                          validator:
                              (value) => context
                                  .read<TaskViewModel>()
                                  .validateDescription(value),
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          'Deadline Tugas',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),

                        const SizedBox(height: 8),

                        InkWell(
                          onTap: _pickDeadline,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_month_outlined,
                                  color: primaryColor,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _selectedDeadline == null
                                        ? 'Pilih tanggal deadline'
                                        : DateFormat(
                                          'dd/MM/yyyy',
                                        ).format(_selectedDeadline!),
                                  ),
                                ),
                                const Icon(Icons.arrow_drop_down),
                              ],
                            ),
                          ),
                        ),

                        if (_selectedDeadline == null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6, left: 12),
                            child: Text(
                              'Deadline harus dipilih.',
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontSize: 12,
                              ),
                            ),
                          ),

                        const SizedBox(height: 30),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed:
                                _isSaving || subjectVM.isLoading
                                    ? null
                                    : _saveTask,
                            icon: const Icon(Icons.save_outlined),
                            label: Text(
                              _isSaving
                                  ? 'Menyimpan...'
                                  : isEditing
                                  ? 'Simpan Perubahan'
                                  : 'Simpan Tugas',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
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

  InputDecoration _inputDecoration(String label, String hint, IconData icon) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _noSubjectView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book_outlined, size: 60, color: Colors.grey),
            const SizedBox(height: 15),
            const Text(
              'Belum Ada Mata Kuliah',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tambahkan mata kuliah terlebih dahulu '
              'sebelum membuat tugas.',
              textAlign: TextAlign.center,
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
