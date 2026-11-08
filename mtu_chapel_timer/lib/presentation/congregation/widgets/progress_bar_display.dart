import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/models/display_config.dart';
import '../../../domain/models/timer_snapshot.dart';

/// Clean, subtle progress bar displayed along the bottom of the public screen.
class ProgressBarDisplay extends StatelessWidget {
  final TimerSnapshot snapshot;
  final DisplayConfig config;

  const ProgressBarDisplay({
    super.key,
    required this.snapshot,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    if (!config.showProgressBar) return const SizedBox.shrink();

    final progress = snapshot.progress;
    final color = _resolveColor();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48.0, vertical: 24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 10,
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: color.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _resolveColor() {
    if (snapshot.isCompleted) return AppColors.critical;
    if (snapshot.isCritical) return AppColors.critical;
    if (snapshot.isWarning) return AppColors.warning;
    return AppColors.primaryLight;
  }
}
