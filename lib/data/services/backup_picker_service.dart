import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

class BackupPickerService {
  const BackupPickerService();

  static const String _mimeType = 'application/zip';
  static const List<String> _allowedExtensions = ['zip'];

  Future<bool> saveBackup({
    required String archivePath,
    required String fileName,
  }) async {
    final savedUri = await FilePicker.saveFileFromStream(
      fileName: fileName,
      data: File(archivePath).openRead().map(Uint8List.fromList),
      mimeType: _mimeType,
    );
    return savedUri != null;
  }

  Future<String?> pickBackup() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: _allowedExtensions,
    );
    return file?.path;
  }

  Future<void> clearTemporaryFiles() {
    return FilePicker.clearTemporaryFiles();
  }
}
