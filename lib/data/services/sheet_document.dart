import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:pdfx/pdfx.dart';

import 'package:piano_journal/data/services/page_image_cache.dart';

class SheetDocument {
  SheetDocument(this._pdfDocument) : _sheetId = null, _pageCache = null;

  SheetDocument.cached(
    this._pdfDocument, {
    required String this._sheetId,
    required PageImageCache this._pageCache,
  });

  static const int preloadRadius = 20;
  static const int openingPageCount = 2;
  static const double _pageWidth = 1800;
  static const double _thumbnailWidth = 480;
  static const int _imageQuality = 90;
  static const String _paperColor = '#ffffff';

  final PdfDocument _pdfDocument;
  final String? _sheetId;
  final PageImageCache? _pageCache;
  final Map<int, Future<Uint8List>> _pageImages = {};
  Future<void> _pageQueue = Future.value();
  bool _isClosing = false;

  String get id => _pdfDocument.id;
  int get pageCount => _pdfDocument.pagesCount;

  Future<Uint8List> loadPage(int pageNumber) {
    return _pageImages.putIfAbsent(pageNumber, () {
      final pageImage = _pageQueue.then((_) => _readOrRenderPage(pageNumber));
      _pageQueue = _waitForPage(pageNumber, pageImage);
      return pageImage;
    });
  }

  void preloadAround(int pageNumber) {
    _pageImages.removeWhere(
      (cachedPageNumber, _) =>
          (cachedPageNumber - pageNumber).abs() > preloadRadius,
    );
    loadPage(pageNumber);
    for (var distance = 1; distance <= preloadRadius; distance++) {
      if (pageNumber + distance <= pageCount) {
        loadPage(pageNumber + distance);
      }
      if (pageNumber - distance >= 1) {
        loadPage(pageNumber - distance);
      }
    }
  }

  Future<void> prepareOpeningPages() {
    final lastPageNumber = math.min(openingPageCount, pageCount);
    for (var pageNumber = 1; pageNumber <= lastPageNumber; pageNumber++) {
      loadPage(pageNumber);
    }
    return _pageQueue;
  }

  Future<Uint8List> renderThumbnail() {
    return _renderPage(pageNumber: 1, width: _thumbnailWidth);
  }

  Future<void> close() async {
    _isClosing = true;
    try {
      await _pageQueue;
      await _pdfDocument.close();
    } catch (error) {
      debugPrint('Failed to close sheet: $error');
    }
  }

  Future<Uint8List> _readOrRenderPage(int pageNumber) async {
    if (_isClosing) {
      throw StateError('Sheet closed before page $pageNumber was ready');
    }
    final savedImage = await _readSavedPage(pageNumber);
    if (savedImage != null) {
      return savedImage;
    }
    final pageImage = await _renderPage(
      pageNumber: pageNumber,
      width: _pageWidth,
    );
    await _savePage(pageNumber, pageImage);
    return pageImage;
  }

  Future<Uint8List?> _readSavedPage(int pageNumber) async {
    final sheetId = _sheetId;
    if (sheetId == null) {
      return null;
    }
    try {
      return await _pageCache?.readPage(
        sheetId: sheetId,
        pageNumber: pageNumber,
      );
    } catch (error) {
      debugPrint('Failed to read saved page $pageNumber: $error');
      return null;
    }
  }

  Future<void> _savePage(int pageNumber, Uint8List bytes) async {
    final sheetId = _sheetId;
    if (sheetId == null) {
      return;
    }
    try {
      await _pageCache?.savePage(
        sheetId: sheetId,
        pageNumber: pageNumber,
        bytes: bytes,
      );
    } catch (error) {
      debugPrint('Failed to save page $pageNumber: $error');
    }
  }

  Future<Uint8List> _renderPage({
    required int pageNumber,
    required double width,
  }) async {
    final page = await _pdfDocument.getPage(pageNumber);
    try {
      final pageImage = await page.render(
        width: width,
        height: width * page.height / page.width,
        backgroundColor: _paperColor,
        quality: _imageQuality,
      );
      if (pageImage == null) {
        throw StateError('Page $pageNumber could not be rendered');
      }
      return pageImage.bytes;
    } finally {
      await page.close();
    }
  }

  Future<void> _waitForPage(int pageNumber, Future<Uint8List> pageImage) async {
    try {
      await pageImage;
    } catch (error) {
      _pageImages.remove(pageNumber);
      if (!_isClosing) {
        debugPrint('Failed to load page $pageNumber: $error');
      }
    }
  }
}
