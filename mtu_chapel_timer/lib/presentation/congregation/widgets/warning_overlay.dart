import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/models/timer_snapshot.dart';

/// Subtle ambient edge illumination when time enters warning or critical thresholds.
class WarningOverlay extends StatelessWidget {
  final TimerSnapshot snapshot;
  final Widget child;

  const WarningOverlay({
    super.key,
    required this.snapshot,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    Color? borderColor;
    if (snapshot.isCompleted) {
      borderColor = AppColors.critical.withValues(alpha: 0.6);
    } else if (snapshot.isCritical) {
      borderColor = AppColors.critical.withValues(alpha: 0.4);
    } else if (snapshot.isWarning) {
      borderColor = AppColors.warning.withValues(alpha: 0.3);
    }

    return Container(
      decoration: BoxDecoration(
        border: borderColor != null
            ? Border.all(color: borderColor, width: 8)
            : null,
      ),
      child: child,
    );
  }
}
