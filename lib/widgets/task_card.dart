import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final String subjectName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  const TaskCard({
    super.key,
    required this.task,
    required this.subjectName,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  static const Color primaryColor = Color(0xFF8064D8);

  bool get isOverdue {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final deadline = DateTime(
      task.deadline.year,
      task.deadline.month,
      task.deadline.day,
    );

    return !task.isCompleted && deadline.isBefore(today);
  }

  @override
  Widget build(BuildContext context) {
    // Format tanggal dd/MM/yyyy
    final date = DateFormat('dd/MM/yyyy').format(task.deadline);

    final statusColor =
        task.isCompleted
            ? Colors.green
            : isOverdue
            ? Colors.red
            : Colors.orange;

    final statusText =
        task.isCompleted
            ? 'Selesai'
            : isOverdue
            ? 'Terlambat'
            : 'Belum Selesai';

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder:
                    (context) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Hapus'),
                          ],
                        ),
                      ),
                    ],
              ),
            ],
          ),

          const SizedBox(height: 5),

          Text(
            subjectName,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),

          if (task.description != null && task.description!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              task.description!,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
          ],

          const SizedBox(height: 15),

          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                size: 18,
                color: primaryColor,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Deadline: $date',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const Spacer(),

              TextButton.icon(
                onPressed: onToggle,
                icon: Icon(
                  task.isCompleted ? Icons.undo : Icons.check_circle_outline,
                  size: 18,
                ),
                label: Text(task.isCompleted ? 'Batalkan' : 'Selesaikan'),
                style: TextButton.styleFrom(foregroundColor: primaryColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
