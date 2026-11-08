import 'package:flutter/material.dart';
import '../../application/programme_controller.dart';
import '../../application/timer_controller.dart';
import '../../application/window_manager_service.dart';
import '../../core/constants/app_colors.dart';
import '../settings/settings_dialog.dart';
import 'widgets/active_timer_card.dart';
import 'widgets/display_control_bar.dart';
import 'widgets/event_timeline.dart';
import 'widgets/notes_panel.dart';
import 'widgets/operator_sidebar.dart';
import 'widgets/programme_manager_dialog.dart';
import 'widgets/service_header.dart';
import 'widgets/shortcut_manager_wrapper.dart';

/// Main Operator Dashboard screen for managing the live chapel service.
class OperatorDashboardScreen extends StatefulWidget {
  final TimerController timerController;
  final ProgrammeController programmeController;
  final WindowManagerService windowManagerService;

  const OperatorDashboardScreen({
    super.key,
    required this.timerController,
    required this.programmeController,
    required this.windowManagerService,
  });

  @override
  State<OperatorDashboardScreen> createState() => _OperatorDashboardScreenState();
}

class _OperatorDashboardScreenState extends State<OperatorDashboardScreen> {
  OperatorNavTab _selectedTab = OperatorNavTab.dashboard;

  @override
  void initState() {
    super.initState();
    // Refresh connected monitors on startup
    widget.windowManagerService.refreshDisplays();
  }

  void _onTabSelected(OperatorNavTab tab) {
    if (tab == OperatorNavTab.programmes) {
      _openProgrammeManager();
    } else if (tab == OperatorNavTab.settings) {
      _openSettings();
    } else {
      setState(() => _selectedTab = tab);
    }
  }

  void _openProgrammeManager() {
    showDialog(
      context: context,
      builder: (ctx) => ProgrammeManagerDialog(
        controller: widget.programmeController,
      ),
    );
  }

  void _openSettings() {
    showDialog(
      context: context,
      builder: (ctx) => SettingsDialog(
        config: widget.timerController.displayConfig,
        onSave: (newConfig) {
          widget.timerController.updateDisplayConfig(newConfig);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ShortcutManagerWrapper(
      controller: widget.timerController,
      child: Scaffold(
        backgroundColor: AppColors.darkBackground,
        body: Row(
          children: [
            // Left Navigation Sidebar
            OperatorSidebar(
              currentTab: _selectedTab,
              onTabSelected: _onTabSelected,
              isDisplayOpen: widget.windowManagerService.isDisplayOpen,
            ),

            // Main Content Area
            Expanded(
              child: Column(
                children: [
                  // Top Metrics Header
                  ServiceHeader(
                    programmeController: widget.programmeController,
                    timerController: widget.timerController,
                    onManageProgrammes: _openProgrammeManager,
                  ),

                  // Display Controls Sub-bar
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20, top: 16),
                    child: DisplayControlBar(
                      timerController: widget.timerController,
                      windowService: widget.windowManagerService,
                    ),
                  ),

                  // Core Dashboard Grid (Timeline & Active Timer | Notes Panel)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Center Column: Active Timer Hero + Timeline
                          Expanded(
                            flex: 6,
                            child: Column(
                              children: [
                                // Active Timer Hero Card
                                ActiveTimerCard(
                                  controller: widget.timerController,
                                ),
                                const SizedBox(height: 10),

                                // Drag-and-drop Reorderable Event Timeline
                                Expanded(
                                  child: EventTimeline(
                                    controller: widget.programmeController,
                                    onStartEvent: (index) {
                                      widget.timerController.startEventByIndex(index);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 16),

                          // Right Column: Notes & Run-sheet
                          Expanded(
                            flex: 4,
                            child: NotesPanel(
                              controller: widget.programmeController,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
