import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/repositories/notification_repository.dart';
import '../widgets/notification_tile.dart';
import '../../../shared/components/empty_state.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationRepository _repo = NotificationRepository.instance;
  String _selectedFilter = 'All';

  final List<String> _filters = [
    'All', 'Messages', 'Tasks', 'Mentions'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildFilterTabs(),
          Expanded(child: _buildNotificationsList()),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      title: const Text('Notifications', style: AppTextStyles.headlineSmall),
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      actions: [
        TextButton(
          onPressed: _markAllRead,
          child: const Text(
            'Mark all read',
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 13,
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
    );
  }

  Widget _buildFilterTabs() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.ink
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isSelected
                      ? AppColors.ink
                      : AppColors.border,
                ),
              ),
              child: Text(
                filter,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? Colors.white
                      : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationsList() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _repo.getNotifications(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmer();
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Error loading notifications',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        final rawList = snapshot.data ?? [];

        // Convert to NotificationModel
        final notifications = rawList.map((map) {
          final id = map['id'] as String;
          final rest = Map<String, dynamic>.from(map)..remove('id');
          return NotificationModel.fromMap(rest, id);
        }).toList();

        // Filter
        final filtered = _filterNotifications(notifications);

        if (filtered.isEmpty) {
          return FlowvaEmptyState(
            type: EmptyStateType.noNotifications,
          );
        }

        // Group by date
        final today = <NotificationModel>[];
        final yesterday = <NotificationModel>[];
        final older = <NotificationModel>[];

        final now = DateTime.now();
        for (final n in filtered) {
          final date = n.timestamp.toDate();
          final diff = now.difference(date);
          if (diff.inDays == 0) {
            today.add(n);
          } else if (diff.inDays == 1) {
            yesterday.add(n);
          } else {
            older.add(n);
          }
        }

        return ListView(
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 8),
          children: [
            if (today.isNotEmpty) ...[
              _buildDateHeader('Today'),
              ...today.map((n) => _buildTile(n)),
            ],
            if (yesterday.isNotEmpty) ...[
              _buildDateHeader('Yesterday'),
              ...yesterday.map((n) => _buildTile(n)),
            ],
            if (older.isNotEmpty) ...[
              _buildDateHeader('Earlier'),
              ...older.map((n) => _buildTile(n)),
            ],
          ],
        );
      },
    );
  }

  Widget _buildDateHeader(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.label,
      ),
    );
  }

  Widget _buildTile(NotificationModel n) {
    return NotificationTile(
      notification: n,
      onTap: () => _handleTap(n),
      onDismiss: () => _handleDismiss(n),
    );
  }

  List<NotificationModel> _filterNotifications(
      List<NotificationModel> list) {
    return switch (_selectedFilter) {
      'Messages' => list
          .where((n) => n.type == NotificationType.newMessage)
          .toList(),
      'Tasks' => list
          .where((n) =>
      n.type == NotificationType.taskAssigned ||
          n.type == NotificationType.taskCompleted)
          .toList(),
      'Mentions' => list
          .where((n) => n.type == NotificationType.mention)
          .toList(),
      _ => list,
    };
  }

  Future<void> _handleTap(NotificationModel n) async {
    await _repo.markAsRead(n.id);
    if (!mounted) return;
    // Deep-link by type, using the ids stored in actionData.
    final groupId = n.actionData['groupId']?.toString();
    final taskId = n.actionData['taskId']?.toString();
    final channel = n.actionData['channel']?.toString();
    switch (n.type) {
      case NotificationType.taskAssigned:
      case NotificationType.taskCompleted:
        if (groupId != null && taskId != null) {
          context.push('/groups/$groupId/tasks/$taskId');
        } else if (groupId != null) {
          context.push('/group/$groupId/tasks');
        }
        break;
      case NotificationType.newMessage:
      case NotificationType.mention:
        if (groupId != null && channel != null) {
          context.push('/chat/$groupId/$channel');
        } else if (groupId != null) {
          context.push('/group/$groupId/chat');
        }
        break;
      case NotificationType.groupInvite:
        if (groupId != null) context.push('/group/$groupId');
        break;
    }
  }

  Future<void> _handleDismiss(NotificationModel n) async {
    await _repo.deleteNotification(n.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Notification removed'),
        backgroundColor: AppColors.surface,
        action: SnackBarAction(
          label: 'Undo',
          textColor: AppColors.accent,
          onPressed: () async {
            // Restore the exact same doc (same id and fields).
            final uid = FirebaseAuth.instance.currentUser?.uid;
            if (uid == null) return;
            await FirebaseFirestore.instance
                .collection('notifications')
                .doc(uid)
                .collection('items')
                .doc(n.id)
                .set(n.toMap());
          },
        ),
      ),
    );
  }

  Future<void> _markAllRead() async {
    await _repo.markAllAsRead();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications marked as read'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 8),
      itemCount: 6,
      itemBuilder: (_, _) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        height: 72,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppColors.softShadow,
        ),
      ),
    );
  }
}