import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Audio alert service for triggering completion sound notifications.
class AudioService {
  bool enabled;

  AudioService({this.enabled = true});

  bool get isEnabled => enabled;

  void setEnabled(bool isEnabled) {
    enabled = isEnabled;
  }

  /// Triggers a non-intrusive sound alert on timer completion.
  Future<void> playCompletionAlert() async {
    if (!enabled) return;

    try {
      await SystemSound.play(SystemSoundType.alert);
    } catch (e) {
      debugPrint('AudioService: Failed to play platform sound: $e');
    }
  }
}
