import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/models/display_config.dart';

/// Modal dialog for configuring congregation display themes, warning thresholds, and service policies.
class SettingsDialog extends StatefulWidget {
  final DisplayConfig config;
  final ValueChanged<DisplayConfig> onSave;

  const SettingsDialog({
    super.key,
    required this.config,
    required this.onSave,
  });

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  late TextEditingController _chapelNameController;
  late DisplayThemeMode _themeMode;
  late int _warningMinutes;
  late int _criticalMinutes;
  late bool _showProgressBar;
  late bool _showPausedIndicator;
  late bool _soundAlertEnabled;
  late bool _autoProgressNextEvent;

  @override
  void initState() {
    super.initState();
    final c = widget.config;
    _chapelNameController = TextEditingController(text: c.chapelName);
    _themeMode = c.themeMode;
    _warningMinutes = c.warningThresholdSeconds ~/ 60;
    _criticalMinutes = c.criticalThresholdSeconds ~/ 60;
    _showProgressBar = c.showProgressBar;
    _showPausedIndicator = c.showPausedIndicator;
    _soundAlertEnabled = c.soundAlertEnabled;
    _autoProgressNextEvent = c.autoProgressNextEvent;
  }

  @override
  void dispose() {
    _chapelNameController.dispose();
    super.dispose();
  }

  void _save() {
    final updated = widget.config.copyWith(
      chapelName: _chapelNameController.text.trim().isEmpty
          ? AppConstants.defaultChapelName
          : _chapelNameController.text.trim(),
      themeMode: _themeMode,
      warningThresholdSeconds: _warningMinutes * 60,
      criticalThresholdSeconds: _criticalMinutes * 60,
      showProgressBar: _showProgressBar,
      showPausedIndicator: _showPausedIndicator,
      soundAlertEnabled: _soundAlertEnabled,
      autoProgressNextEvent: _autoProgressNextEvent,
    );

    widget.onSave(updated);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.darkSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 680),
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
                      Icon(Icons.tune_rounded, color: AppColors.primaryLight, size: 24),
                      SizedBox(width: 10),
                      Text(
                        'Display & Service Settings',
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

              const SizedBox(height: 20),

              Expanded(
                child: ListView(
                  children: [
                    // Chapel Branding
                    TextField(
                      controller: _chapelNameController,
                      decoration: const InputDecoration(
                        labelText: 'Chapel / Church Branding Name',
                        hintText: 'e.g. MTU Chapel, Grace Sanctuary',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Display Theme Selector
                    const Text(
                      'Congregation Display Theme',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimaryDark),
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [
                        _buildThemeOption(
                          mode: DisplayThemeMode.dark,
                          title: 'Dark Theme',
                          desc: 'Black background, high contrast white text (Recommended for projectors)',
                        ),
                        const SizedBox(width: 12),
                        _buildThemeOption(
                          mode: DisplayThemeMode.light,
                          title: 'Light Theme',
                          desc: 'White background, dark text',
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Warning Thresholds
                    const Text(
                      'Visual Warning Thresholds',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimaryDark),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            decoration: const InputDecoration(
                              labelText: 'Amber Warning Threshold',
                              border: OutlineInputBorder(),
                            ),
                            initialValue: _warningMinutes,
                            dropdownColor: AppColors.darkSurface,
                            items: [1, 2, 3, 5, 10].map((m) {
                              return DropdownMenuItem(
                                value: m,
                                child: Text('$m min${m > 1 ? 's' : ''} remaining'),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _warningMinutes = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            decoration: const InputDecoration(
                              labelText: 'Red Critical Threshold',
                              border: OutlineInputBorder(),
                            ),
                            initialValue: _criticalMinutes,
                            dropdownColor: AppColors.darkSurface,
                            items: [1, 2, 3].map((m) {
                              return DropdownMenuItem(
                                value: m,
                                child: Text('$m min${m > 1 ? 's' : ''} remaining'),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _criticalMinutes = val);
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Toggles
                    SwitchListTile(
                      title: const Text('Automatic Progression'),
                      subtitle: const Text('Automatically advance to next activity when countdown hits 00:00:00'),
                      value: _autoProgressNextEvent,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) => setState(() => _autoProgressNextEvent = val),
                    ),
                    SwitchListTile(
                      title: const Text('Sound Alert on Completion'),
                      subtitle: const Text('Play system chime when activity time expires'),
                      value: _soundAlertEnabled,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) => setState(() => _soundAlertEnabled = val),
                    ),
                    SwitchListTile(
                      title: const Text('Show Progress Indicator'),
                      subtitle: const Text('Display smooth progress bar at bottom of public display'),
                      value: _showProgressBar,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) => setState(() => _showProgressBar = val),
                    ),
                    SwitchListTile(
                      title: const Text('Show Paused Badge'),
                      subtitle: const Text('Display "PAUSED" badge on public display when frozen'),
                      value: _showPausedIndicator,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) => setState(() => _showPausedIndicator = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    ),
                    onPressed: _save,
                    child: const Text('Apply & Save Settings'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeOption({
    required DisplayThemeMode mode,
    required String title,
    required String desc,
  }) {
    final isSelected = _themeMode == mode;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => _themeMode = mode),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.darkBackground,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.darkBorder,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimaryDark),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 18),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondaryDark),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
