import 'package:flutter/material.dart';
import '../../../application/programme_controller.dart';
import '../../../application/timer_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/models/timer_state.dart';

/// Top metric header bar for the Operator Dashboard.
class ServiceHeader extends StatelessWidget {
  final ProgrammeController programmeController;
  final TimerController timerController;
  final VoidCallback onManageProgrammes;

  const ServiceHeader({
    super.key,
    required this.programmeController,
    required this.timerController,
    required this.onManageProgrammes,
  });

  @override
  Widget build(BuildContext context) {
    final programme = programmeController.activeProgramme;
    final snapshot = timerController.snapshot;
    final state = timerController.state;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.darkSurface,
        border: Border(bottom: BorderSide(color: AppColors.darkBorder, width: 1)),
      ),
      child: Row(
        children: [
          // Programme Title & Selector
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        programme?.name ?? 'No Programme Loaded',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryDark,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      icon: const Icon(Icons.folder_open_outlined, size: 18),
                      tooltip: 'Switch / Manage Programmes',
                      color: AppColors.primaryLight,
                      onPressed: onManageProgrammes,
                    ),
                  ],
                ),
                Text(
                  'Active Event: ${snapshot.eventTitle}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondaryDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Programme Metrics Counters (Wrapped in Flexible Row)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMetricBadge(
                label: 'Total',
                value: programme?.formattedTotalDuration ?? '0 min',
                icon: Icons.access_time_rounded,
              ),
              const SizedBox(width: 10),
              _buildMetricBadge(
                label: 'Done',
                value: '${programme?.completedEventsCount ?? 0}',
                icon: Icons.check_circle_outline_rounded,
                valueColor: AppColors.success,
              ),
              const SizedBox(width: 10),
              _buildMetricBadge(
                label: 'Next',
                value: '${programme?.upcomingEventsCount ?? 0}',
                icon: Icons.schedule_rounded,
                valueColor: AppColors.info,
              ),
              const SizedBox(width: 16),
              // Live State Indicator
              _buildStatusChip(state),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBadge({
    required String label,
    required String value,
    required IconData icon,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.darkBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondaryDark),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 9,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMutedDark,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: valueColor ?? AppColors.textPrimaryDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(TimerState state) {
    Color bg;
    Color border;
    IconData icon;

    switch (state) {
      case TimerState.running:
        bg = AppColors.success.withValues(alpha: 0.2);
        border = AppColors.success;
        icon = Icons.play_arrow_rounded;
        break;
      case TimerState.paused:
        bg = AppColors.warning.withValues(alpha: 0.2);
        border = AppColors.warning;
        icon = Icons.pause_rounded;
        break;
      case TimerState.completed:
        bg = AppColors.critical.withValues(alpha: 0.2);
        border = AppColors.critical;
        icon = Icons.alarm_on_rounded;
        break;
      case TimerState.idle:
        bg = AppColors.darkSurfaceSubtle;
        border = AppColors.darkBorder;
        icon = Icons.stop_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: border),
          const SizedBox(width: 6),
          Text(
            state.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: border,
            ),
          ),
        ],
      ),
    );
  }
}
