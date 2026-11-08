import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../application/timer_controller.dart';
import '../../../domain/models/timer_state.dart';

/// Wraps the operator interface with global keyboard shortcuts,
/// with strict focus isolation to prevent triggering shortcuts while typing.
class ShortcutManagerWrapper extends StatelessWidget {
  final TimerController controller;
  final Widget child;

  const ShortcutManagerWrapper({
    super.key,
    required this.controller,
    required this.child,
  });

  bool _isTypingInTextField() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null || focus.context == null) return false;

    // Check if the currently focused element is an EditableText / TextField
    final isEditable =
        focus.context!.findAncestorWidgetOfExactType<EditableText>() != null;
    return isEditable;
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;

    // If user is typing in a notes box or text input, completely bypass global hotkeys
    if (_isTypingInTextField()) return;

    // F11: Toggle congregation fullscreen
    if (event.logicalKey == LogicalKeyboardKey.f11) {
      controller.toggleDisplayFullscreen();
      return;
    }

    // Space: Pause / Resume / Start
    if (event.logicalKey == LogicalKeyboardKey.space) {
      if (controller.state == TimerState.running) {
        controller.pauseTimer();
      } else if (controller.state == TimerState.paused) {
        controller.resumeTimer();
      } else if (controller.state == TimerState.idle) {
        controller.startTimer();
      }
      return;
    }

    // R: Reset timer
    if (event.logicalKey == LogicalKeyboardKey.keyR) {
      if (controller.state == TimerState.running) {
        // Safe reset: require confirmation or handled via UI dialog
      } else {
        controller.resetTimer();
      }
      return;
    }

    // N: Next event
    if (event.logicalKey == LogicalKeyboardKey.keyN) {
      controller.nextEvent();
      return;
    }

    // P: Previous event
    if (event.logicalKey == LogicalKeyboardKey.keyP) {
      controller.previousEvent();
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode(debugLabel: 'GlobalOperatorShortcuts'),
      autofocus: false,
      onKeyEvent: _handleKeyEvent,
      child: child,
    );
  }
}
