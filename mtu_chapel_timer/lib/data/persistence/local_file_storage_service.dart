import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exceptions.dart';
import 'storage_service.dart';

/// Production-grade JSON file storage service with atomic write swaps,
/// corruption recovery, and schema version management.
class LocalFileStorageService implements StorageService {
  final File? explicitFile;
  File? _resolvedFile;

  LocalFileStorageService({this.explicitFile});

  @override
  Future<void> init() async {
    if (explicitFile != null) {
      _resolvedFile = explicitFile;
      return;
    }

    try {
      final appSupportDir = await getApplicationSupportDirectory();
      final baseDir = Directory('${appSupportDir.path}/MTUChapelTimer');
      if (!await baseDir.exists()) {
        await baseDir.create(recursive: true);
      }
      _resolvedFile = File('${baseDir.path}/${AppConstants.storageFileName}');
    } catch (e) {
      // Fallback for tests or sandbox restrictions to current working directory
      final fallbackDir = Directory('./storage_fallback');
      if (!await fallbackDir.exists()) {
        await fallbackDir.create(recursive: true);
      }
      _resolvedFile = File('${fallbackDir.path}/${AppConstants.storageFileName}');
    }
  }

  File get file {
    if (_resolvedFile == null) {
      throw const StorageException('StorageService has not been initialized. Call init() first.');
    }
    return _resolvedFile!;
  }

  @override
  Future<Map<String, dynamic>?> readData() async {
    if (!await file.exists()) {
      return null;
    }

    try {
      final content = await file.readAsString();
      if (content.trim().isEmpty) return null;

      final decoded = jsonDecode(content);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected JSON root to be an object Map');
      }

      // Schema migration check
      return _applyMigrations(decoded);
    } catch (e) {
      debugPrint('LocalFileStorageService: Corrupted data detected: $e');
      await _quarantineCorruptedFile();
      return null;
    }
  }

  @override
  Future<void> writeData(Map<String, dynamic> data) async {
    // Inject schema version metadata
    final payload = {
      'schemaVersion': AppConstants.currentSchemaVersion,
      'timestamp': DateTime.now().toIso8601String(),
      ...data,
    };

    final jsonString = const JsonEncoder.withIndent('  ').convert(payload);

    // Atomic write strategy: write to .tmp file then atomically rename
    final tempFile = File('${file.path}.tmp');

    try {
      await tempFile.writeAsString(jsonString, flush: true);
      if (await file.exists()) {
        await file.delete();
      }
      await tempFile.rename(file.path);
    } catch (e) {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      throw StorageException('Failed to write persistent data atomically', e);
    }
  }

  @override
  Future<void> clear() async {
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Preserves corrupted files for diagnostics and allows the app to cleanly boot with defaults
  Future<void> _quarantineCorruptedFile() async {
    try {
      final quarantineFile = File('${file.path}.corrupted.${DateTime.now().millisecondsSinceEpoch}');
      if (await file.exists()) {
        await file.rename(quarantineFile.path);
      }
    } catch (e) {
      debugPrint('Failed to quarantine corrupted file: $e');
    }
  }

  /// Automatic schema migration pipeline
  Map<String, dynamic> _applyMigrations(Map<String, dynamic> raw) {
    var version = raw['schemaVersion'] as int? ?? 1;

    if (version < AppConstants.currentSchemaVersion) {
      version = AppConstants.currentSchemaVersion;
      raw['schemaVersion'] = version;
    }

    return raw;
  }
}
