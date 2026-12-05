import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../data/repositories/notification_repository.dart';

/// TaskAssignmentBanner — when another user assigns a task to me,
/// an orange gradient banner slides in at the top of the screen
/// showing the task title and who assigned it.
///
/// Data source: 'task_assigned' docs in notifications/{uid}/items
/// (written by TaskController.createTask in its batch). Only unread
/// notifications that arrive AFTER the app session started are shown.
/// Placed at the top of the Home screen's Stack.
class TaskAssignmentBanner extends StatefulWidget {
  const TaskAssignmentBanner({super.key});

  @override
  State<TaskAssignmentBanner> createState() => _TaskAssignmentBannerState();
}

class _TaskAssignmentBannerState extends State<TaskAssignmentBanner> {
  final DateTime _sessionStart = DateTime.now();
  String? _dismissedId;
  Timer? _autoHide;

  @override
  void dispose() {
    _autoHide?.cancel();
    super.dispose();
  }

  void _scheduleAutoHide(String id) {
    _autoHide?.cancel();
    _autoHide = Timer(const Duration(seconds: 7), () {
      if (mounted) setState(() => _dismissedId = id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: NotificationRepository.instance.getNotifications(),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const [];
        Map<String, dynamic>? fresh;
        for (final item in items) {
          if (item['type'] != 'task_assigned') continue;
          if (item['isRead'] == true) continue;
          if (item['id'] == _dismissedId) continue;
          final ts = item['timestamp'];
          final when = ts is Timestamp ? ts.toDate() : null;
          if (when == null || when.isBefore(_sessionStart)) continue;
          fresh = item;
          break;
        }
        if (fresh == null) return const SizedBox.shrink();

        final id = fresh['id'] as String;
        final title = (fresh['body'] ?? '').toString();
        final sender = (fresh['senderName'] ?? 'Someone').toString();
        final actionData = Map<String, dynamic>.from(
          (fresh['actionData'] as Map?) ?? const {},
        );
        final groupId = actionData['groupId']?.toString();
        final taskId = actionData['taskId']?.toString();

        // Auto-hide timer for each new banner (post-frame to avoid
        // side effects inside build).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _dismissedId != id) _scheduleAutoHide(id);
        });

        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: AppColors.accentGradient,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.assignment_ind_rounded,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'New task assigned by $sender',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Inter',
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              title.isEmpty ? 'Untitled task' : title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Inter',
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    await NotificationRepository.instance
                                        .markAsRead(id);
                                    if (!context.mounted) return;
                                    setState(() => _dismissedId = id);
                                    if (groupId != null && taskId != null) {
                                      context.push(
                                        '/groups/$groupId/tasks/$taskId',
                                      );
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.ink,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Text(
                                      'View task',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'Inter',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _dismissedId = id),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
                .animate()
                .fadeIn(duration: 350.ms)
                .slideY(begin: -0.4, end: 0, curve: Curves.easeOutCubic),
          ),
        );
      },
    );
  }
}
