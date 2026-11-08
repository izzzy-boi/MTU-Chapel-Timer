/// Application-wide constants.
class AppConstants {
  static const String appName = 'Chapel Timer';
  static const String appVersion = '1.0.0';
  static const String defaultChapelName = 'MTU Chapel';

  // Multi-window method channel and IPC constants
  static const String multiWindowArgKey = 'multi_window';
  static const String methodChannelName = 'chapel_timer/multi_window';
  static const String methodSyncState = 'sync_state';
  static const String methodSetFullscreen = 'set_fullscreen';
  static const String methodCloseDisplay = 'close_display';
  static const String methodRequestSync = 'request_sync';

  // Timing defaults
  static const int defaultWarningThresholdSeconds = 300; // 5 minutes
  static const int defaultCriticalThresholdSeconds = 60;  // 1 minute

  // Database / Storage
  static const String storageFileName = 'chapel_timer_data.json';
  static const int currentSchemaVersion = 1;

  // Window sizing
  static const double minDashboardWidth = 960;
  static const double minDashboardHeight = 650;
  static const double defaultDashboardWidth = 1200;
  static const double defaultDashboardHeight = 780;

  static const double defaultDisplayWidth = 1024;
  static const double defaultDisplayHeight = 768;
}
