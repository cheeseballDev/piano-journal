import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:piano_journal/data/services/page_image_cache.dart';
import 'package:piano_journal/data/services/sheet_document.dart';

import '../fakes/fake_pdf_document.dart';

void main() {
  late Directory rootDirectory;
  late PageImageCache cache;

  setUp(() {
    rootDirectory = Directory.systemTemp.createTempSync('page_image_cache');
    cache = PageImageCache(getRootDirectory: () async => rootDirectory);
  });

  tearDown(() => rootDirectory.deleteSync(recursive: true));

  SheetDocument openDocument(FakePdfDocument pdfDocument) {
    return SheetDocument.cached(
      pdfDocument,
      sheetId: 'sheet',
      pageCache: cache,
    );
  }

  test('draws each page only once, even after reopening', () async {
    final firstDocument = FakePdfDocument(pagesCount: 4);
    final first = openDocument(firstDocument);
    await first.prepareOpeningPages();
    await first.close();
    expect(firstDocument.renderedPageNumbers, [1, 2]);

    final secondDocument = FakePdfDocument(pagesCount: 4);
    final second = openDocument(secondDocument)..preloadAround(1);
    expect(await second.loadPage(1), await first.loadPage(1));
    await second.loadPage(4);
    expect(secondDocument.renderedPageNumbers, [3, 4]);
  });

  test('deletes only the pages of one sheet', () async {
    final bytes = Uint8List.fromList([1, 2, 3]);
    await cache.savePage(sheetId: 'a', pageNumber: 1, bytes: bytes);
    await cache.savePage(sheetId: 'b', pageNumber: 1, bytes: bytes);

    await cache.deletePages('a');
    await cache.deletePages('missing');

    expect(await cache.readPage(sheetId: 'a', pageNumber: 1), isNull);
    expect(await cache.readPage(sheetId: 'b', pageNumber: 1), bytes);
  });

  test('still shows pages when they cannot be saved', () async {
    cache = PageImageCache(
      getRootDirectory: () => throw const FileSystemException('No space'),
    );
    final document = openDocument(FakePdfDocument(pagesCount: 1));

    expect(await document.loadPage(1), isNotEmpty);
  });
}
