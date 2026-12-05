import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flowva/core/constants/app_colors.dart';

class MentionText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextStyle? mentionStyle;
  final ValueChanged<String>? onMentionTap;

  const MentionText({
    super.key,
    required this.text,
    this.style,
    this.mentionStyle,
    this.onMentionTap,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle =
        style ??
        const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontFamily: 'Inter',
        );
    final resolvedMentionStyle =
        mentionStyle ??
        baseStyle.copyWith(
          color: AppColors.accent,
          fontWeight: FontWeight.w600,
        );

    final spans = <TextSpan>[];
    final pattern = RegExp(r'@[\w.]+');

    text.splitMapJoin(
      pattern,
      onMatch: (match) {
        final mention = match.group(0)!;
        spans.add(
          TextSpan(
            text: mention,
            style: resolvedMentionStyle,
            recognizer: onMentionTap == null
                ? null
                : (TapGestureRecognizer()
                    ..onTap = () => onMentionTap!(mention)),
          ),
        );
        return '';
      },
      onNonMatch: (nonMatch) {
        if (nonMatch.isNotEmpty) {
          spans.add(TextSpan(text: nonMatch, style: baseStyle));
        }
        return '';
      },
    );

    return Text.rich(TextSpan(style: baseStyle, children: spans));
  }
}
