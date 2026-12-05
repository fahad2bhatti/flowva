import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import 'chat_screens.dart';

/// GroupChatScreen — route-level entry point for a group's chat
/// (routes: '/group/:groupId/chat' and '/chat/:groupId/:channel').
///
/// [ChatScreen] already implements the full channel chat (messages,
/// typing indicators, replies, reactions, mentions) and returns its
/// own Scaffold with an AppBar titled '# <channel>'. To avoid a
/// nested double AppBar, this screen does NOT add an AppBar of its
/// own — it only renders a slim channel-selector chip bar above the
/// [ChatScreen], which keeps the single visible app bar.
///
/// Channels: the three defaults (general / announcements / random)
/// always come first. A group can add custom channels, stored as a
/// list of names in the group doc's `channels` field
/// (groups/{groupId}); those are streamed live and shown after the
/// defaults. A trailing "+" chip creates a new custom channel.
///
/// Switching a chip rebuilds [ChatScreen] with a new [ValueKey], so
/// its state (message stream, typing listener, mentions) is fully
/// re-initialised for the selected channel.
class GroupChatScreen extends StatefulWidget {
  final String groupId;

  const GroupChatScreen({super.key, required this.groupId});

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  static const List<String> _defaultChannels = [
    'general',
    'announcements',
    'random',
  ];

  String _selectedChannel = _defaultChannels.first;

  Stream<DocumentSnapshot<Map<String, dynamic>>> get _groupStream =>
      FirebaseFirestore.instance
          .collection('groups')
          .doc(widget.groupId)
          .snapshots();

  /// Custom channels from the group doc, minus the defaults,
  /// de-duplicated and in stored order.
  List<String> _extraChannels(Map<String, dynamic>? data) {
    final raw = data?['channels'];
    if (raw is! List) return const [];
    final seen = <String>{};
    final extras = <String>[];
    for (final entry in raw) {
      final name = entry.toString();
      if (name.isEmpty ||
          _defaultChannels.contains(name) ||
          !seen.add(name)) {
        continue;
      }
      extras.add(name);
    }
    return extras;
  }

  /// Normalizes a typed channel name: trim, lowercase, whitespace
  /// runs become '-', characters outside [a-z0-9-_] are stripped,
  /// repeated/edge dashes are collapsed away.
  static String _normalizeChannelName(String input) {
    var name = input.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '-');
    name = name.replaceAll(RegExp(r'[^a-z0-9\-_]'), '');
    name = name.replaceAll(RegExp(r'-{2,}'), '-');
    name = name.replaceAll(RegExp(r'^-+|-+$'), '');
    return name;
  }

  Future<void> _showAddChannelDialog(List<String> existing) async {
    final controller = TextEditingController();
    String? errorText;

    final created = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'New channel',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontFamily: 'Inter',
            ),
            decoration: InputDecoration(
              prefixText: '# ',
              hintText: 'channel-name',
              hintStyle: const TextStyle(color: AppColors.textMuted),
              errorText: errorText,
              filled: true,
              fillColor: AppColors.cardAlt,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
            onSubmitted: (_) {
              final name = _normalizeChannelName(controller.text);
              if (name.isEmpty) {
                setDialogState(() => errorText = 'Enter a channel name');
              } else if (existing.contains(name)) {
                setDialogState(
                  () => errorText = 'That channel already exists',
                );
              } else {
                Navigator.pop(ctx, name);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                final name = _normalizeChannelName(controller.text);
                if (name.isEmpty) {
                  setDialogState(() => errorText = 'Enter a channel name');
                } else if (existing.contains(name)) {
                  setDialogState(
                    () => errorText = 'That channel already exists',
                  );
                } else {
                  Navigator.pop(ctx, name);
                }
              },
              child: const Text(
                'Create',
                style: TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (created == null || !mounted) return;

    try {
      await FirebaseFirestore.instance
          .collection('groups')
          .doc(widget.groupId)
          .update({'channels': FieldValue.arrayUnion([created])});
      if (mounted) setState(() => _selectedChannel = created);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not create the channel')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildChannelBar(),
            Expanded(
              child: ChatScreen(
                key: ValueKey(_selectedChannel),
                groupId: widget.groupId,
                channelName: _selectedChannel,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChannelBar() {
    return Container(
      height: 48,
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.surface, width: 1)),
      ),
      child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _groupStream,
        builder: (context, snapshot) {
          final channels = <String>[
            ..._defaultChannels,
            ..._extraChannels(snapshot.data?.data()),
          ];
          // The last item is the trailing "+" (add channel) chip.
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: channels.length + 1,
            itemBuilder: (context, index) {
              if (index == channels.length) {
                return _buildAddChip(
                  onTap: () => _showAddChannelDialog(channels),
                );
              }
              final channel = channels[index];
              final isSelected = _selectedChannel == channel;
              return GestureDetector(
                onTap: () => setState(() => _selectedChannel = channel),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.accent : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? AppColors.accent : AppColors.border,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '# ',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        channel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildAddChip({required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, size: 14, color: AppColors.textSecondary),
            SizedBox(width: 2),
            Text(
              'New',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
