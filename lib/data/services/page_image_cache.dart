import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class PageImageCache {
  const PageImageCache({this._getRootDirectory = getApplicationCacheDirectory});

  static const String _folderName = 'page_images';

  final Future<Directory> Function() _getRootDirectory;

  Future<bool> hasPage({
    required String sheetId,
    required int pageNumber,
  }) async {
    return (await _getPageFile(sheetId, pageNumber)).exists();
  }

  Future<Uint8List?> readPage({
    required String sheetId,
    required int pageNumber,
  }) async {
    final file = await _getPageFile(sheetId, pageNumber);
    return await file.exists() ? file.readAsBytes() : null;
  }

  Future<void> savePage({
    required String sheetId,
    required int pageNumber,
    required Uint8List bytes,
  }) async {
    final file = await _getPageFile(sheetId, pageNumber);
    await file.parent.create(recursive: true);
    final uniqueSuffix = DateTime.now().microsecondsSinceEpoch;
    final temporaryFile = File('${file.path}.$uniqueSuffix.tmp');
    await temporaryFile.writeAsBytes(bytes, flush: true);
    await temporaryFile.rename(file.path);
  }

  Future<void> deletePages(String sheetId) async {
    final directory = await _getSheetDirectory(sheetId);
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }

  Future<File> _getPageFile(String sheetId, int pageNumber) async {
    final directory = await _getSheetDirectory(sheetId);
    return File(path.join(directory.path, '$pageNumber.jpg'));
  }

  Future<Directory> _getSheetDirectory(String sheetId) async {
    final rootDirectory = await _getRootDirectory();
    return Directory(path.join(rootDirectory.path, _folderName, sheetId));
  }
}
