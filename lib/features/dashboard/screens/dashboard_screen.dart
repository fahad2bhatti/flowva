import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/workload_chart.dart';
import '../widgets/highlights_card.dart';
import '../widgets/deadline_calendar.dart';
import '../../../shared/components/empty_state.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class DashboardScreen extends StatefulWidget {
  final String groupId;

  const DashboardScreen({super.key, required this.groupId});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late DashboardController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DashboardController();
    _controller.loadDashboard(widget.groupId);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Consumer<DashboardController>(
        builder: (context, ctrl, _) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: _buildAppBar(ctrl),
            body: ctrl.isLoading
                ? _buildShimmer()
                : RefreshIndicator(
              color: AppColors.accent,
              backgroundColor: AppColors.surface,
              onRefresh: () =>
                  ctrl.loadDashboard(widget.groupId),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Highlights (my activity — Atoms-style dark card)
                  const HighlightsCard(),
                  const SizedBox(height: 24),

                  // Summary cards
                  _buildSummaryCards(ctrl)
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.08, end: 0, curve: Curves.easeOut),
                  const SizedBox(height: 24),

                  // Streak
                  if (ctrl.streak > 0) ...[
                    _buildStreakCard(ctrl.streak)
                        .animate(delay: 60.ms)
                        .fadeIn(duration: 400.ms)
                        .slideY(begin: 0.08, end: 0, curve: Curves.easeOut),
                    const SizedBox(height: 24),
                  ],

                  // Workload chart
                  _buildSection(
                    title: 'Member workload',
                    card: true,
                    child: WorkloadChart(
                        data: ctrl.memberWorkload),
                  )
                      .animate(delay: 120.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.08, end: 0, curve: Curves.easeOut),
                  const SizedBox(height: 24),

                  // Deadline calendar
                  _buildSection(
                    title: 'Upcoming deadlines',
                    child: DeadlineCalendar(
                        deadlines: ctrl.upcomingDeadlines),
                  )
                      .animate(delay: 180.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.08, end: 0, curve: Curves.easeOut),
                  const SizedBox(height: 24),

                  // Upcoming tasks list
                  _buildSection(
                    title: 'Due soon',
                    child: ctrl.upcomingDeadlines.isEmpty
                        ? FlowvaEmptyState(
                        type: EmptyStateType.noTasks)
                        : Column(
                      children: ctrl.upcomingDeadlines
                          .map((t) =>
                          _buildTaskRow(t))
                          .toList(),
                    ),
                  )
                      .animate(delay: 240.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.08, end: 0, curve: Curves.easeOut),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(DashboardController ctrl) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      title: Text(
        'Dashboard',
        style: AppTextStyles.headline.copyWith(fontSize: 22),
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      actions: [
        PopupMenuButton<String>(
          color: AppColors.surface,
          icon: const Icon(Icons.tune_rounded,
              color: AppColors.textSecondary),
          onSelected: ctrl.setRange,
          itemBuilder: (_) => [
            'This Week',
            'This Month',
            'All Time',
          ]
              .map((r) => PopupMenuItem(
            value: r,
            child: Text(r,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13)),
          ))
              .toList(),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
    );
  }

  Widget _buildSummaryCards(DashboardController ctrl) {
    return Row(
      children: [
        _buildSummaryCard('Done', ctrl.tasksDone,
            Icons.check_circle_rounded, AppColors.success),
        const SizedBox(width: 8),
        _buildSummaryCard('In Progress', ctrl.tasksInProgress,
            Icons.pending_rounded, AppColors.warning),
        const SizedBox(width: 8),
        _buildSummaryCard('Overdue', ctrl.tasksOverdue,
            Icons.warning_rounded, AppColors.error),
        const SizedBox(width: 8),
        _buildSummaryCard('Active', ctrl.membersActive,
            Icons.people_rounded, AppColors.accent),
      ],
    );
  }

  Widget _buildSummaryCard(
      String label, int value, IconData icon, Color color) {
    return Expanded(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.toDouble()),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOut,
        builder: (_, val, _) => Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 8, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: AppColors.softShadow,
          ),
          child: Column(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 17),
              ),
              const SizedBox(height: 8),
              Text(
                '${val.toInt()}',
                style: AppTextStyles.statNumber.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 2),
              Text(
                label.toUpperCase(),
                style: AppTextStyles.label.copyWith(
                  fontSize: 8.5,
                  letterSpacing: 0.6,
                  color: AppColors.textMuted,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStreakCard(int streak) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.accentGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.bolt_rounded,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$streak day streak!',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const Text(
                'Keep completing tasks to maintain it',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
      {required String title, required Widget child, bool card = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.headlineSmall,
        ),
        const SizedBox(height: 12),
        if (card)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
              boxShadow: AppColors.softShadow,
            ),
            child: child,
          )
        else
          child,
      ],
    );
  }

  Widget _buildTaskRow(Map<String, dynamic> task) {
    final due = task['dueDate'];
    String dueText = '';
    if (due != null) {
      final date = (due as dynamic).toDate() as DateTime;
      final diff = date.difference(DateTime.now()).inDays;
      dueText = diff == 0
          ? 'Today'
          : diff == 1
          ? 'Tomorrow'
          : 'In $diff days';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              task['title'] ?? 'Untitled',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            dueText,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: 5,
      itemBuilder: (_, _) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 80,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }
}