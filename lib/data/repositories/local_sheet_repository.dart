import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:pdfx/pdfx.dart';

import 'package:piano_journal/data/models/import_result.dart';
import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/data/repositories/sheet_repository.dart';
import 'package:piano_journal/data/services/app_database.dart';
import 'package:piano_journal/data/services/page_image_cache.dart';
import 'package:piano_journal/data/services/pdf_picker_service.dart';
import 'package:piano_journal/data/services/sheet_document.dart';
import 'package:piano_journal/data/services/sheet_file_service.dart';

class LocalSheetRepository implements SheetRepository {
  LocalSheetRepository({
    required this._database,
    required this._fileService,
    required this._pickerService,
    required this._pageCache,
  });

  static const int _idByteCount = 16;
  static const int _byteRange = 256;
  static const int _hexRadix = 16;
  static const int _preparedPageLimit = 20;

  final AppDatabase _database;
  final SheetFileService _fileService;
  final PdfPickerService _pickerService;
  final PageImageCache _pageCache;
  Future<void> _preparation = Future.value();
  int _preparationId = 0;

  @override
  Future<List<SheetPdf>> fetchSheets() async {
    final records = await _database.fetchSheetRecords();
    return [
      for (final record in records)
        SheetPdf(
          id: record.id,
          title: record.title,
          filePath: await _fileService.getPdfPath(record.id),
          thumbnailPath: await _fileService.getThumbnailPath(record.id),
          lastPage: record.lastPage,
        ),
    ];
  }

  @override
  Future<ImportResult> importSheets() async {
    final files = await _pickerService.pickPdfs();
    final failedNames = <String>[];
    if (files.isNotEmpty) {
      _stopPreparing();
    }
    for (final file in files) {
      try {
        await _importFile(file);
      } catch (error) {
        debugPrint('Failed to import ${file.name}: $error');
        failedNames.add(file.name);
      }
    }
    if (files.isNotEmpty) {
      await _clearTemporaryFiles();
    }
    return ImportResult(
      importedCount: files.length - failedNames.length,
      failedNames: failedNames,
    );
  }

  @override
  Future<SheetDocument> openSheet(SheetPdf sheet) async {
    _stopPreparing();
    return _openDocument(sheetId: sheet.id, pdfPath: sheet.filePath);
  }

  @override
  Future<void> saveLastPage({required String sheetId, required int lastPage}) {
    return _database.updateLastPage(id: sheetId, lastPage: lastPage);
  }

  @override
  Future<void> renameSheet({required String sheetId, required String title}) {
    return _database.updateTitle(id: sheetId, title: title);
  }

  @override
  Future<void> deleteSheet(String sheetId) async {
    _stopPreparing();
    await _preparation;
    await _database.deleteSheetRecord(sheetId);
    await _deleteFiles(sheetId);
  }

  @override
  Future<void> prepareSheets() {
    _stopPreparing();
    final preparationId = _preparationId;
    return _preparation = _preparation.then(
      (_) => _prepareMissingPages(preparationId),
    );
  }

  void _stopPreparing() {
    _preparationId++;
  }

  Future<void> _prepareMissingPages(int preparationId) async {
    try {
      for (final record in await _database.fetchSheetRecords()) {
        final pageNumbers = await _findMissingPages(record);
        if (preparationId != _preparationId) {
          return;
        }
        if (pageNumbers.isNotEmpty) {
          await _preparePages(record.id, pageNumbers, preparationId);
        }
      }
    } catch (error) {
      debugPrint('Failed to prepare sheets: $error');
    }
  }

  Future<List<int>> _findMissingPages(SheetRecord record) async {
    final lastPageNumber = min(record.pageCount, _preparedPageLimit);
    return [
      for (var number = 1; number <= lastPageNumber; number++)
        if (!await _pageCache.hasPage(sheetId: record.id, pageNumber: number))
          number,
    ];
  }

  Future<void> _preparePages(
    String sheetId,
    List<int> pageNumbers,
    int preparationId,
  ) async {
    try {
      final document = await _openDocument(
        sheetId: sheetId,
        pdfPath: await _fileService.getPdfPath(sheetId),
      );
      try {
        for (final pageNumber in pageNumbers) {
          if (preparationId != _preparationId) {
            return;
          }
          await document.loadPage(pageNumber);
        }
      } finally {
        await document.close();
      }
    } catch (error) {
      debugPrint('Failed to prepare sheet $sheetId: $error');
    }
  }

  Future<void> _importFile(PlatformFile file) async {
    final sourcePath = file.path;
    if (sourcePath == null) {
      throw StateError('The picked file has no local path');
    }
    final sheetId = _createSheetId();
    try {
      final pdfPath = await _fileService.copyPdf(
        sheetId: sheetId,
        sourcePath: sourcePath,
      );
      final document = await _openDocument(sheetId: sheetId, pdfPath: pdfPath);
      try {
        await _fileService.saveThumbnail(
          sheetId: sheetId,
          bytes: await document.renderThumbnail(),
        );
        await document.prepareOpeningPages();
      } finally {
        await document.close();
      }
      await _database.addSheetRecord(
        id: sheetId,
        title: path.basenameWithoutExtension(file.name),
        pageCount: document.pageCount,
      );
    } catch (error) {
      await _deleteFiles(sheetId);
      rethrow;
    }
  }

  Future<SheetDocument> _openDocument({
    required String sheetId,
    required String pdfPath,
  }) async {
    return SheetDocument.cached(
      await PdfDocument.openFile(pdfPath),
      sheetId: sheetId,
      pageCache: _pageCache,
    );
  }

  Future<void> _deleteFiles(String sheetId) async {
    try {
      await _fileService.deleteSheetFiles(sheetId);
      await _pageCache.deletePages(sheetId);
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

  String _createSheetId() {
    final random = Random.secure();
    return [
      for (var index = 0; index < _idByteCount; index++)
        random.nextInt(_byteRange).toRadixString(_hexRadix).padLeft(2, '0'),
    ].join();
  }
}
