import 'package:flutter/material.dart';
import 'package:flowva/core/constants/app_colors.dart';

class GroupAvatar extends StatelessWidget {
  final String name;
  final String? colorHex;
  final double size;

  const GroupAvatar({
    super.key,
    required this.name,
    this.colorHex,
    this.size = 48,
  });

  Color get _color {
    final hex = colorHex?.trim();
    if (hex == null || hex.isEmpty) return AppColors.accent;
    final cleaned = hex.replaceFirst('#', '');
    if (cleaned.length != 6) return AppColors.accent;
    final value = int.tryParse(cleaned, radix: 16);
    if (value == null) return AppColors.accent;
    return Color(0xFF000000 | value);
  }

  String get _initials {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) return words.first[0].toUpperCase();
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(size * 0.35),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.38,
          fontWeight: FontWeight.bold,
          fontFamily: 'Inter',
        ),
      ),
    );
  }
}
