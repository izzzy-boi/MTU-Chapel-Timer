import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/time_formatter.dart';
import '../../../domain/models/chapel_event.dart';

/// Modal dialog for creating or editing a chapel service activity.
class EventEditDialog extends StatefulWidget {
  final ChapelEvent? event;

  const EventEditDialog({super.key, this.event});

  @override
  State<EventEditDialog> createState() => _EventEditDialogState();
}

class _EventEditDialogState extends State<EventEditDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _notesController;

  int _hours = 0;
  int _minutes = 5;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    _titleController = TextEditingController(text: event?.title ?? '');
    _descController = TextEditingController(text: event?.description ?? '');
    _notesController = TextEditingController(text: event?.notes ?? '');

    if (event != null) {
      final totalSec = event.durationSeconds;
      _hours = totalSec ~/ 3600;
      _minutes = (totalSec % 3600) ~/ 60;
      _seconds = totalSec % 60;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final totalSeconds = TimeFormatter.componentsToSeconds(
      hours: _hours,
      minutes: _minutes,
      seconds: _seconds,
    );

    if (totalSeconds <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Duration must be greater than 0 seconds.'),
          backgroundColor: AppColors.critical,
        ),
      );
      return;
    }

    final updated = (widget.event ??
            ChapelEvent(
              id: 'evt-${DateTime.now().millisecondsSinceEpoch}',
              title: _titleController.text.trim(),
              durationSeconds: totalSeconds,
            ))
        .copyWith(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      durationSeconds: totalSeconds,
      notes: _notesController.text.trim(),
    );

    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.event != null;

    return Dialog(
      backgroundColor: AppColors.darkSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEditing ? 'Edit Activity' : 'Add New Activity',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimaryDark,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Title
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Activity Title *',
                    hintText: 'e.g. Opening Prayer, Choir Ministration, Sermon',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Title is required' : null,
                ),

                const SizedBox(height: 16),

                // Description
                TextFormField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    labelText: 'Description / Leader (Optional)',
                    hintText: 'e.g. Led by Pastor, Special song',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),

                // Duration Selector
                const Text(
                  'Allocated Duration *',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondaryDark,
                  ),
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: _buildDurationField(
                        label: 'Hours',
                        value: _hours,
                        max: 12,
                        onChanged: (v) => setState(() => _hours = v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDurationField(
                        label: 'Minutes',
                        value: _minutes,
                        max: 59,
                        onChanged: (v) => setState(() => _minutes = v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDurationField(
                        label: 'Seconds',
                        value: _seconds,
                        max: 59,
                        onChanged: (v) => setState(() => _seconds = v),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Private Operator Notes
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Private Operator Notes',
                    hintText: 'Instructions, microphone cues, timing reminders...',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 28),

                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 14),
                      ),
                      icon: const Icon(Icons.check_rounded, size: 20),
                      label: Text(isEditing ? 'Save Changes' : 'Add Activity'),
                      onPressed: _save,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDurationField({
    required String label,
    required int value,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.darkBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.textMutedDark,
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value.clamp(0, max),
              isExpanded: true,
              dropdownColor: AppColors.darkSurface,
              items: List.generate(
                max + 1,
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(
                    i.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryDark,
                    ),
                  ),
                ),
              ),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}
