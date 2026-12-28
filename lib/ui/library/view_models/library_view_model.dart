import 'package:flutter/foundation.dart';

import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/data/repositories/sheet_repository.dart';

enum LibraryStatus { loading, success, error }

class LibraryViewModel extends ChangeNotifier {
  LibraryViewModel({required this._sheetRepository});

  final SheetRepository _sheetRepository;

  LibraryStatus _status = LibraryStatus.loading;
  List<SheetPdf> _sheets = const [];
  List<SheetPdf> _matchingSheets = const [];
  String _searchQuery = '';
  int _currentPage = 0;
  int _sheetsPerPage = 1;
  bool _isDisposed = false;

  LibraryStatus get status => _status;
  String get searchQuery => _searchQuery;
  int get currentPage => _currentPage;
  int get sheetsPerPage => _sheetsPerPage;
  int get pageCount => (_matchingSheets.length / _sheetsPerPage).ceil();
  bool get hasSheets => _sheets.isNotEmpty;
  bool get hasMatches => _matchingSheets.isNotEmpty;

  Future<void> loadSheets() async {
    _status = LibraryStatus.loading;
    notifyListeners();
    try {
      final sheets = await _sheetRepository.fetchSheets();
      _sheets = List.unmodifiable(sheets);
      _matchingSheets = _findMatches();
      _status = LibraryStatus.success;
    } catch (error) {
      debugPrint('Failed to load sheets: $error');
      _status = LibraryStatus.error;
    }
    if (!_isDisposed) {
      notifyListeners();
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
