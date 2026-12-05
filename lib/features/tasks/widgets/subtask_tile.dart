import 'package:flutter/material.dart';
import 'package:flowva/core/constants/app_colors.dart';
import 'package:flowva/data/models/subtask_model.dart';

class SubtaskTile extends StatelessWidget {
  final SubtaskModel subtask;
  final ValueChanged<bool?>? onToggle;
  final VoidCallback? onDelete;

  const SubtaskTile({
    super.key,
    required this.subtask,
    this.onToggle,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          value: subtask.isCompleted,
          onChanged: onToggle,
          activeColor: AppColors.accent,
          checkColor: Colors.white,
          side: const BorderSide(color: AppColors.textSecondary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        Expanded(
          child: Text(
            subtask.title,
            style: TextStyle(
              color: subtask.isCompleted
                  ? AppColors.textMuted
                  : AppColors.textPrimary,
              fontSize: 14,
              fontFamily: 'Inter',
              decoration: subtask.isCompleted
                  ? TextDecoration.lineThrough
                  : null,
              decorationColor: AppColors.textMuted,
            ),
          ),
        ),
        if (onDelete != null)
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.textMuted,
              size: 20,
            ),
            onPressed: onDelete,
          ),
      ],
    );
  }
}
