import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'package:piano_journal/data/models/backup_result.dart';
import 'package:piano_journal/data/models/backup_sheet.dart';
import 'package:piano_journal/data/models/restore_result.dart';
import 'package:piano_journal/data/repositories/backup_repository.dart';
import 'package:piano_journal/data/services/app_database.dart';
import 'package:piano_journal/data/services/backup_archive_service.dart';
import 'package:piano_journal/data/services/backup_picker_service.dart';
import 'package:piano_journal/data/services/sheet_file_service.dart';

class LocalBackupRepository implements BackupRepository {
  const LocalBackupRepository({
    required this._database,
    required this._fileService,
    required this._pickerService,
    this._archiveService = const BackupArchiveService(),
    this._getTemporaryRoot = getTemporaryDirectory,
  });

  static const String _temporaryPrefix = 'backup';
  static const int _dateLength = 10;

  final AppDatabase _database;
  final SheetFileService _fileService;
  final BackupPickerService _pickerService;
  final BackupArchiveService _archiveService;
  final Future<Directory> Function() _getTemporaryRoot;

  @override
  Future<BackupResult> backUpLibrary() async {
    final records = await _database.fetchSheetRecords();
    final temporaryRoot = await _getTemporaryRoot();
    final directory = await temporaryRoot.createTemp(_temporaryPrefix);
    try {
      final fileName = _createFileName();
      final archivePath = path.join(directory.path, fileName);
      await _archiveService.createArchive(
        archivePath: archivePath,
        sheets: [
          for (final record in records)
            BackupSheet(
              id: record.id,
              title: record.title,
              pageCount: record.pageCount,
              lastPage: record.lastPage,
              createdAt: record.createdAt,
              updatedAt: record.updatedAt,
            ),
        ],
        filePaths: await _getFilePaths(records.map((record) => record.id)),
      );
      final isSaved = await _pickerService.saveBackup(
        archivePath: archivePath,
        fileName: fileName,
      );
      return isSaved ? BackupResult.saved : BackupResult.cancelled;
    } finally {
      await directory.delete(recursive: true);
    }
  }

  @override
  Future<RestoreResult> restoreLibrary() async {
    final archivePath = await _pickerService.pickBackup();
    if (archivePath == null) {
      return const RestoreResult.cancelled();
    }
    try {
      return await _restoreArchive(archivePath);
    } finally {
      await _clearTemporaryFiles();
    }
  }

  Future<RestoreResult> _restoreArchive(String archivePath) async {
    final sheets = await _archiveService.readSheets(archivePath);
    final records = await _database.fetchSheetRecords();
    final existingIds = {for (final record in records) record.id};
    final newSheets = {
      for (final sheet in sheets)
        if (!existingIds.contains(sheet.id)) sheet.id: sheet,
    };
    final extractedIds = await _archiveService.extractSheets(
      archivePath: archivePath,
      filePaths: await _getFilePaths(newSheets.keys),
    );
    var restoredCount = 0;
    for (final sheet in newSheets.values) {
      if (extractedIds.contains(sheet.id) && await _addSheet(sheet)) {
        restoredCount++;
      } else {
        await _deleteFiles(sheet.id);
      }
    }
    return RestoreResult(
      restoredCount: restoredCount,
      skippedCount: sheets.length - newSheets.length,
      failedCount: newSheets.length - restoredCount,
    );
  }

  Future<bool> _addSheet(BackupSheet sheet) async {
    try {
      await _database.restoreSheetRecord(sheet);
      return true;
    } catch (error) {
      debugPrint('Failed to restore sheet ${sheet.id}: $error');
      return false;
    }
  }

  Future<void> _deleteFiles(String sheetId) async {
    try {
      await _fileService.deleteSheetFiles(sheetId);
    } catch (error) {
      debugPrint('Failed to delete files of sheet $sheetId: $error');
    }
  }

  Future<void> _clearTemporaryFiles() async {
    try {
      await _pickerService.clearTemporaryFiles();
    } catch (error) {
      debugPrint('Failed to clear temporary files: $error');
    }
  }

  Future<Map<String, SheetFilePaths>> _getFilePaths(
    Iterable<String> sheetIds,
  ) async {
    return {
      for (final sheetId in sheetIds)
        sheetId: (
          pdfPath: await _fileService.getPdfPath(sheetId),
          thumbnailPath: await _fileService.getThumbnailPath(sheetId),
        ),
    };
  }

  String _createFileName() {
    final date = DateTime.now().toIso8601String().substring(0, _dateLength);
    return 'piano-journal-backup-$date.zip';
  }
}
