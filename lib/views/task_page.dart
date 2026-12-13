import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/subject_viewmodel.dart';
import '../widgets/task_card.dart';
import 'task_form_page.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  static const Color primaryColor = Color.fromARGB(255, 32, 14, 90);
  static const Color backgroundColor = Color(0xFFF8F7FC);

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TaskViewModel>().loadTasks();
      context.read<SubjectViewModel>().loadSubjects();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({TaskModel? task}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskFormPage(task: task)),
    );
  }

  Future<void> _deleteTask(TaskModel task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Hapus Tugas?'),
            content: Text('Apakah kamu yakin ingin menghapus "${task.title}"?'),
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
          ),
    );

    if (confirm != true || !mounted) return;

    final success = await context.read<TaskViewModel>().deleteTask(task.id!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Tugas berhasil dihapus.' : 'Gagal menghapus tugas.',
        ),
      ),
    );
  }

  void _toggleTask(TaskModel task) async {
    final success = await context.read<TaskViewModel>().toggleCompleted(task);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? task.isCompleted
                  ? 'Tugas ditandai belum selesai.'
                  : 'Tugas berhasil diselesaikan.'
              : 'Gagal mengubah status tugas.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskVM = context.watch<TaskViewModel>();
    final subjectVM = context.watch<SubjectViewModel>();

    final tasks = taskVM.tasks;
    final subjects = subjectVM.subjects;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Daftar Tugas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF29243A),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Tugas'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kelola Tugas Kuliah',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Pantau dan atur semua tugas kuliahmu.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 18),

                  TextField(
                    controller: _searchController,
                    onChanged: taskVM.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Cari nama tugas...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        onPressed: () {
                          _searchController.clear();
                          taskVM.setSearchQuery('');
                        },
                        icon: const Icon(Icons.close),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _filterChip('Semua', TaskFilter.all, taskVM),
                        _filterChip('Belum Selesai', TaskFilter.active, taskVM),
                        _filterChip('Selesai', TaskFilter.completed, taskVM),
                        _filterChip('Terlambat', TaskFilter.overdue, taskVM),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField<int?>(
                    initialValue: taskVM.selectedSubjectId,
                    decoration: InputDecoration(
                      labelText: 'Filter Mata Kuliah',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('Semua Mata Kuliah'),
                      ),
                      ...subjects.map(
                        (subject) => DropdownMenuItem<int?>(
                          value: subject.id,
                          child: Text(subject.name),
                        ),
                      ),
                    ],
                    onChanged: taskVM.setSubjectFilter,
                  ),
                ],
              ),
            ),

            Expanded(
              child:
                  taskVM.isLoading
                      ? const Center(
                        child: CircularProgressIndicator(color: primaryColor),
                      )
                      : taskVM.errorMessage != null
                      ? _errorView(taskVM.errorMessage!)
                      : taskVM.isEmpty
                      ? _emptyView(
                        'Belum Ada Tugas',
                        'Tambahkan tugas kuliah pertamamu.',
                      )
                      : tasks.isEmpty
                      ? _emptyView(
                        'Tugas Tidak Ditemukan',
                        'Coba ubah pencarian atau filter.',
                      )
                      : RefreshIndicator(
                        onRefresh: taskVM.loadTasks,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            final task = tasks[index];

                            final subject =
                                subjects
                                    .where((s) => s.id == task.subjectId)
                                    .firstOrNull;

                            return TaskCard(
                              task: task,
                              subjectName: subject?.name ?? 'Mata Kuliah',
                              onEdit: () => _openForm(task: task),
                              onDelete: () => _deleteTask(task),
                              onToggle: () => _toggleTask(task),
                            );
                          },
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, TaskFilter filter, TaskViewModel vm) {
    final selected = vm.filter == filter;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: const Color(0xFFE8E0FF),
        onSelected: (_) => vm.setFilter(filter),
      ),
    );
  }

  Widget _emptyView(String title, String description) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 65,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _errorView(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 55, color: Colors.red),
          const SizedBox(height: 10),
          const Text('Gagal memuat tugas'),
          TextButton(
            onPressed: () => context.read<TaskViewModel>().loadTasks(),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}
