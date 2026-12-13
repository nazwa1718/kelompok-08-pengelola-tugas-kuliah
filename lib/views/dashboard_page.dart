import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/subject_viewmodel.dart';
import '../widgets/task_card.dart';
import 'subject_page.dart';
import 'task_page.dart';
import 'task_form_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const Color primaryColor = Color(0xFF8064D8);
  static const Color backgroundColor = Color(0xFFF8F7FC);

  @override
  Widget build(BuildContext context) {
    final taskVM = context.watch<TaskViewModel>();
    final subjectVM = context.watch<SubjectViewModel>();

    final upcoming = taskVM.upcomingTasks(limit: 3);

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'StudyTask',
          style: TextStyle(
            color: Color(0xFF29243A),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              taskVM.loadTasks();
              subjectVM.loadSubjects();
            },
            icon: const Icon(Icons.refresh, color: primaryColor),
            tooltip: 'Muat ulang',
          ),
          const SizedBox(width: 10),
        ],
      ),

      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([taskVM.loadTasks(), subjectVM.loadSubjects()]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Halo, Mahasiswa! 👋',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF29243A),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Yuk, selesaikan tugasmu hari ini.',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),

                const SizedBox(height: 22),

                _welcomeCard(),

                const SizedBox(height: 25),

                const Text(
                  'Ringkasan Tugas',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF29243A),
                  ),
                ),

                const SizedBox(height: 15),

                if (taskVM.isLoading)
                  const Center(
                    child: CircularProgressIndicator(color: primaryColor),
                  )
                else if (taskVM.errorMessage != null)
                  _errorCard(taskVM.errorMessage!)
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Total Tugas',
                          taskVM.totalCount,
                          Icons.assignment_outlined,
                          primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'Belum Selesai',
                          taskVM.activeCount,
                          Icons.pending_actions,
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Selesai',
                          taskVM.completedCount,
                          Icons.check_circle_outline,
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'Terlambat',
                          taskVM.overdueCount,
                          Icons.warning_amber_rounded,
                          Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 25),

                const Text(
                  'Menu Utama',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF29243A),
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  children: [
                    Expanded(
                      child: _menuCard(
                        context,
                        title: 'Mata Kuliah',
                        subtitle: '${subjectVM.totalSubjects} mata kuliah',
                        icon: Icons.menu_book_outlined,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SubjectPage(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _menuCard(
                        context,
                        title: 'Daftar Tugas',
                        subtitle: '${taskVM.totalCount} tugas',
                        icon: Icons.assignment_outlined,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const TaskPage()),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tugas Terdekat',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF29243A),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const TaskPage()),
                        );
                      },
                      child: const Text(
                        'Lihat Semua',
                        style: TextStyle(color: primaryColor),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                if (taskVM.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (upcoming.isEmpty)
                  _emptyTasks()
                else
                  ...upcoming.map((task) {
                    final subject = subjectVM.getById(task.subjectId);

                    return TaskCard(
                      task: task,
                      subjectName: subject?.name ?? 'Mata Kuliah',
                      onEdit: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TaskFormPage(task: task),
                          ),
                        );
                      },
                      onDelete: () => _showDeleteMessage(context),
                      onToggle: () {
                        context.read<TaskViewModel>().toggleCompleted(task);
                      },
                    );
                  }),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TaskFormPage()),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Tugas Baru'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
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

  Widget _welcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8064D8), Color(0xFFA58AEF)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'StudyTask',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Atur tugas kuliahmu dengan lebih mudah '
            'dan tetap produktif setiap hari.',
            style: TextStyle(color: Colors.white, fontSize: 13, height: 1.5),
          ),
          SizedBox(height: 18),
          Text(
            'Semangat Belajar!',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, int value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 13),
          Text(
            '$value',
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _menuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: primaryColor, size: 29),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyTasks() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            Icons.event_note_outlined,
            size: 55,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum Ada Tugas',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 5),
          Text(
            'Tugas yang kamu tambahkan akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _errorCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message),
    );
  }

  void _showDeleteMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Untuk menghapus tugas, gunakan menu pada halaman Daftar Tugas.',
        ),
      ),
    );
  }
}
