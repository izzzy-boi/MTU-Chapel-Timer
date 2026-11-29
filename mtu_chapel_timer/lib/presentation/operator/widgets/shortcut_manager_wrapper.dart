import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../application/timer_controller.dart';
import '../../../domain/models/timer_state.dart';

/// Wraps the operator interface with global hardware keyboard shortcuts,
/// with strict focus isolation to prevent triggering shortcuts while typing.
class ShortcutManagerWrapper extends StatefulWidget {
  final TimerController controller;
  final Widget child;

  const ShortcutManagerWrapper({
    super.key,
    required this.controller,
    required this.child,
  });

  @override
  State<ShortcutManagerWrapper> createState() => _ShortcutManagerWrapperState();
}

class _ShortcutManagerWrapperState extends State<ShortcutManagerWrapper> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    super.dispose();
  }

  bool _isTypingInTextField() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null || focus.context == null) return false;

    final context = focus.context!;
    if (context.widget is EditableText) return true;
    if (context.findAncestorWidgetOfExactType<EditableText>() != null) return true;
    if (context.findAncestorWidgetOfExactType<TextField>() != null) return true;
    return false;
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;

    // If user is currently typing in an editable field (notes, title, duration edit),
    // let typing proceed normally!
    if (_isTypingInTextField()) return false;

    // If a modal dialog is currently showing on top of the dashboard, don't trigger global shortcuts
    if (mounted) {
      final route = ModalRoute.of(context);
      if (route != null && !route.isCurrent) {
        return false;
      }
    }

    final key = event.logicalKey;
    final isCtrlPressed = HardwareKeyboard.instance.isControlPressed;

    // F11: Toggle congregation fullscreen
    if (key == LogicalKeyboardKey.f11) {
      widget.controller.toggleDisplayFullscreen();
      return true;
    }

    // Escape: Exit fullscreen if congregation display is currently fullscreen
    if (key == LogicalKeyboardKey.escape) {
      if (widget.controller.windowManagerService.isFullscreen) {
        widget.controller.setDisplayFullscreen(false);
        return true;
      }
    }

    // Space: Pause / Resume / Start / Restart
    if (key == LogicalKeyboardKey.space) {
      final state = widget.controller.state;
      if (state == TimerState.running) {
        widget.controller.pauseTimer();
      } else if (state == TimerState.paused) {
        widget.controller.resumeTimer();
      } else if (state == TimerState.idle || state == TimerState.completed) {
        widget.controller.startTimer();
      }
      return true;
    }

    // R or Ctrl+R: Reset timer
    if (key == LogicalKeyboardKey.keyR) {
      widget.controller.resetTimer();
      return true;
    }

    // N or Ctrl+Right or ArrowRight or PageDown: Next event
    if (key == LogicalKeyboardKey.keyN ||
        (isCtrlPressed && key == LogicalKeyboardKey.arrowRight) ||
        key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.pageDown) {
      widget.controller.nextEvent();
      return true;
    }

    // P or Ctrl+Left or ArrowLeft or PageUp: Previous event
    if (key == LogicalKeyboardKey.keyP ||
        (isCtrlPressed && key == LogicalKeyboardKey.arrowLeft) ||
        key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.pageUp) {
      widget.controller.previousEvent();
      return true;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        // Tapping anywhere outside an active text field unfocuses it so shortcuts work immediately
        if (_isTypingInTextField()) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      child: widget.child,
    );
  }
}
