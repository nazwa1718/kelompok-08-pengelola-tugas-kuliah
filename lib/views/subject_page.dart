
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../viewmodels/subject_viewmodel.dart';

class SubjectPage extends StatefulWidget {
  const SubjectPage({super.key});

  @override
  State<SubjectPage> createState() => _SubjectPageState();
}

class _SubjectPageState extends State<SubjectPage> {
  List<SubjectModel> _subjects = [];
  bool _isLoading = true;

  static const Color primaryColor = Color(0xFF8064D8);

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  // Mengambil data mata kuliah melalui Provider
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

  // Menampilkan pesan
  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // Form tambah dan edit mata kuliah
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
          title: Text(isEditing ? 'Edit Mata Kuliah' : 'Tambah Mata Kuliah'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Nama Mata Kuliah',
                    hintText: 'Contoh: Pemrograman Mobile',
                    prefixIcon: const Icon(Icons.book_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: lecturerController,
                  decoration: InputDecoration(
                    labelText: 'Nama Dosen',
                    hintText: 'Contoh: Pak Budi',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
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
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final name = nameController.text.trim();
                final lecturer = lecturerController.text.trim();

                final viewModel = context.read<SubjectViewModel>();

                final newSubject = SubjectModel(
                  id: subject?.id,
                  name: name,
                  lecturer: lecturer,
                );

                final success =
                    isEditing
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

  // Menghapus mata kuliah
  Future<void> _deleteSubject(SubjectModel subject) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Mata Kuliah?'),
          content: Text('Apakah kamu yakin ingin menghapus ${subject.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    // Memastikan halaman masih aktif sebelum menggunakan context
    if (!mounted) return;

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
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: AppBar(
        title: const Text(
          'Mata Kuliah',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF29243A),
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Daftar Mata Kuliah',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Kelola mata kuliah dan dosen pengampu.',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showSubjectForm(),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // JUMLAH MATA KULIAH
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.menu_book_rounded,
                      color: primaryColor,
                      size: 30,
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_subjects.length}',
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Total Mata Kuliah',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // DAFTAR MATA KULIAH
              Expanded(
                child:
                    _isLoading
                        ? const Center(
                          child: CircularProgressIndicator(color: primaryColor),
                        )
                        : _subjects.isEmpty
                        ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.menu_book_outlined,
                                size: 65,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Belum Ada Mata Kuliah',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Tekan tombol Tambah untuk memasukkan data.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        )
                        : ListView.builder(
                          itemCount: _subjects.length,
                          itemBuilder: (context, index) {
                            final subject = _subjects[index];

                            return _buildSubjectCard(subject);
                          },
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Kartu mata kuliah
  Widget _buildSubjectCard(SubjectModel subject) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFF0EBFF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.book_rounded,
              color: primaryColor,
              size: 27,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subject.lecturer,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') {
                _showSubjectForm(subject: subject);
              } else if (value == 'delete') {
                _deleteSubject(subject);
              }
            },
            itemBuilder:
                (context) => const [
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
                        Icon(Icons.delete_outline, color: Colors.red),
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
}
