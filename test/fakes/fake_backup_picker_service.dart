import 'dart:io';

import 'package:piano_journal/data/services/backup_picker_service.dart';

class FakeBackupPickerService implements BackupPickerService {
  FakeBackupPickerService({required this.savedPath});

  final String savedPath;
  String? pickedPath;
  bool shouldSave = true;

  @override
  Future<bool> saveBackup({
    required String archivePath,
    required String fileName,
  }) async {
    if (shouldSave) {
      File(archivePath).copySync(savedPath);
    }
    return shouldSave;
  }

  @override
  Future<String?> pickBackup() async => pickedPath;

  @override
  Future<void> clearTemporaryFiles() async {}
}
