import 'package:flutter/material.dart';
import '../../../application/timer_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/models/timer_state.dart';

/// Central hero card displaying the live countdown and primary playback controls.
class ActiveTimerCard extends StatelessWidget {
  final TimerController controller;

  const ActiveTimerCard({
    super.key,
    required this.controller,
  });

  Future<void> _handleReset(BuildContext context) async {
    if (controller.state == TimerState.running) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.darkSurface,
          title: const Text('Reset Running Timer?'),
          content: const Text(
            'The timer is currently running. Are you sure you want to restore it to the original duration?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.critical),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Reset Timer'),
            ),
          ],
        ),
      );

      if (confirm == true) {
        controller.resetTimer();
      }
    } else {
      controller.resetTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = controller.snapshot;
    final state = controller.state;
    final timerColor = _resolveTimerColor(snapshot);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: snapshot.isCritical
              ? AppColors.critical.withValues(alpha: 0.6)
              : (snapshot.isWarning
                  ? AppColors.warning.withValues(alpha: 0.5)
                  : AppColors.darkBorder),
          width: snapshot.isCritical || snapshot.isWarning ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Event Title & Total Duration
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  snapshot.eventTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.darkBackground,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Allocated: ${snapshot.totalDurationSeconds ~/ 60}m ${snapshot.totalDurationSeconds % 60}s',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondaryDark,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          // Large Timer Counter
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              snapshot.formattedRemaining,
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 52,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
                color: timerColor,
              ),
            ),
          ),

          if (snapshot.isCompleted) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.critical.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.critical, width: 2),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer_off_rounded, color: AppColors.critical, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'TIME IS UP',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                      color: AppColors.critical,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 4),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 5,
              child: LinearProgressIndicator(
                value: snapshot.progress,
                backgroundColor: AppColors.darkBackground,
                valueColor: AlwaysStoppedAnimation<Color>(timerColor),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Primary Controls Bar (Wrapped for responsive desktop layouts)
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              // Previous Event
              IconButton.filledTonal(
                icon: const Icon(Icons.skip_previous_rounded),
                iconSize: 24,
                tooltip: 'Previous Event [P]',
                onPressed: controller.previousEvent,
              ),

              // Start / Pause / Resume
              if (state == TimerState.running)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warning,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.pause_rounded, size: 24),
                  label: const Text(
                    'PAUSE',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  onPressed: controller.pauseTimer,
                )
              else if (state == TimerState.paused)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 24),
                  label: const Text(
                    'RESUME',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  onPressed: controller.resumeTimer,
                )
              else if (state == TimerState.completed)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.critical,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.replay_rounded, size: 24),
                  label: const Text(
                    'RESTART',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  onPressed: controller.startTimer,
                )
              else
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 24),
                  label: const Text(
                    'START TIMER',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  onPressed: controller.startTimer,
                ),

              // Reset
              IconButton.filledTonal(
                icon: const Icon(Icons.refresh_rounded),
                iconSize: 24,
                tooltip: 'Reset Timer [R]',
                onPressed: () => _handleReset(context),
              ),

              // Next Event
              IconButton.filledTonal(
                icon: const Icon(Icons.skip_next_rounded),
                iconSize: 24,
                tooltip: 'Next Event [N]',
                onPressed: () => controller.nextEvent(),
              ),

              // Skip Current Event
              OutlinedButton.icon(
                icon: const Icon(Icons.fast_forward_rounded, size: 16),
                label: const Text('Skip'),
                onPressed: controller.skipEvent,
              ),

              // Stop Service
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.critical,
                ),
                icon: const Icon(Icons.stop_rounded, size: 16),
                label: const Text('Stop Service'),
                onPressed: controller.stopService,
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.darkBorder),
          const SizedBox(height: 8),

          // Real-time Timer Extension (Add Minutes Option)
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.more_time_rounded, size: 16, color: AppColors.primaryLight),
                  SizedBox(width: 6),
                  Text(
                    'Extend Time:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondaryDark,
                    ),
                  ),
                ],
              ),
              _buildAddTimeChip(context, '+1m', 1),
              _buildAddTimeChip(context, '+2m', 2),
              _buildAddTimeChip(context, '+5m', 5),
              _buildAddTimeChip(context, '+10m', 10),
              _buildCustomAddTimeButton(context),
            ],
          ),

          const SizedBox(height: 8),

          // Shortcut helper legends
          const Center(
            child: Text(
              'Shortcuts: [Space] Start/Pause • [R] Reset • [N] Next • [P] Prev • [F11] Fullscreen Display',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textMutedDark,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddTimeChip(BuildContext context, String label, int minutes) {
    return ActionChip(
      backgroundColor: AppColors.darkBackground,
      side: const BorderSide(color: AppColors.darkBorder),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryLight,
        ),
      ),
      onPressed: () {
        controller.addAdditionalMinutes(minutes);
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added +$minutes min to ${controller.snapshot.eventTitle}'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  Widget _buildCustomAddTimeButton(BuildContext context) {
    return ActionChip(
      backgroundColor: AppColors.darkBackground,
      side: const BorderSide(color: AppColors.primary, width: 1.2),
      avatar: const Icon(Icons.add_rounded, size: 14, color: AppColors.primaryLight),
      label: const Text(
        '+ Custom...',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimaryDark,
        ),
      ),
      onPressed: () => _openCustomAddMinutesDialog(context),
    );
  }

  Future<void> _openCustomAddMinutesDialog(BuildContext context) async {
    final textController = TextEditingController();
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: const Row(
          children: [
            Icon(Icons.more_time_rounded, color: AppColors.primaryLight),
            SizedBox(width: 8),
            Text('Extend Time Session'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter additional minutes to add to "${controller.snapshot.eventTitle}":',
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondaryDark),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: textController,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Additional Minutes',
                hintText: 'e.g. 7',
                suffixText: 'mins',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (val) {
                final mins = int.tryParse(val.trim());
                if (mins != null && mins > 0) {
                  Navigator.of(ctx).pop(mins);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final mins = int.tryParse(textController.text.trim());
              if (mins != null && mins > 0) {
                Navigator.of(ctx).pop(mins);
              }
            },
            child: const Text('Add Minutes'),
          ),
        ],
      ),
    );

    if (result != null && result > 0) {
      controller.addAdditionalMinutes(result);
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added +$result min to ${controller.snapshot.eventTitle}'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Color _resolveTimerColor(dynamic snapshot) {
    if (snapshot.isCompleted) return AppColors.critical;
    if (snapshot.isCritical) return AppColors.critical;
    if (snapshot.isWarning) return AppColors.warning;
    return AppColors.textPrimaryDark;
  }
}
