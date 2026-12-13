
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

  // EARTHY MINIMALIST COLOR PALETTE
  static const Color primaryColor = Color(0xFF315C4C);
  static const Color backgroundColor = Color(0xFFF5F2EA);
  static const Color darkColor = Color(0xFF24352E);
  static const Color accentColor = Color(0xFFD58B5B);
  static const Color softGreen = Color(0xFFE5EDE6);

  @override
  Widget build(BuildContext context) {
    final taskVM = context.watch<TaskViewModel>();
    final subjectVM = context.watch<SubjectViewModel>();

    final upcoming = taskVM.upcomingTasks(limit: 3);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Row(
          children: [
            Icon(Icons.auto_stories_rounded, color: primaryColor),
            SizedBox(width: 10),
            Text(
              'StudyTask',
              style: TextStyle(
                color: darkColor,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await Future.wait([
                taskVM.loadTasks(),
                subjectVM.loadSubjects(),
              ]);
            },
            icon: const Icon(Icons.refresh_rounded, color: primaryColor),
            tooltip: 'Muat ulang',
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryColor,
          onRefresh: () async {
            await Future.wait([
              taskVM.loadTasks(),
              subjectVM.loadSubjects(),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Halo, Mahasiswa! 👋',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: darkColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Satu langkah kecil, satu tugas terselesaikan.',
                  style: TextStyle(
                    fontSize: 13,
                    color: darkColor.withOpacity(0.65),
                  ),
                ),
                const SizedBox(height: 24),

                _welcomeCard(),

                const SizedBox(height: 28),

                _sectionTitle(
                  'Ringkasan Tugas',
                  'Pantau progres belajarmu',
                ),

                const SizedBox(height: 15),

                if (taskVM.isLoading)
                  const Center(
                    child: CircularProgressIndicator(
                      color: primaryColor,
                    ),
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
                          softGreen,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'Belum Selesai',
                          taskVM.activeCount,
                          Icons.pending_actions_rounded,
                          accentColor,
                          const Color(0xFFF8EBDD),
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
                          Icons.check_circle_outline_rounded,
                          const Color(0xFF668B65),
                          const Color(0xFFE8F0E5),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'Terlambat',
                          taskVM.overdueCount,
                          Icons.warning_amber_rounded,
                          const Color(0xFFC45D4D),
                          const Color(0xFFF8E8E3),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 28),

                _sectionTitle(
                  'Menu Utama',
                  'Akses pengelolaan kuliah',
                ),

                const SizedBox(height: 15),

                Row(
                  children: [
                    Expanded(
                      child: _menuCard(
                        context,
                        title: 'Mata Kuliah',
                        subtitle: '${subjectVM.totalSubjects} mata kuliah',
                        icon: Icons.menu_book_rounded,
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
                        icon: Icons.assignment_rounded,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TaskPage(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tugas Terdekat',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: darkColor,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TaskPage(),
                          ),
                        );
                      },
                      child: const Text(
                        'Lihat Semua →',
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                if (taskVM.isLoading)
                  const Center(
                    child: CircularProgressIndicator(),
                  )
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
                      onDelete: () {
                        _deleteTask(
                          context,
                          task.id!,
                          task.title,
                        );
                      },
                      onToggle: () {
                        context
                            .read<TaskViewModel>()
                            .toggleCompleted(task);
                      },
                    );
                  }),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TaskFormPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(
                      'Tambah Tugas Baru',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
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

  // DELETE TASK DARI DASHBOARD
  Future<void> _deleteTask(
    BuildContext context,
    int taskId,
    String taskTitle,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Hapus Tugas?',
            style: TextStyle(
              color: darkColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'Apakah kamu yakin ingin menghapus tugas "$taskTitle"?',
            style: const TextStyle(
              color: darkColor,
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: darkColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC45D4D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !context.mounted) return;

    final taskVM = context.read<TaskViewModel>();

    final success = await taskVM.deleteTask(taskId);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Tugas "$taskTitle" berhasil dihapus.'
              : taskVM.errorMessage ?? 'Gagal menghapus tugas.',
        ),
        backgroundColor: success
            ? primaryColor
            : const Color(0xFFC45D4D),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: darkColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: darkColor.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _welcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF315C4C),
            Color(0xFF527965),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR STUDY SPACE',
            style: TextStyle(
              color: Color(0xFFDCE8DD),
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 13),
          Text(
            'Belajar Lebih\nTerorganisir.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              height: 1.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Atur jadwal, kelola tugas, dan capai target\nkuliahmu satu per satu.',
            style: TextStyle(
              color: Color(0xFFE8EFE9),
              fontSize: 12,
              height: 1.6,
            ),
          ),
          SizedBox(height: 19),
          Row(
            children: [
              Icon(
                Icons.spa_rounded,
                color: Color(0xFFE8C49F),
                size: 17,
              ),
              SizedBox(width: 7),
              Text(
                'Pelan-pelan, yang penting selesai.',
                style: TextStyle(
                  color: Color(0xFFF0D7B9),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    int value,
    IconData icon,
    Color color,
    Color softColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFECE8DE),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: softColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: darkColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: darkColor.withOpacity(0.65),
              fontWeight: FontWeight.w500,
            ),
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
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFECE8DE),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: softGreen,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: darkColor,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: darkColor.withOpacity(0.6),
                ),
              ),
            ],
          ),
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
        border: Border.all(
          color: const Color(0xFFECE8DE),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.event_note_rounded,
            size: 48,
            color: primaryColor.withOpacity(0.55),
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum Ada Tugas',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: darkColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tugas yang kamu tambahkan akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkColor.withOpacity(0.6),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8E8E3),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFFC45D4D),
        ),
      ),
    );
  }
}
