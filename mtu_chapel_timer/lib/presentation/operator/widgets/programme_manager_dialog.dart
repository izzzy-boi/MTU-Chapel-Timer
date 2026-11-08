import 'package:flutter/material.dart';
import '../../../application/programme_controller.dart';
import '../../../core/constants/app_colors.dart';

/// Modal dialog for browsing, creating, duplicating, and switching service programmes.
class ProgrammeManagerDialog extends StatefulWidget {
  final ProgrammeController controller;

  const ProgrammeManagerDialog({super.key, required this.controller});

  @override
  State<ProgrammeManagerDialog> createState() => _ProgrammeManagerDialogState();
}

class _ProgrammeManagerDialogState extends State<ProgrammeManagerDialog> {
  final _newProgController = TextEditingController();

  @override
  void dispose() {
    _newProgController.dispose();
    super.dispose();
  }

  Future<void> _createNewProgramme(BuildContext context) async {
    _newProgController.clear();
    final nav = Navigator.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: const Text('Create New Programme'),
        content: TextField(
          controller: _newProgController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Programme Name',
            hintText: 'e.g. Wednesday Midweek Service',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = _newProgController.text.trim();
              if (text.isNotEmpty) {
                Navigator.of(ctx).pop(text);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      await widget.controller.createNewProgramme(name);
      if (mounted) {
        nav.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final programmes = widget.controller.allProgrammes;
    final activeId = widget.controller.activeProgramme?.id;

    return Dialog(
      backgroundColor: AppColors.darkSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 600),
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.folder_shared_rounded, color: AppColors.primaryLight, size: 24),
                      SizedBox(width: 10),
                      Text(
                        'Saved Service Programmes',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryDark,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Action buttons bar
              Row(
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('New Programme'),
                    onPressed: () => _createNewProgramme(context),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.copy_all_rounded, size: 18),
                    label: const Text('Duplicate Current'),
                    onPressed: () async {
                      final nav = Navigator.of(context);
                      await widget.controller.duplicateCurrentProgramme();
                      if (mounted) nav.pop();
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Divider(color: AppColors.darkBorder),
              const SizedBox(height: 8),

              // Programme list
              Expanded(
                child: ListView.separated(
                  itemCount: programmes.length,
                  separatorBuilder: (ctx, idx) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final prog = programmes[index];
                    final isActive = prog.id == activeId;

                    return Container(
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.primary.withValues(alpha: 0.15)
                            : AppColors.darkBackground,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isActive ? AppColors.primary : AppColors.darkBorder,
                          width: isActive ? 1.5 : 1,
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isActive ? AppColors.primary : AppColors.darkSurfaceSubtle,
                          child: Icon(
                            prog.isTemplate ? Icons.dashboard_customize_rounded : Icons.event_note_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              prog.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                                color: AppColors.textPrimaryDark,
                              ),
                            ),
                            if (isActive) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'ACTIVE',
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Text(
                          '${prog.events.length} activities • Total: ${prog.formattedTotalDuration}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondaryDark),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!isActive)
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.darkSurfaceSubtle,
                                  foregroundColor: AppColors.textPrimaryDark,
                                ),
                                child: const Text('Load'),
                                onPressed: () async {
                                  final nav = Navigator.of(context);
                                  await widget.controller.selectProgramme(prog.id);
                                  if (mounted) nav.pop();
                                },
                              ),
                            if (programmes.length > 1) ...[
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.critical, size: 20),
                                tooltip: 'Delete Programme',
                                onPressed: () async {
                                  await widget.controller.deleteProgramme(prog.id);
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
