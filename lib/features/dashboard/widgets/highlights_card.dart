import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/services/activity_service.dart';

/// HighlightsCard — Dashboard ki "Highlights" strip (Atoms style):
/// is week ki progress ek hi pebble card mein —
/// completed this week, current streak, best day.
///
/// Data: ActivityService.myCompletionCounts() (mere done tasks).
class HighlightsCard extends StatelessWidget {
  const HighlightsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<DateTime, int>>(
      stream: ActivityService.instance.myCompletionCounts(),
      builder: (context, snapshot) {
        final counts = snapshot.data ?? const {};
        final week = ActivityService.completedThisWeek(counts);
        final streak = ActivityService.currentStreak(counts);
        final best = ActivityService.bestDay(counts);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(28),
            boxShadow: AppColors.softShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: AppColors.accentGradient,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.insights_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Highlights',
                    style: TextStyle(
                      fontFamily: AppTextStyles.displayFont,
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _stat(
                    '$week',
                    'done this week',
                    Icons.check_circle_rounded,
                  ),
                  _divider(),
                  _stat(
                    '$streak',
                    streak == 1 ? 'day streak' : 'day streak',
                    Icons.local_fire_department_rounded,
                  ),
                  _divider(),
                  _stat(
                    best == null ? '—' : '${best.value}',
                    'best day tasks',
                    Icons.emoji_events_rounded,
                  ),
                ],
              ),
            ],
          ),
        )
            .animate()
            .fadeIn(duration: 400.ms)
            .slideY(begin: 0.08, curve: Curves.easeOut);
      },
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 38,
        margin: const EdgeInsets.symmetric(horizontal: 14),
        color: Colors.white.withValues(alpha: 0.15),
      );

  Widget _stat(String value, String label, IconData icon) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AppColors.accentLight),
              const SizedBox(width: 5),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: AppTextStyles.displayFont,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.65),
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }
}
