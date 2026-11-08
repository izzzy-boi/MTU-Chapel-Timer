import 'package:flutter/material.dart';
import '../../../application/programme_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/models/chapel_event.dart';
import '../../../domain/models/timer_state.dart';
import 'event_edit_dialog.dart';

/// Interactive, drag-and-drop reorderable timeline of chapel service activities.
class EventTimeline extends StatelessWidget {
  final ProgrammeController controller;
  final Function(int) onStartEvent;

  const EventTimeline({
    super.key,
    required this.controller,
    required this.onStartEvent,
  });

  Future<void> _openEditDialog(BuildContext context, [ChapelEvent? event]) async {
    final updated = await showDialog<ChapelEvent>(
      context: context,
      builder: (ctx) => EventEditDialog(event: event),
    );

    if (updated != null) {
      if (event == null) {
        await controller.addEvent(
          title: updated.title,
          description: updated.description,
          durationSeconds: updated.durationSeconds,
          notes: updated.notes,
        );
      } else {
        await controller.updateEvent(updated);
      }
    }
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: const Text('Clear All Activities?'),
        content: const Text(
          'Are you sure you want to delete every activity from the timeline? This will empty the current programme.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.critical),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.clearAllEvents();
    }
  }

  @override
  Widget build(BuildContext context) {
    final events = controller.activeProgramme?.events ?? [];
    final activeIndex = controller.activeEventIndex;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.list_alt_rounded, size: 20, color: AppColors.primaryLight),
                    SizedBox(width: 8),
                    Text(
                      'Service Timeline',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimaryDark,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (events.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.delete_sweep_rounded, size: 20, color: AppColors.textMutedDark),
                        tooltip: 'Clear All Activities',
                        onPressed: () => _confirmClearAll(context),
                      ),
                    const SizedBox(width: 4),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add Activity'),
                      onPressed: () => _openEditDialog(context),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.darkBorder),

          // Reorderable Activity List
          Expanded(
            child: events.isEmpty
                ? const Center(
                    child: Text(
                      'No activities in this programme yet.\nClick "Add Activity" to begin.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textMutedDark),
                    ),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: events.length,
                    onReorderItem: controller.reorderEvents,
                    itemBuilder: (context, index) {
                      final event = events[index];
                      final isActive = index == activeIndex;

                      return _buildEventTile(
                        context: context,
                        key: ValueKey(event.id),
                        event: event,
                        index: index,
                        isActive: isActive,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventTile({
    required BuildContext context,
    required Key key,
    required ChapelEvent event,
    required int index,
    required bool isActive,
  }) {
    final statusColor = _resolveStatusColor(event.status, isActive);

    return Container(
      key: key,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.primary.withValues(alpha: 0.15)
            : AppColors.darkBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isActive ? AppColors.primary : AppColors.darkBorder.withValues(alpha: 0.5),
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.drag_indicator_rounded, size: 20, color: AppColors.textMutedDark),
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 14,
                backgroundColor: statusColor.withValues(alpha: 0.2),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  event.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                    color: isActive ? AppColors.textPrimaryDark : AppColors.textSecondaryDark,
                    decoration: event.status.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.darkSurfaceSubtle,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  event.readableDuration,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryDark,
                  ),
                ),
              ),
            ],
          ),
          subtitle: event.description.isNotEmpty
              ? Text(
                  event.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMutedDark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  isActive ? Icons.play_circle_filled_rounded : Icons.play_circle_outline_rounded,
                  size: 24,
                  color: isActive ? AppColors.success : AppColors.primaryLight,
                ),
                tooltip: 'Select & Start This Event',
                onPressed: () {
                  controller.selectEventByIndex(index);
                  onStartEvent(index);
                },
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, size: 20, color: AppColors.textSecondaryDark),
                color: AppColors.darkSurface,
                onSelected: (val) {
                  if (val == 'edit') {
                    _openEditDialog(context, event);
                  } else if (val == 'duplicate') {
                    controller.duplicateEvent(event.id);
                  } else if (val == 'delete') {
                    controller.deleteEvent(event.id);
                  }
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Edit Activity'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'duplicate',
                    child: Row(
                      children: [
                        Icon(Icons.copy_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Duplicate'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.critical),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: AppColors.critical)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          onTap: () {
            controller.selectEventByIndex(index);
          },
        ),
      ),
    );
  }

  Color _resolveStatusColor(EventStatus status, bool isActive) {
    if (isActive) return AppColors.primaryLight;
    switch (status) {
      case EventStatus.completed:
        return AppColors.success;
      case EventStatus.skipped:
        return AppColors.warning;
      case EventStatus.active:
        return AppColors.primaryLight;
      case EventStatus.upcoming:
        return AppColors.textSecondaryDark;
    }
  }
}
