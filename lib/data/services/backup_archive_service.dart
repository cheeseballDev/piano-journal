import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';

import 'package:piano_journal/data/models/backup_sheet.dart';

typedef SheetFilePaths = ({String pdfPath, String thumbnailPath});
typedef _CreateRequest = ({
  String archivePath,
  List<BackupSheet> sheets,
  Map<String, SheetFilePaths> filePaths,
});
typedef _ExtractRequest = ({
  String archivePath,
  Map<String, SheetFilePaths> filePaths,
});

class BackupArchiveService {
  const BackupArchiveService();

  static const int _formatVersion = 1;
  static const String _manifestName = 'library.json';

  Future<void> createArchive({
    required String archivePath,
    required List<BackupSheet> sheets,
    required Map<String, SheetFilePaths> filePaths,
  }) {
    return compute(_createArchive, (
      archivePath: archivePath,
      sheets: sheets,
      filePaths: filePaths,
    ));
  }

  Future<List<BackupSheet>> readSheets(String archivePath) {
    return compute(_readSheets, archivePath);
  }

  Future<Set<String>> extractSheets({
    required String archivePath,
    required Map<String, SheetFilePaths> filePaths,
  }) {
    return compute(_extractSheets, (
      archivePath: archivePath,
      filePaths: filePaths,
    ));
  }

  static Future<void> _createArchive(_CreateRequest request) async {
    final encoder = ZipFileEncoder()
      ..create(request.archivePath, level: ZipFileEncoder.store);
    try {
      encoder.addArchiveFile(
        ArchiveFile.string(
          _manifestName,
          jsonEncode({
            'version': _formatVersion,
            'sheets': [for (final sheet in request.sheets) sheet.toJson()],
          }),
        ),
      );
      for (final MapEntry(key: sheetId, value: paths)
          in request.filePaths.entries) {
        await encoder.addFile(File(paths.pdfPath), _getPdfName(sheetId));
        await encoder.addFile(
          File(paths.thumbnailPath),
          _getThumbnailName(sheetId),
        );
      }
    } finally {
      await encoder.close();
    }
  }

  static List<BackupSheet> _readSheets(String archivePath) {
    return _openArchive(archivePath, (archive) {
      final bytes = archive.find(_manifestName)?.readBytes();
      if (bytes == null) {
        throw const FormatException('Not a Piano Journal backup');
      }
      if (jsonDecode(utf8.decode(bytes)) case {
        'version': _formatVersion,
        'sheets': final List<Object?> sheets,
      }) {
        return [
          for (final sheet in sheets)
            BackupSheet.fromJson(sheet! as Map<String, Object?>),
        ];
      }
      throw const FormatException('Unsupported backup version');
    });
  }

  static Set<String> _extractSheets(_ExtractRequest request) {
    return _openArchive(request.archivePath, (archive) {
      final extractedIds = <String>{};
      for (final MapEntry(key: sheetId, value: paths)
          in request.filePaths.entries) {
        try {
          _extractFile(archive, _getPdfName(sheetId), paths.pdfPath);
          _extractFile(
            archive,
            _getThumbnailName(sheetId),
            paths.thumbnailPath,
          );
          extractedIds.add(sheetId);
        } catch (error) {
          debugPrint('Failed to extract sheet $sheetId: $error');
        }
      }
      return extractedIds;
    });
  }

  static T _openArchive<T>(
    String archivePath,
    T Function(Archive archive) readArchive,
  ) {
    final input = InputFileStream(archivePath);
    try {
      return readArchive(ZipDecoder().decodeStream(input, throwOnError: true));
    } finally {
      input.closeSync();
    }
  }

  static void _extractFile(Archive archive, String name, String outputPath) {
    final file = archive.find(name);
    if (file == null) {
      throw FormatException('Missing file in backup', name);
    }
    File(outputPath).parent.createSync(recursive: true);
    final output = OutputFileStream(outputPath);
    try {
      file.writeContent(output);
    } finally {
      output.closeSync();
    }
    if (File(outputPath).lengthSync() != file.size) {
      throw FormatException('Incomplete file in backup', name);
    }
  }

  static String _getPdfName(String sheetId) => 'sheets/$sheetId.pdf';

  static String _getThumbnailName(String sheetId) => 'sheets/$sheetId.jpg';
}
