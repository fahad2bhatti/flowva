import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/user_model.dart';
import '../../../shared/widgets/avatar_widget.dart';
import '../../profile/controllers/profile_controller.dart';

/// MemberProfileScreen — read-only profile of a single user, typically
/// opened from a group's member list.
///
/// Loads `users/{userId}` once and renders the header (avatar, name,
/// username / job role, bio, current status), social stats, and skill
/// chips. When opened in a group context ([groupId] / [role] supplied)
/// the member's group role is shown as a badge.
///
/// For other users it also offers Follow / Following (via
/// [ProfileController.toggleFollow]) and Message (opens the DM route).
class MemberProfileScreen extends StatefulWidget {
  final String userId;

  /// Group context, when opened from a group's members list.
  final String? groupId;
  final String? role;

  const MemberProfileScreen({
    super.key,
    required this.userId,
    this.groupId,
    this.role,
  });

  @override
  State<MemberProfileScreen> createState() => _MemberProfileScreenState();
}

class _MemberProfileScreenState extends State<MemberProfileScreen> {
  late final Future<DocumentSnapshot<Map<String, dynamic>>> _userFuture;

  bool? _isFollowing;
  bool _togglingFollow = false;

  String? get _currentUid => FirebaseAuth.instance.currentUser?.uid;
  bool get _isMe => widget.userId == _currentUid;

  @override
  void initState() {
    super.initState();
    _userFuture = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .get();
  }

  Color _getRoleColor(String role) {
    return switch (role) {
      'owner' => const Color(0xFFFF6B6B),
      'admin' => const Color(0xFFFFB347),
      'member' => AppColors.accent,
      _ => AppColors.textMuted,
    };
  }

  Future<void> _toggleFollow(UserModel user) async {
    if (_togglingFollow) return;
    final wasFollowing = _isFollowing ?? false;
    setState(() {
      _isFollowing = !wasFollowing;
      _togglingFollow = true;
    });
    try {
      await ProfileController.instance.toggleFollow(user.id);
    } catch (_) {
      if (mounted) setState(() => _isFollowing = wasFollowing);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Something went wrong. Try again.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _togglingFollow = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: _userFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Error loading profile',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          final doc = snapshot.data;
          if (doc == null || !doc.exists || doc.data() == null) {
            return const Center(
              child: Text(
                'User not found',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          final user = UserModel.fromMap(doc.data()!, doc.id);

          // Seed follow state once, from the loaded user's followers.
          _isFollowing ??=
              _currentUid != null && user.followers.contains(_currentUid);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildHeader(user),
                if (!_isMe) ...[
                  const SizedBox(height: 20),
                  _buildActionButtons(user),
                ],
                const SizedBox(height: 24),
                _buildStats(user),
                if (user.skills.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _buildSkills(user),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Header
  // ─────────────────────────────────────────────

  Widget _buildHeader(UserModel user) {
    final subtitle = user.jobRole.isNotEmpty
        ? (user.experienceLevel.isNotEmpty
              ? '${user.jobRole} · ${user.experienceLevel}'
              : user.jobRole)
        : (user.username.isNotEmpty ? '@${user.username}' : '');

    return Column(
      children: [
        FlowvaAvatar(
          imageUrl: user.photoUrl.isNotEmpty ? user.photoUrl : null,
          name: user.name,
          size: AvatarSize.xl,
          isOnline: user.isOnline,
          isVerified: user.isVerified,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                user.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (user.isVerified) ...[
              const SizedBox(width: 6),
              const Icon(
                Icons.verified_rounded,
                size: 18,
                color: AppColors.accent,
              ),
            ],
          ],
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        if (user.username.isNotEmpty && user.jobRole.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            '@${user.username}',
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
        if (widget.role != null && widget.role!.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildRoleBadge(widget.role!),
        ],
        if (user.currentStatus.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Text(
              user.currentStatus,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
        if (user.bio.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            user.bio,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRoleBadge(String role) {
    final color = _getRoleColor(role);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Text(
        role[0].toUpperCase() + role.substring(1),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Follow / Message
  // ─────────────────────────────────────────────

  Widget _buildActionButtons(UserModel user) {
    final isFollowing = _isFollowing ?? false;
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _togglingFollow ? null : () => _toggleFollow(user),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isFollowing ? AppColors.surface : AppColors.accent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isFollowing ? AppColors.border : AppColors.accent,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isFollowing
                        ? Icons.check_circle_rounded
                        : Icons.person_add_rounded,
                    size: 18,
                    color: isFollowing ? AppColors.textPrimary : Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isFollowing ? 'Following' : 'Follow',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isFollowing ? AppColors.textPrimary : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => context.push(
              '/dm/${user.id}',
              extra: {
                'otherUserName': user.name,
                'otherUserPhoto': user.photoUrl,
              },
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.message_rounded,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Message',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  // Stats
  // ─────────────────────────────────────────────

  Widget _buildStats(UserModel user) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Row(
        children: [
          _StatItem(count: user.followerCount, label: 'Followers'),
          _divider(),
          _StatItem(count: user.followingCount, label: 'Following'),
          _divider(),
          _StatItem(count: user.groupCount, label: 'Groups'),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(width: 1, height: 32, color: AppColors.border);
  }

  // ─────────────────────────────────────────────
  // Skills
  // ─────────────────────────────────────────────

  Widget _buildSkills(UserModel user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Skills',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: user.skills
              .map(
                (skill) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border, width: 1),
                  ),
                  child: Text(
                    skill,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final int count;
  final String label;

  const _StatItem({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
