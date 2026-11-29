import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtu_chapel_timer/application/programme_controller.dart';
import 'package:mtu_chapel_timer/application/timer_controller.dart';
import 'package:mtu_chapel_timer/application/window_manager_service.dart';
import 'package:mtu_chapel_timer/data/persistence/local_file_storage_service.dart';
import 'package:mtu_chapel_timer/data/repositories/programme_repository.dart';
import 'package:mtu_chapel_timer/data/repositories/settings_repository.dart';
import 'package:mtu_chapel_timer/domain/models/timer_state.dart';
import 'package:mtu_chapel_timer/domain/services/audio_service.dart';
import 'package:mtu_chapel_timer/domain/services/timer_engine.dart';
import 'package:mtu_chapel_timer/presentation/operator/widgets/shortcut_manager_wrapper.dart';

void main() {
  group('ShortcutManagerWrapper Keyboard Shortcuts Tests', () {
    late Directory tempDir;
    late TimerController controller;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('shortcut_test_');
      final storage = LocalFileStorageService(
        explicitFile: File('${tempDir.path}/shortcut_data.json'),
      );
      await storage.init();
      final progRepo = ProgrammeRepository(storage);
      final settingsRepo = SettingsRepository(storage);

      final progController = ProgrammeController(progRepo);
      await progController.initialize();

      controller = TimerController(
        timerEngine: TimerEngine(),
        programmeController: progController,
        windowManagerService: WindowManagerService(),
        audioService: AudioService(),
        settingsRepository: settingsRepo,
      );
      await controller.initialize();
    });

    tearDown(() async {
      controller.dispose();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    testWidgets('Space key starts, pauses, and resumes timer', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ShortcutManagerWrapper(
              controller: controller,
              child: const Text('Dashboard Content'),
            ),
          ),
        ),
      );

      expect(controller.state, TimerState.idle);

      // Press Space: Starts timer
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(controller.state, TimerState.running);

      // Press Space again: Pauses timer
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(controller.state, TimerState.paused);

      // Press Space again: Resumes timer
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(controller.state, TimerState.running);

      // Clean up timer
      controller.pauseTimer();
      await tester.pump();
    });

    testWidgets('N key and ArrowRight advance to next event', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ShortcutManagerWrapper(
              controller: controller,
              child: const Text('Dashboard Content'),
            ),
          ),
        ),
      );

      expect(controller.programmeController.activeEventIndex, 0);
      expect(controller.programmeController.activeEvent?.title, 'Opening Prayer');

      // Press N key
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.pump();
      expect(controller.programmeController.activeEventIndex, 1);
      expect(controller.programmeController.activeEvent?.title, 'Praise and Worship');

      // Press ArrowRight
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(controller.programmeController.activeEventIndex, 2);
      expect(controller.programmeController.activeEvent?.title, 'Scripture Reading');
    });

    testWidgets('P key and ArrowLeft return to previous event', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ShortcutManagerWrapper(
              controller: controller,
              child: const Text('Dashboard Content'),
            ),
          ),
        ),
      );

      // Move to index 2 first
      controller.programmeController.selectEventByIndex(2);
      await tester.pump();
      expect(controller.programmeController.activeEventIndex, 2);

      // Press P key
      await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
      await tester.pump();
      expect(controller.programmeController.activeEventIndex, 1);

      // Press ArrowLeft
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(controller.programmeController.activeEventIndex, 0);
    });

    testWidgets('R key resets timer back to idle and initial duration', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ShortcutManagerWrapper(
              controller: controller,
              child: const Text('Dashboard Content'),
            ),
          ),
        ),
      );

      // Start and let it run
      controller.startTimer();
      await tester.pump();
      expect(controller.state, TimerState.running);

      // Press R key
      await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
      await tester.pump();
      expect(controller.state, TimerState.idle);
      expect(controller.snapshot.remainingSeconds, 300);
    });

    testWidgets('Typing in TextField does NOT trigger global shortcuts', (tester) async {
      final textController = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ShortcutManagerWrapper(
              controller: controller,
              child: TextField(
                controller: textController,
                autofocus: true,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(controller.state, TimerState.idle);

      // Type a space into the text field
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      // Timer should STILL be idle, not started!
      expect(controller.state, TimerState.idle);
      expect(controller.programmeController.activeEventIndex, 0);

      // Type 'n' into the text field
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.pump();

      // Active event should STILL be 0, not advanced to next event!
      expect(controller.programmeController.activeEventIndex, 0);
    });
  });
}
