/// Contract for local offline persistence
abstract class StorageService {
  Future<void> init();
  Future<Map<String, dynamic>?> readData();
  Future<void> writeData(Map<String, dynamic> data);
  Future<void> clear();
}
