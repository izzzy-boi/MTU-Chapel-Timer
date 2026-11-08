import 'package:flutter/material.dart';
import 'package:screen_retriever/screen_retriever.dart';
import '../../../application/timer_controller.dart';
import '../../../application/window_manager_service.dart';
import '../../../core/constants/app_colors.dart';

/// Control bar for managing the Congregation Display window and multi-monitor assignments.
class DisplayControlBar extends StatelessWidget {
  final TimerController timerController;
  final WindowManagerService windowService;

  const DisplayControlBar({
    super.key,
    required this.timerController,
    required this.windowService,
  });

  @override
  Widget build(BuildContext context) {
    final isOpen = windowService.isDisplayOpen;
    final displays = windowService.connectedDisplays;
    final targetDisplay = windowService.targetDisplay;
    final isFullscreen = windowService.isFullscreen;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 10,
        children: [
          // Public Display Status Indicator & Monitor Selector
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isOpen ? AppColors.success : AppColors.critical,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isOpen ? 'Display: ACTIVE' : 'Display: CLOSED',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isOpen ? AppColors.success : AppColors.textMutedDark,
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                'Target:',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondaryDark),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.darkBackground,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.darkBorder),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Display>(
                    value: displays.contains(targetDisplay) ? targetDisplay : null,
                    hint: Text(
                      displays.isEmpty ? 'Display 1 (Primary)' : 'Select Screen',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondaryDark),
                    ),
                    dropdownColor: AppColors.darkSurface,
                    items: displays.map((disp) {
                      final isPrimary = displays.indexOf(disp) == 0;
                      final index = displays.indexOf(disp) + 1;
                      return DropdownMenuItem<Display>(
                        value: disp,
                        child: Text(
                          'Screen $index ${isPrimary ? '(Primary)' : '(Ext)'}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textPrimaryDark),
                        ),
                      );
                    }).toList(),
                    onChanged: (newDisp) {
                      if (newDisp != null) {
                        windowService.setTargetDisplay(newDisp);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 18),
                tooltip: 'Refresh Monitor List',
                onPressed: () => windowService.refreshDisplays(),
              ),
            ],
          ),

          // Action Buttons: Fullscreen & Open/Close
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isOpen) ...[
                OutlinedButton.icon(
                  icon: Icon(
                    isFullscreen ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
                    size: 16,
                  ),
                  label: Text(isFullscreen ? 'Exit Fullscreen' : 'Fullscreen [F11]'),
                  onPressed: timerController.toggleDisplayFullscreen,
                ),
                const SizedBox(width: 10),
              ],
              if (isOpen)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.critical.withValues(alpha: 0.8),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 16),
                  label: const Text('Close Display'),
                  onPressed: timerController.closeDisplay,
                )
              else
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('OPEN DISPLAY WINDOW'),
                  onPressed: timerController.openDisplay,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
