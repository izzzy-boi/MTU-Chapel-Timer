import '../persistence/storage_service.dart';
import '../../domain/models/display_config.dart';

/// Repository for application settings and display configurations.
class SettingsRepository {
  final StorageService _storageService;

  SettingsRepository(this._storageService);

  /// Loads the persisted DisplayConfig, or returns default if not set
  Future<DisplayConfig> loadDisplayConfig() async {
    final data = await _storageService.readData();
    if (data == null || !data.containsKey('displayConfig')) {
      return const DisplayConfig();
    }

    try {
      final configMap = data['displayConfig'] as Map<String, dynamic>;
      return DisplayConfig.fromJson(configMap);
    } catch (_) {
      return const DisplayConfig();
    }
  }

  /// Persists updated DisplayConfig
  Future<void> saveDisplayConfig(DisplayConfig config) async {
    final existingData = await _storageService.readData() ?? {};
    final updatedData = {
      ...existingData,
      'displayConfig': config.toJson(),
    };
    await _storageService.writeData(updatedData);
  }
}
