import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/models/display_config.dart';
import '../../domain/models/timer_snapshot.dart';
import 'widgets/congregation_timer_display.dart';
import 'widgets/progress_bar_display.dart';
import 'widgets/warning_overlay.dart';

/// Screen rendered on the secondary desktop window for congregation viewing.
class CongregationDisplayScreen extends StatefulWidget {
  final TimerSnapshot snapshot;
  final DisplayConfig config;

  const CongregationDisplayScreen({
    super.key,
    required this.snapshot,
    required this.config,
  });

  @override
  State<CongregationDisplayScreen> createState() =>
      _CongregationDisplayScreenState();
}

class _CongregationDisplayScreenState extends State<CongregationDisplayScreen> {
  final FocusNode _focusNode = FocusNode();
  bool _isFullscreen = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _focusNode.dispose();
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.f11) {
        _toggleFullscreen();
        return true;
      } else if (event.logicalKey == LogicalKeyboardKey.escape && _isFullscreen) {
        _setFullscreen(false);
        return true;
      }
    }
    return false;
  }

  Future<void> _toggleFullscreen() async {
    _setFullscreen(!_isFullscreen);
  }

  Future<void> _setFullscreen(bool fullscreen) async {
    try {
      await windowManager.setFullScreen(fullscreen);
      setState(() {
        _isFullscreen = fullscreen;
      });
    } catch (_) {}
  }

  Color _resolveBackgroundColor() {
    if (widget.config.themeMode.isLight) {
      return AppColors.congregationLightBg;
    } else if (widget.config.themeMode.isCustom) {
      return widget.config.customBgColor;
    } else {
      return AppColors.congregationDarkBg;
    }
  }

  Color _resolveBrandingColor() {
    if (widget.config.themeMode.isLight) {
      return AppColors.textSecondaryLight;
    } else {
      return AppColors.textSecondaryDark;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _resolveBackgroundColor();
    final brandingColor = _resolveBrandingColor();

    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: bgColor,
        body: WarningOverlay(
          snapshot: widget.snapshot,
          child: SafeArea(
            child: Column(
              children: [
                // Top Chapel Branding
                Padding(
                  padding: const EdgeInsets.only(top: 32.0, bottom: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.church_outlined, color: brandingColor, size: 28),
                      const SizedBox(width: 12),
                      Text(
                        widget.config.chapelName.toUpperCase(),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 3.0,
                          color: brandingColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // Center Main Timer Display
                Expanded(
                  child: Center(
                    child: CongregationTimerDisplay(
                      snapshot: widget.snapshot,
                      config: widget.config,
                    ),
                  ),
                ),

                // Bottom Progress Bar
                ProgressBarDisplay(
                  snapshot: widget.snapshot,
                  config: widget.config,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
