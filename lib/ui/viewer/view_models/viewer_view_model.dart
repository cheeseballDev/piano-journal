import 'package:flutter/foundation.dart';

import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/data/repositories/sheet_repository.dart';
import 'package:piano_journal/data/services/sheet_document.dart';

enum ViewerStatus { loading, success, error }

class ViewerViewModel extends ChangeNotifier {
  ViewerViewModel({required this.sheet, required this._sheetRepository})
    : _pageNumber = sheet.lastPage;

  final SheetPdf sheet;
  final SheetRepository _sheetRepository;

  ViewerStatus _status = ViewerStatus.loading;
  SheetDocument? _document;
  int _pageNumber;
  bool _isDisposed = false;

  ViewerStatus get status => _status;
  SheetDocument? get document => _document;
  int get pageNumber => _pageNumber;
  int get pageCount => _document?.pageCount ?? 0;

  Future<void> openSheet() async {
    _status = ViewerStatus.loading;
    notifyListeners();
    try {
      final document = await _sheetRepository.openSheet(sheet);
      if (_isDisposed) {
        await document.close();
        return;
      }
      _document = document;
      document.preloadAround(_pageNumber);
      _status = ViewerStatus.success;
    } catch (error) {
      debugPrint('Failed to open sheet: $error');
      _status = ViewerStatus.error;
    }
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  void setPageNumber(int pageNumber) {
    if (pageNumber == _pageNumber) {
      return;
    }
    _pageNumber = pageNumber;
    _document?.preloadAround(pageNumber);
    notifyListeners();
    _saveLastPage(pageNumber);
  }

  Future<void> _saveLastPage(int pageNumber) async {
    try {
      await _sheetRepository.saveLastPage(
        sheetId: sheet.id,
        lastPage: pageNumber,
      );
    } catch (error) {
      debugPrint('Failed to save last page: $error');
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _document?.close();
    super.dispose();
  }
}
