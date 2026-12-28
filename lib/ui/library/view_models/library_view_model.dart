import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:piano_journal/data/models/backup_result.dart';
import 'package:piano_journal/data/models/import_result.dart';
import 'package:piano_journal/data/models/restore_result.dart';
import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/data/repositories/backup_repository.dart';
import 'package:piano_journal/data/repositories/sheet_repository.dart';

enum LibraryStatus { loading, success, error }

class LibraryViewModel extends ChangeNotifier {
  LibraryViewModel({required this._sheetRepository, this._backupRepository});

  final SheetRepository _sheetRepository;
  final BackupRepository? _backupRepository;

  LibraryStatus _status = LibraryStatus.loading;
  List<SheetPdf> _sheets = const [];
  List<SheetPdf> _matchingSheets = const [];
  String _searchQuery = '';
  int _currentPage = 0;
  int _sheetsPerPage = 1;
  bool _isImporting = false;
  bool _isDisposed = false;

  LibraryStatus get status => _status;
  String get searchQuery => _searchQuery;
  int get currentPage => _currentPage;
  int get sheetsPerPage => _sheetsPerPage;
  int get pageCount => (_matchingSheets.length / _sheetsPerPage).ceil();
  bool get isImporting => _isImporting;
  bool get canRestore => _backupRepository != null;
  bool get canBackUp => canRestore && hasSheets;
  bool get hasSheets => _sheets.isNotEmpty;
  bool get hasMatches => _matchingSheets.isNotEmpty;

  Future<void> loadSheets() async {
    if (!hasSheets) {
      _status = LibraryStatus.loading;
      notifyListeners();
    }
    try {
      final sheets = await _sheetRepository.fetchSheets();
      _sheets = List.unmodifiable(sheets);
      _matchingSheets = _findMatches();
      _currentPage = math.min(_currentPage, math.max(0, pageCount - 1));
      _status = LibraryStatus.success;
      _prepareSheets();
    } catch (error) {
      debugPrint('Failed to load sheets: $error');
      _status = LibraryStatus.error;
    }
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<ImportResult?> importSheets() async {
    if (_isImporting) {
      return const ImportResult();
    }
    _isImporting = true;
    notifyListeners();
    ImportResult? result;
    try {
      result = await _sheetRepository.importSheets();
    } catch (error) {
      debugPrint('Failed to import sheets: $error');
    }
    _isImporting = false;
    if (_isDisposed) {
      return result;
    }
    notifyListeners();
    if (result != null && result.importedCount > 0) {
      await loadSheets();
    }
    return result;
  }

  Future<bool> renameSheet({
    required String sheetId,
    required String title,
  }) async {
    try {
      await _sheetRepository.renameSheet(sheetId: sheetId, title: title);
    } catch (error) {
      debugPrint('Failed to rename sheet $sheetId: $error');
      return false;
    }
    await _reloadSheets();
    return true;
  }

  Future<bool> deleteSheet(String sheetId) async {
    try {
      await _sheetRepository.deleteSheet(sheetId);
    } catch (error) {
      debugPrint('Failed to delete sheet $sheetId: $error');
      return false;
    }
    await _reloadSheets();
    return true;
  }

  Future<BackupResult> backUpLibrary() async {
    try {
      return await _backupRepository!.backUpLibrary();
    } catch (error) {
      debugPrint('Failed to back up library: $error');
      return BackupResult.failed;
    }
  }

  Future<RestoreResult?> restoreLibrary() async {
    try {
      final result = await _backupRepository!.restoreLibrary();
      if (result.restoredCount > 0) {
        await _reloadSheets();
      }
      return result;
    } catch (error) {
      debugPrint('Failed to restore library: $error');
      return null;
    }
  }

  void updateSearchQuery(String query) {
    _searchQuery = query.trim();
    _matchingSheets = _findMatches();
    _currentPage = 0;
    notifyListeners();
  }

  void setCurrentPage(int page) {
    if (page == _currentPage) {
      return;
    }
    _currentPage = page;
    notifyListeners();
  }

  void updateSheetsPerPage(int sheetsPerPage) {
    final firstVisibleIndex = _currentPage * _sheetsPerPage;
    _sheetsPerPage = sheetsPerPage;
    _currentPage = firstVisibleIndex ~/ sheetsPerPage;
    notifyListeners();
  }

  List<SheetPdf> getPageSheets(int page) {
    return _matchingSheets
        .skip(page * _sheetsPerPage)
        .take(_sheetsPerPage)
        .toList(growable: false);
  }

  Future<void> _prepareSheets() async {
    try {
      await _sheetRepository.prepareSheets();
    } catch (error) {
      debugPrint('Failed to prepare sheets: $error');
    }
  }

  Future<void> _reloadSheets() async {
    if (!_isDisposed) {
      await loadSheets();
    }
  }

  List<SheetPdf> _findMatches() {
    final normalizedQuery = _searchQuery.toLowerCase();
    return _sheets
        .where((sheet) => sheet.title.toLowerCase().contains(normalizedQuery))
        .toList(growable: false);
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
