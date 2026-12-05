import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// GitHub-style contribution heatmap — completed tasks per day in
/// green shades. Shown on the Profile screen below the stats card.
///
/// Pure widget: data comes from outside (ActivityService); this only
/// renders the grid. Weeks are columns, days are rows
/// (Sunday → Saturday, like GitHub).
class ActivityHeatmap extends StatelessWidget {
  final Map<DateTime, int> counts;
  final int weeks;
  final ValueChanged<DateTime>? onDayTap;

  const ActivityHeatmap({
    super.key,
    required this.counts,
    this.weeks = 18,
    this.onDayTap,
  });

  static const double _cell = 12;
  static const double _gap = 3;

  Color _colorFor(int count) {
    if (count <= 0) return const Color(0xFFEDE8DF); // warm empty
    if (count == 1) return const Color(0xFFB7E4C7);
    if (count == 2) return const Color(0xFF74C69D);
    if (count == 3) return const Color(0xFF40916C);
    return const Color(0xFF2D6A4F);
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);
    // Last day of the grid: Saturday of the current week
    final endDay = todayKey.add(Duration(days: 6 - todayKey.weekday % 7));
    final startDay = endDay.subtract(Duration(days: weeks * 7 - 1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(weeks, (week) {
              return Padding(
                padding: const EdgeInsets.only(right: _gap),
                child: Column(
                  children: List.generate(7, (row) {
                    final day = startDay.add(Duration(days: week * 7 + row));
                    final isFuture = day.isAfter(todayKey);
                    final count = isFuture
                        ? 0
                        : counts[DateTime(day.year, day.month, day.day)] ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: _gap),
                      child: GestureDetector(
                        onTap: isFuture
                            ? null
                            : () => onDayTap?.call(
                                  DateTime(day.year, day.month, day.day),
                                ),
                        child: Container(
                          width: _cell,
                          height: _cell,
                          decoration: BoxDecoration(
                            color: isFuture
                                ? Colors.transparent
                                : _colorFor(count),
                            borderRadius: BorderRadius.circular(3),
                            border: day == todayKey
                                ? Border.all(
                                    color: AppColors.ink,
                                    width: 1.2,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Text(
              'Less',
              style: TextStyle(
                fontSize: 10,
                color: AppColors.textMuted,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(width: 4),
            for (final c in [0, 1, 2, 3, 4])
              Padding(
                padding: const EdgeInsets.only(right: 3),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _colorFor(c),
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                ),
              ),
            const SizedBox(width: 2),
            const Text(
              'More',
              style: TextStyle(
                fontSize: 10,
                color: AppColors.textMuted,
                fontFamily: 'Inter',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
