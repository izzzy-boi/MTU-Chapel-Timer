import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtu_chapel_timer/application/programme_controller.dart';
import 'package:mtu_chapel_timer/application/timer_controller.dart';
import 'package:mtu_chapel_timer/application/window_manager_service.dart';
import 'package:mtu_chapel_timer/data/persistence/local_file_storage_service.dart';
import 'package:mtu_chapel_timer/data/repositories/programme_repository.dart';
import 'package:mtu_chapel_timer/data/repositories/settings_repository.dart';
import 'package:mtu_chapel_timer/domain/services/audio_service.dart';
import 'package:mtu_chapel_timer/domain/services/timer_engine.dart';
import 'package:mtu_chapel_timer/presentation/operator/widgets/active_timer_card.dart';

void main() {
  group('ActiveTimerCard Widget Tests', () {
    late Directory tempDir;
    late TimerController controller;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('widget_test_');
      final storage = LocalFileStorageService(
        explicitFile: File('${tempDir.path}/widget_data.json'),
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

    testWidgets('Renders active event title and formatted time counter', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => ActiveTimerCard(controller: controller),
            ),
          ),
        ),
      );

      expect(find.text('Opening Prayer'), findsOneWidget);
      expect(find.text('00:05:00'), findsOneWidget);
      expect(find.text('START TIMER'), findsOneWidget);
    });

    testWidgets('Clicking START TIMER changes button to PAUSE', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => ActiveTimerCard(controller: controller),
            ),
          ),
        ),
      );

      await tester.tap(find.text('START TIMER'));
      await tester.pump();
      await tester.pump();

      expect(find.text('PAUSE'), findsOneWidget);

      // Stop ticker before test finishes to clear pending periodic timer
      controller.pauseTimer();
      await tester.pump();
    });

    testWidgets('Resetting running timer triggers safety confirmation dialog', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => ActiveTimerCard(controller: controller),
            ),
          ),
        ),
      );

      // Start timer
      await tester.tap(find.text('START TIMER'));
      await tester.pump();
      await tester.pump();

      // Click Reset icon button
      final resetBtn = find.byTooltip('Reset Timer [R]');
      expect(resetBtn, findsOneWidget);
      await tester.tap(resetBtn);
      await tester.pumpAndSettle();

      // Verify Safety Dialog popped up
      expect(find.text('Reset Running Timer?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // Dismiss dialog
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Reset Running Timer?'), findsNothing);

      // Stop ticker before test finishes to clear pending periodic timer
      controller.pauseTimer();
      await tester.pump();
    });

    testWidgets('Displays TIME IS UP and RESTART button when completed and keeps it until next event', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => ActiveTimerCard(controller: controller),
            ),
          ),
        ),
      );

      // Complete active timer
      controller.timerEngine.completeNow();
      await tester.pumpAndSettle();

      // Verify TIME IS UP replaces 00:00:00 and RESTART button is displayed
      expect(find.text('TIME IS UP'), findsOneWidget);
      expect(find.text('RESTART'), findsOneWidget);
      expect(find.text('00:00:00'), findsNothing);

      // Move to next event: TIME IS UP should clear and next event duration should load
      controller.nextEvent();
      await tester.pumpAndSettle();

      expect(find.text('TIME IS UP'), findsNothing);
      expect(find.text('Praise and Worship'), findsOneWidget);
      expect(find.text('START TIMER'), findsOneWidget);
    });
  });
}
