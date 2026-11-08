import 'package:flutter/material.dart';
import '../../../application/programme_controller.dart';
import '../../../core/constants/app_colors.dart';

/// Right-hand notes panel providing event-specific notes and general service notes.
class NotesPanel extends StatefulWidget {
  final ProgrammeController controller;

  const NotesPanel({super.key, required this.controller});

  @override
  State<NotesPanel> createState() => _NotesPanelState();
}

class _NotesPanelState extends State<NotesPanel> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _eventNotesController;
  late TextEditingController _generalNotesController;

  String? _lastTrackedEventId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final active = widget.controller.activeEvent;
    _lastTrackedEventId = active?.id;
    _eventNotesController = TextEditingController(text: active?.notes ?? '');
    _generalNotesController = TextEditingController(
      text: widget.controller.activeProgramme?.generalNotes ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant NotesPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final active = widget.controller.activeEvent;

    // If active event changed, update the text without losing user edits
    if (active != null && active.id != _lastTrackedEventId) {
      _lastTrackedEventId = active.id;
      _eventNotesController.text = active.notes;
    } else if (active == null && _lastTrackedEventId != null) {
      _lastTrackedEventId = null;
      _eventNotesController.text = '';
    }

    // If programme general notes changed externally
    final general = widget.controller.activeProgramme?.generalNotes ?? '';
    if (_generalNotesController.text != general && !widget.controller.isSavingNotes) {
      _generalNotesController.text = general;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _eventNotesController.dispose();
    _generalNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeEvent = widget.controller.activeEvent;
    final isSaving = widget.controller.isSavingNotes;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with Tabs and Autosave Indicator
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    indicatorColor: AppColors.primary,
                    labelColor: AppColors.textPrimaryDark,
                    unselectedLabelColor: AppColors.textMutedDark,
                    tabs: const [
                      Tab(text: 'Activity Notes'),
                      Tab(text: 'General Service Notes'),
                    ],
                  ),
                ),
                // Autosave status pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSaving
                        ? AppColors.warning.withValues(alpha: 0.15)
                        : AppColors.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSaving ? Icons.sync_rounded : Icons.cloud_done_outlined,
                        size: 13,
                        color: isSaving ? AppColors.warning : AppColors.success,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isSaving ? 'Saving...' : 'Saved',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isSaving ? AppColors.warning : AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.darkBorder),

          // Tab views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Event-specific notes
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notes for: ${activeEvent?.title ?? "No event selected"}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: TextField(
                          controller: _eventNotesController,
                          maxLines: null,
                          expands: true,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimaryDark,
                            height: 1.5,
                          ),
                          decoration: const InputDecoration(
                            hintText:
                                'Write private instructions for this activity...\n(These will NEVER appear on the congregation screen)',
                            hintStyle: TextStyle(color: AppColors.textMutedDark),
                            border: InputBorder.none,
                          ),
                          onChanged: (text) {
                            if (activeEvent != null) {
                              widget.controller.updateEventNotes(activeEvent.id, text);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // General Service Notes
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'General Service Notes & Run-sheet reminders:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: TextField(
                          controller: _generalNotesController,
                          maxLines: null,
                          expands: true,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimaryDark,
                            height: 1.5,
                          ),
                          decoration: const InputDecoration(
                            hintText:
                                'General service instructions, guest speaker notices, announcements, media links...\n(Completely private to the operator)',
                            hintStyle: TextStyle(color: AppColors.textMutedDark),
                            border: InputBorder.none,
                          ),
                          onChanged: (text) {
                            widget.controller.updateGeneralNotes(text);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
