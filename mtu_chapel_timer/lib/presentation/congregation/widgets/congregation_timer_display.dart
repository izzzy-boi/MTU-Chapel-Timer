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

        // Extremely Large Countdown
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              snapshot.formattedRemaining,
              style: TextStyle(
                fontFamily: 'Courier', // Monospace for solid zero-jitter width
                fontSize: 160,
                fontWeight: FontWeight.bold,
                letterSpacing: 4.0,
                color: color,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Status Badge (PAUSED / TIME UP)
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
        else if (snapshot.isCompleted)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.critical.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppColors.critical, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.critical.withValues(alpha: 0.5),
                  blurRadius: 18,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.timer_off_rounded, color: AppColors.critical, size: 32),
                SizedBox(width: 12),
                Text(
                  'TIME IS UP',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.5,
                    color: AppColors.critical,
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
