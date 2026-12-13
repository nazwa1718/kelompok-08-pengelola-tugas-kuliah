import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/subject_viewmodel.dart';
import '../widgets/task_card.dart';
import '../theme/app_colors.dart';
import 'task_form_page.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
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
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Tugas?'),
        content: Text('Apakah kamu yakin ingin menghapus "${task.title}"?'),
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

  Future<void> _toggleTask(TaskModel task) async {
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
        backgroundColor: AppColors.background,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Tambah Tugas',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(21),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Stay on Track!',
                                style: TextStyle(
                                  color: Color(0xFFE5C49F),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Selesaikan satu\ntugas demi satu.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  height: 1.3,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.edit_calendar_rounded,
                          color: Color(0xFFE8C49F),
                          size: 52,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 19),

                  const Text(
                    'Cari Tugas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 9),

                  TextField(
                    controller: _searchController,
                    onChanged: taskVM.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Cari nama tugas...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: IconButton(
                        onPressed: () {
                          _searchController.clear();
                          taskVM.setSearchQuery('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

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

                  const SizedBox(height: 13),

                  DropdownButtonFormField<int?>(
                    initialValue: taskVM.selectedSubjectId,
                    decoration: const InputDecoration(
                      labelText: 'Filter Mata Kuliah',
                      prefixIcon: Icon(Icons.menu_book_rounded),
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
              child: taskVM.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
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
                      color: AppColors.primary,
                      onRefresh: taskVM.loadTasks,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];

                          final subject = subjects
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
        showCheckmark: false,
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.surface,
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
        ),
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        onSelected: (_) => vm.setFilter(filter),
      ),
    );
  }

  Widget _emptyView(String title, String description) {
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
              Icons.assignment_outlined,
              size: 43,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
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
          const Icon(
            Icons.error_outline_rounded,
            size: 55,
            color: AppColors.danger,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          TextButton(
            onPressed: () => context.read<TaskViewModel>().loadTasks(),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}
