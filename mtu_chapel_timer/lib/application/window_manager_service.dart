import 'dart:convert';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:screen_retriever/screen_retriever.dart';
import '../core/constants/app_constants.dart';
import '../domain/models/display_config.dart';
import '../domain/models/timer_snapshot.dart';

/// Service responsible for spawning, positioning, and synchronizing
/// the native secondary Congregation Display window across multiple monitors.
class WindowManagerService extends ChangeNotifier {
  String? _displayWindowId;
  WindowController? _windowController;
  bool _isDisplayOpen = false;
  List<Display> _connectedDisplays = [];
  Display? _targetDisplay;
  bool _isFullscreen = false;

  final WindowMethodChannel _channel = const WindowMethodChannel(
    AppConstants.methodChannelName,
    mode: ChannelMode.unidirectional,
  );

  WindowManagerService();

  // Getters
  bool get isDisplayOpen => _isDisplayOpen;
  String? get displayWindowId => _displayWindowId;
  List<Display> get connectedDisplays => _connectedDisplays;
  Display? get targetDisplay => _targetDisplay;
  bool get isFullscreen => _isFullscreen;

  /// Discovers all active monitors attached to the computer
  Future<void> refreshDisplays() async {
    try {
      _connectedDisplays = await screenRetriever.getAllDisplays();
      if (_connectedDisplays.isNotEmpty && _targetDisplay == null) {
        if (_connectedDisplays.length > 1) {
          _targetDisplay = _connectedDisplays[1];
        } else {
          _targetDisplay = _connectedDisplays.first;
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('WindowManagerService: Display discovery non-critical notice: $e');
    }
  }

  void setTargetDisplay(Display display) {
    _targetDisplay = display;
    notifyListeners();
  }

  /// Spawns the separate native OS congregation display window
  Future<void> openCongregationDisplay({
    required TimerSnapshot initialSnapshot,
    required DisplayConfig displayConfig,
  }) async {
    if (_isDisplayOpen && _displayWindowId != null) {
      await syncSnapshot(initialSnapshot, displayConfig);
      return;
    }

    try {
      final payload = {
        'type': 'congregation_display',
        'initialSnapshot': initialSnapshot.toJson(),
        'displayConfig': displayConfig.toJson(),
      };

      final controller = await WindowController.create(
        WindowConfiguration(
          arguments: jsonEncode(payload),
          hiddenAtLaunch: false,
        ),
      );

      _windowController = controller;
      _displayWindowId = controller.windowId;
      _isDisplayOpen = true;

      await controller.show();
      notifyListeners();

      // Ensure newly launched engine receives latest snapshot after initialization
      Future.delayed(const Duration(milliseconds: 250), () {
        syncSnapshot(initialSnapshot, displayConfig);
      });
      Future.delayed(const Duration(milliseconds: 600), () {
        syncSnapshot(initialSnapshot, displayConfig);
      });
    } catch (e) {
      debugPrint('WindowManagerService: Multi-window invocation: $e');
      _isDisplayOpen = true;
      notifyListeners();
    }
  }

  /// Pushes real-time timer and event updates to the sub-window
  Future<void> syncSnapshot(
      TimerSnapshot snapshot, DisplayConfig displayConfig) async {
    if (!_isDisplayOpen) return;

    try {
      final payload = jsonEncode({
        'snapshot': snapshot.toJson(),
        'config': displayConfig.toJson(),
      });

      // 1. Invoke through shared WindowMethodChannel
      try {
        await _channel.invokeMethod(
          AppConstants.methodSyncState,
          payload,
        );
      } catch (_) {}

      // 2. Also invoke directly on window controller for reliable direct delivery
      if (_windowController != null) {
        try {
          await _windowController!.invokeMethod(
            AppConstants.methodSyncState,
            payload,
          );
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('WindowManagerService: Sync failed: $e');
    }
  }

  /// Toggles fullscreen on the congregation display window
  Future<void> toggleFullscreen() async {
    if (!_isDisplayOpen) return;

    try {
      _isFullscreen = !_isFullscreen;
      await _channel.invokeMethod(
        AppConstants.methodSetFullscreen,
        _isFullscreen,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('WindowManagerService: Fullscreen toggle failed: $e');
    }
  }

  /// Sets fullscreen on the congregation display window explicitly
  Future<void> setFullscreen(bool fullscreen) async {
    if (!_isDisplayOpen) return;
    if (_isFullscreen == fullscreen) return;

    try {
      _isFullscreen = fullscreen;
      await _channel.invokeMethod(
        AppConstants.methodSetFullscreen,
        _isFullscreen,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('WindowManagerService: Set fullscreen failed: $e');
    }
  }

  /// Closes the congregation display window
  Future<void> closeCongregationDisplay() async {
    if (!_isDisplayOpen) return;

    try {
      await _channel.invokeMethod(
        AppConstants.methodCloseDisplay,
        '',
      );
      if (_windowController != null) {
        await _windowController!.hide();
      }
    } catch (_) {}

    _isDisplayOpen = false;
    _displayWindowId = null;
    _windowController = null;
    _isFullscreen = false;
    notifyListeners();
  }

  /// Callback when sub-window was closed externally
  void onDisplayClosedExternally() {
    _isDisplayOpen = false;
    _displayWindowId = null;
    _windowController = null;
    _isFullscreen = false;
    notifyListeners();
  }
}
