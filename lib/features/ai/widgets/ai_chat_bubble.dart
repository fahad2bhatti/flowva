import 'package:flutter/material.dart';
import 'package:flowva/core/constants/app_colors.dart';

class AiChatBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final String? timeLabel;

  const AiChatBubble({
    super.key,
    required this.message,
    required this.isUser,
    this.timeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser ? AppColors.accent : AppColors.card,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser
                ? const Radius.circular(16)
                : const Radius.circular(4),
            bottomRight: isUser
                ? const Radius.circular(4)
                : const Radius.circular(16),
          ),
          border: isUser ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: TextStyle(
                color: isUser ? Colors.white : AppColors.textPrimary,
                fontSize: 14,
                height: 1.4,
                fontFamily: 'Inter',
              ),
            ),
            if (timeLabel != null) ...[
              const SizedBox(height: 4),
              Text(
                timeLabel!,
                style: TextStyle(
                  color: isUser ? Colors.white70 : AppColors.textMuted,
                  fontSize: 10,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
