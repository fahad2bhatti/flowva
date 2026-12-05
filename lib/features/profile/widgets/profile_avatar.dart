import 'package:flutter/material.dart';
import 'package:flowva/core/constants/app_colors.dart';

class ProfileAvatar extends StatelessWidget {
  final String name;
  final String photoUrl;
  final double size;
  final bool isOnline;
  final bool showOnlineDot;

  const ProfileAvatar({
    super.key,
    required this.name,
    this.photoUrl = '',
    this.size = 48,
    this.isOnline = false,
    this.showOnlineDot = false,
  });

  String get _initial => name.isNotEmpty ? name[0].toUpperCase() : '?';

  @override
  Widget build(BuildContext context) {
    final dotSize = size * 0.28;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: size / 2,
            backgroundColor: AppColors.card,
            backgroundImage: photoUrl.isNotEmpty
                ? NetworkImage(photoUrl)
                : null,
            child: photoUrl.isEmpty
                ? Text(
                    _initial,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: size * 0.4,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Inter',
                    ),
                  )
                : null,
          ),
          if (showOnlineDot)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: dotSize,
                height: dotSize,
                decoration: BoxDecoration(
                  color: isOnline ? AppColors.success : AppColors.textMuted,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
