import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flowva/core/constants/app_colors.dart';
import 'package:flowva/data/models/group_model.dart';
import 'package:flowva/data/repositories/group_repository.dart';

class GroupSettingsScreen extends StatefulWidget {
  final String groupId;

  const GroupSettingsScreen({super.key, required this.groupId});

  @override
  State<GroupSettingsScreen> createState() => _GroupSettingsScreenState();
}

class _GroupSettingsScreenState extends State<GroupSettingsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  late final Future<DocumentSnapshot> _groupFuture;
  GroupModel? _group;
  bool _seeded = false;
  bool _isSaving = false;
  bool _isDangerBusy = false;
  String _selectedColor = '#4B5563';

  final List<Map<String, dynamic>> _colorOptions = [
    {'hex': '#4B5563', 'color': const Color(0xFF4B5563), 'label': 'Graphite'},
    {'hex': '#6B7280', 'color': const Color(0xFF6B7280), 'label': 'Gray'},
    {'hex': '#9CA3AF', 'color': const Color(0xFF9CA3AF), 'label': 'Light Gray'},
    {'hex': '#3B82F6', 'color': const Color(0xFF3B82F6), 'label': 'Blue'},
    {'hex': '#8B5CF6', 'color': const Color(0xFF8B5CF6), 'label': 'Purple'},
    {'hex': '#EC4899', 'color': const Color(0xFFEC4899), 'label': 'Pink'},
    {'hex': '#F59E0B', 'color': const Color(0xFFF59E0B), 'label': 'Amber'},
    {'hex': '#10B981', 'color': const Color(0xFF10B981), 'label': 'Green'},
  ];

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _groupFuture = FirebaseFirestore.instance
        .collection('groups')
        .doc(widget.groupId)
        .get();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _seed(GroupModel group) {
    _group = group;
    _nameController.text = group.name;
    _descController.text = group.description;
    _selectedColor = group.color;
    _seeded = true;
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _save() async {
    final group = _group;
    if (group == null || _isSaving) return;
    if (_nameController.text.trim().isEmpty) {
      _showSnack('Group name is required.', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final updated = group.copyWith(
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        color: _selectedColor,
      );
      final ok = await GroupRepository.instance.updateGroup(updated);
      if (!mounted) return;
      if (ok) {
        _group = updated;
        _showSnack('Group updated!');
      } else {
        _showSnack('Failed to update group.', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<bool?> _confirm({
    required String title,
    required String message,
    required String actionLabel,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontFamily: 'Inter',
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontFamily: 'Inter',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              actionLabel,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteGroup() async {
    final confirmed = await _confirm(
      title: 'Delete Group',
      message:
          'This will permanently delete this group. This action cannot be undone.',
      actionLabel: 'Delete',
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDangerBusy = true);
    final ok = await GroupRepository.instance.deleteGroup(widget.groupId);
    if (!mounted) return;
    setState(() => _isDangerBusy = false);
    if (ok) {
      context.go('/home');
    } else {
      _showSnack('Failed to delete group.', isError: true);
    }
  }

  Future<void> _leaveGroup() async {
    final confirmed = await _confirm(
      title: 'Leave Group',
      message: 'Are you sure you want to leave this group?',
      actionLabel: 'Leave',
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDangerBusy = true);
    final ok = await GroupRepository.instance.leaveGroup(widget.groupId);
    if (!mounted) return;
    setState(() => _isDangerBusy = false);
    if (ok) {
      context.go('/home');
    } else {
      _showSnack('Failed to leave group.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Group Settings',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 18,
            fontFamily: 'Inter',
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textSecondary),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: _groupFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Something went wrong.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontFamily: 'Inter',
                ),
              ),
            );
          }
          final doc = snapshot.data;
          if (doc == null || !doc.exists) {
            return const Center(
              child: Text(
                'Group not found.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  fontFamily: 'Inter',
                ),
              ),
            );
          }

          final group = GroupModel.fromFirestore(doc);
          if (!_seeded) _seed(group);
          final isOwner = _uid == group.ownerId;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Group Name
                const Text(
                  'Group Name',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _nameController,
                  hint: 'e.g. Design Team, Flutter Project...',
                  icon: Icons.group_rounded,
                ),
                const SizedBox(height: 20),

                // Description
                const Text(
                  'Description',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _descController,
                  hint: 'What is this group about?',
                  icon: Icons.notes_rounded,
                  maxLines: 3,
                ),
                const SizedBox(height: 20),

                // Invite Code
                const Text(
                  'Invite Code',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          group.inviteCode,
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 4,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.copy_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: group.inviteCode),
                          );
                          _showSnack('Invite code copied!');
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Color Picker
                const Text(
                  'Group Color',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _colorOptions.map((option) {
                    final isSelected = _selectedColor == option['hex'];
                    return GestureDetector(
                      onTap: () => setState(
                        () => _selectedColor = option['hex'] as String,
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: option['color'] as Color,
                          border: isSelected
                              ? Border.all(color: Colors.white, width: 2.5)
                              : Border.all(color: AppColors.border, width: 0.5),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: (option['color'] as Color)
                                        .withValues(alpha: 0.4),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Save Changes',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Inter',
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 40),

                // Danger Zone
                const Text(
                  'Danger Zone',
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.3),
                      width: 0.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOwner
                            ? 'Deleting this group is permanent and cannot be undone.'
                            : 'You will no longer be a member of this group.',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isDangerBusy
                              ? null
                              : (isOwner ? _deleteGroup : _leaveGroup),
                          child: _isDangerBusy
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.error,
                                  ),
                                )
                              : Text(
                                  isOwner ? 'Delete Group' : 'Leave Group',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontFamily: 'Inter',
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 14,
            fontFamily: 'Inter',
          ),
          prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}
