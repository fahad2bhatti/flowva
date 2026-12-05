import 'package:flutter/material.dart';
import 'package:flowva/core/constants/app_colors.dart';
import 'package:flowva/core/theme/app_text_styles.dart';
import 'package:flowva/data/models/task_model.dart';
import 'package:flowva/features/tasks/widgets/priority_badge.dart';
import 'package:flowva/features/tasks/widgets/status_badge.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onTap;
  final void Function(String newStatus)? onStatusChanged;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onStatusChanged,
  });

  String _nextStatus(String status) {
    switch (status) {
      case 'todo':
        return 'in_progress';
      case 'in_progress':
        return 'done';
      case 'done':
      default:
        return 'todo';
    }
  }

  bool get _isOverdue {
    if (task.dueDate == null || task.status == 'done') return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(
      task.dueDate!.year,
      task.dueDate!.month,
      task.dueDate!.day,
    );
    return due.isBefore(today);
  }

  String _dueDateLabel() {
    final due = task.dueDate!;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    final difference = dueDay.difference(today).inDays;
    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    return '${due.day}/${due.month}/${due.year}';
  }

  @override
  Widget build(BuildContext context) {
    final assigneeName = task.assignedToName;
    final initial = assigneeName.isNotEmpty
        ? assigneeName[0].toUpperCase()
        : '?';

    Widget statusBadge = StatusBadge(status: task.status);
    if (onStatusChanged != null) {
      statusBadge = GestureDetector(
        onTap: () => onStatusChanged!(_nextStatus(task.status)),
        child: statusBadge,
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.headlineSmall.copyWith(fontSize: 17),
            ),
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                task.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                  fontFamily: 'Inter',
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                PriorityBadge(priority: task.priority),
                const SizedBox(width: 8),
                statusBadge,
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: AppColors.accentSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: Color(0xFFB25F0E),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    assigneeName.isNotEmpty ? assigneeName : 'Unassigned',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
                if (task.dueDate != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: _isOverdue
                          ? AppColors.error.withValues(alpha: 0.12)
                          : AppColors.cardAlt,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 12,
                          color: _isOverdue
                              ? AppColors.error
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _dueDateLabel(),
                          style: TextStyle(
                            color: _isOverdue
                                ? AppColors.error
                                : AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: _isOverdue
                                ? FontWeight.w600
                                : FontWeight.w500,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
