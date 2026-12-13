import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../viewmodels/subject_viewmodel.dart';
import '../theme/app_colors.dart';

class SubjectPage extends StatefulWidget {
  const SubjectPage({super.key});

  @override
  State<SubjectPage> createState() => _SubjectPageState();
}

class _SubjectPageState extends State<SubjectPage> {
  List<SubjectModel> _subjects = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    final viewModel = context.read<SubjectViewModel>();
    await viewModel.loadSubjects();

    if (!mounted) return;

    setState(() {
      _subjects = viewModel.subjects;
      _isLoading = false;
    });

    if (viewModel.errorMessage != null) {
      _showMessage(viewModel.errorMessage!);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showSubjectForm({SubjectModel? subject}) {
    final nameController = TextEditingController(text: subject?.name ?? '');
    final lecturerController = TextEditingController(
      text: subject?.lecturer ?? '',
    );

    final isEditing = subject != null;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isEditing ? 'Edit Mata Kuliah' : 'Tambah Mata Kuliah',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Mata Kuliah',
                    hintText: 'Contoh: Pemrograman Mobile',
                    prefixIcon: Icon(Icons.menu_book_rounded),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: lecturerController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Dosen',
                    hintText: 'Contoh: Pak Budi',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final lecturer = lecturerController.text.trim();

                final viewModel = context.read<SubjectViewModel>();

                final newSubject = SubjectModel(
                  id: subject?.id,
                  name: name,
                  lecturer: lecturer,
                );

                final success = isEditing
                    ? await viewModel.updateSubject(newSubject)
                    : await viewModel.addSubject(newSubject);

                if (!mounted || !dialogContext.mounted) return;

                if (!success) {
                  _showMessage(
                    viewModel.errorMessage ?? 'Gagal menyimpan mata kuliah.',
                  );
                  return;
                }

                Navigator.pop(dialogContext);
                await _loadSubjects();

                if (!mounted) return;

                _showMessage(
                  isEditing
                      ? 'Mata kuliah berhasil diperbarui.'
                      : 'Mata kuliah berhasil ditambahkan.',
                );
              },
              child: Text(isEditing ? 'Simpan Perubahan' : 'Simpan'),
            ),
          ],
        );
      },
    ).then((_) {
      nameController.dispose();
      lecturerController.dispose();
    });
  }

  Future<void> _deleteSubject(SubjectModel subject) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Mata Kuliah?'),
        content: Text('Apakah kamu yakin ingin menghapus ${subject.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final viewModel = context.read<SubjectViewModel>();
    final success = await viewModel.deleteSubject(subject.id!);

    if (!mounted) return;

    if (!success) {
      _showMessage(
        viewModel.errorMessage ?? 'Mata kuliah tidak dapat dihapus.',
      );
      return;
    }

    setState(() {
      _subjects = viewModel.subjects;
    });

    _showMessage('Mata kuliah berhasil dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mata Kuliah'),
        backgroundColor: AppColors.background,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, Color(0xFF527965)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.auto_stories_rounded,
                      color: Color(0xFFE5C49F),
                      size: 30,
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Ruang Belajarmu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Atur mata kuliah dan dosen pengampu\nagar kegiatan kuliah lebih terorganisir.',
                      style: TextStyle(
                        color: Color(0xFFE4EBE3),
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: _summaryCard(
                      Icons.menu_book_rounded,
                      '${_subjects.length}',
                      'Total Mata Kuliah',
                      AppColors.softGreen,
                      AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _summaryCard(
                      Icons.person_rounded,
                      'Dosen',
                      'Pengampu Kuliah',
                      AppColors.softOrange,
                      AppColors.accent,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daftar Mata Kuliah',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showSubjectForm(),
                    icon: const Icon(Icons.add_rounded, size: 19),
                    label: const Text('Tambah'),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : _subjects.isEmpty
                    ? _emptyView()
                    : RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: _loadSubjects,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: _subjects.length,
                          itemBuilder: (context, index) {
                            return _buildSubjectCard(_subjects[index], index);
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryCard(
    IconData icon,
    String value,
    String label,
    Color softColor,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: softColor,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: iconColor, size: 23),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectCard(SubjectModel subject, int index) {
    final colors = [
      AppColors.softGreen,
      AppColors.softOrange,
      AppColors.softYellow,
      AppColors.softRed,
    ];

    final iconColors = [
      AppColors.primary,
      AppColors.accent,
      Color(0xFFB18A35),
      AppColors.danger,
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: colors[index % colors.length],
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.menu_book_rounded,
              color: iconColors[index % iconColors.length],
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline_rounded,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        subject.lecturer,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: AppColors.textSecondary,
            ),
            onSelected: (value) {
              if (value == 'edit') {
                _showSubjectForm(subject: subject);
              } else if (value == 'delete') {
                _deleteSubject(subject);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined),
                    SizedBox(width: 10),
                    Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: AppColors.danger),
                    SizedBox(width: 10),
                    Text('Hapus'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyView() {
    return Center(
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
              Icons.auto_stories_rounded,
              size: 45,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum Ada Mata Kuliah',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tambahkan mata kuliah pertamamu\nuntuk mulai mengatur tugas kuliah.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
