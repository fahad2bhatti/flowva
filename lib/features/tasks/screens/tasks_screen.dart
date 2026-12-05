import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flowva/core/constants/app_colors.dart';
import 'package:flowva/core/theme/app_text_styles.dart';
import 'package:flowva/data/repositories/task_repository.dart';
import 'package:flowva/features/tasks/screens/create_task_screen.dart';
import 'package:flowva/features/tasks/screens/task_detail_screen.dart';
import 'package:flowva/features/tasks/widgets/task_card.dart';
import 'package:flowva/shared/components/empty_state.dart';

class TasksScreen extends StatefulWidget {
  final String groupId;

  const TasksScreen({super.key, required this.groupId});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  // Filter value: null = All, otherwise a TaskModel status string.
  String? _selectedStatus;

  static const List<(String, String?)> _filters = [
    ('All', null),
    ('To Do', 'todo'),
    ('In Progress', 'in_progress'),
    ('Done', 'done'),
  ];

  void _openCreateTask() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateTaskScreen(groupId: widget.groupId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Tasks',
          style: AppTextStyles.headline.copyWith(fontSize: 22),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      floatingActionButton: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          gradient: AppColors.accentGradient,
          shape: BoxShape.circle,
          boxShadow: AppColors.softShadow,
        ),
        child: IconButton(
          onPressed: _openCreateTask,
          icon: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((filter) {
                  final label = filter.$1;
                  final status = filter.$2;
                  final isSelected = _selectedStatus == status;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        label,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                          fontFamily: 'Inter',
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.ink,
                      backgroundColor: AppColors.surface,
                      showCheckmark: false,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.ink
                              : AppColors.border,
                          width: 1,
                        ),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedStatus = status);
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: TaskRepository.instance.getTasks(widget.groupId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        snapshot.error.toString().replaceAll('Exception: ', ''),
                        style: const TextStyle(color: AppColors.error),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final tasks = snapshot.data ?? [];

                if (tasks.isEmpty) {
                  return FlowvaEmptyState(
                    type: EmptyStateType.noTasks,
                    onAction: _openCreateTask,
                  );
                }

                final filtered = _selectedStatus == null
                    ? tasks
                    : tasks
                          .where((task) => task.status == _selectedStatus)
                          .toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text(
                      'No tasks with this status',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 88),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final task = filtered[index];
                    return TaskCard(
                      task: task,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TaskDetailScreen(
                              taskId: task.id,
                              groupId: widget.groupId,
                            ),
                          ),
                        );
                      },
                      onStatusChanged: (newStatus) {
                        TaskRepository.instance.updateTaskStatus(
                          widget.groupId,
                          task.id,
                          newStatus,
                        );
                      },
                    )
                        .animate(delay: (index * 40).ms)
                        .fadeIn(duration: 400.ms)
                        .slideY(
                          begin: 0.08,
                          end: 0,
                          duration: 400.ms,
                          curve: Curves.easeOut,
                        );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
