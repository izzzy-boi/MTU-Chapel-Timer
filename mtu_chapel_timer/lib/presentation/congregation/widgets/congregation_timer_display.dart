import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/models/display_config.dart';
import '../../../domain/models/timer_snapshot.dart';

/// Massive high-contrast countdown timer widget designed for projection.
class CongregationTimerDisplay extends StatelessWidget {
  final TimerSnapshot snapshot;
  final DisplayConfig config;

  const CongregationTimerDisplay({
    super.key,
    required this.snapshot,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    final color = _resolveTimerColor();

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Event Title (Clear and prominent)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Text(
            snapshot.eventTitle.toUpperCase(),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.0,
              color: color.withValues(alpha: 0.85),
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        const SizedBox(height: 24),

        // Extremely Large Countdown or Big Bold TIME IS UP
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              snapshot.isCompleted ? 'TIME IS UP' : snapshot.formattedRemaining,
              style: TextStyle(
                fontFamily: snapshot.isCompleted ? null : 'Courier', // Clean modern font for words, monospace for digits
                fontSize: 160,
                fontWeight: FontWeight.w900,
                letterSpacing: snapshot.isCompleted ? 6.0 : 4.0,
                color: color,
                shadows: [
                  Shadow(
                    color: (snapshot.isCompleted ? AppColors.critical : Colors.black)
                        .withValues(alpha: 0.5),
                    blurRadius: snapshot.isCompleted ? 24 : 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Status Badge (PAUSED / Balanced Spacer)
        if (snapshot.timerState.isPaused && config.showPausedIndicator)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppColors.warning, width: 2),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.pause_circle_outline, color: AppColors.warning, size: 28),
                SizedBox(width: 8),
                Text(
                  'PAUSED',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),
          )
        else
          const SizedBox(height: 48), // Keep layout balanced
      ],
    );
  }

  Color _resolveTimerColor() {
    if (snapshot.isCompleted) {
      return AppColors.critical;
    }
    if (snapshot.isCritical) {
      return AppColors.critical;
    }
    if (snapshot.isWarning) {
      return AppColors.warning;
    }

    if (config.themeMode.isLight) {
      return AppColors.congregationLightText;
    } else if (config.themeMode.isCustom) {
      return config.customTextColor;
    } else {
      return AppColors.congregationDarkText;
    }
  }
}
