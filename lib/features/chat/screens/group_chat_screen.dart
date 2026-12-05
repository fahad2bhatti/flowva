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
  static const List<String> _channels = ['general', 'announcements', 'random'];

  String _selectedChannel = _channels.first;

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
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _channels.length,
        itemBuilder: (context, index) {
          final channel = _channels[index];
          final isSelected = _selectedChannel == channel;
          return GestureDetector(
            onTap: () => setState(() => _selectedChannel = channel),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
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
      ),
    );
  }
}
