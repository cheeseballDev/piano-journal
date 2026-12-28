import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class SheetFileService {
  const SheetFileService({
    this._getRootDirectory = getApplicationDocumentsDirectory,
  });

  static const String _folderName = 'sheets';

  final Future<Directory> Function() _getRootDirectory;

  Future<String> getPdfPath(String sheetId) {
    return _getFilePath('$sheetId.pdf');
  }

  Future<String> getThumbnailPath(String sheetId) {
    return _getFilePath('$sheetId.jpg');
  }

  Future<String> copyPdf({
    required String sheetId,
    required String sourcePath,
  }) async {
    final pdfPath = await getPdfPath(sheetId);
    await Directory(path.dirname(pdfPath)).create(recursive: true);
    await File(sourcePath).copy(pdfPath);
    return pdfPath;
  }

  Future<void> saveThumbnail({
    required String sheetId,
    required Uint8List bytes,
  }) async {
    await File(await getThumbnailPath(sheetId)).writeAsBytes(bytes);
  }

  Future<void> deleteSheetFiles(String sheetId) async {
    final filePaths = [
      await getPdfPath(sheetId),
      await getThumbnailPath(sheetId),
    ];
    for (final filePath in filePaths) {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<String> _getFilePath(String fileName) async {
    final rootDirectory = await _getRootDirectory();
    return path.join(rootDirectory.path, _folderName, fileName);
  }
}
