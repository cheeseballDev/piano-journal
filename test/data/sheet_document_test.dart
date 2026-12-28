import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:piano_journal/data/services/sheet_document.dart';

import '../fakes/fake_pdf_document.dart';

void main() {
  test('renders the current page first, then the nearest pages', () async {
    final pdfDocument = FakePdfDocument(pagesCount: 20);
    final document = SheetDocument(pdfDocument);

    document.preloadAround(10);
    await document.loadPage(7);

    expect(pdfDocument.renderedPageNumbers, [10, 11, 9, 12, 8, 13, 7]);
  });

  test('only renders new pages when moving to the next page', () async {
    final pdfDocument = FakePdfDocument(pagesCount: 20);
    final document = SheetDocument(pdfDocument);
    document.preloadAround(1);
    await document.loadPage(4);

    document.preloadAround(2);
    await document.loadPage(5);

    expect(pdfDocument.renderedPageNumbers, [1, 2, 3, 4, 5]);
  });

  test('stays inside a short document', () async {
    final pdfDocument = FakePdfDocument(pagesCount: 2);
    final document = SheetDocument(pdfDocument);

    document.preloadAround(1);
    await document.close();
    document.preloadAround(2);

    expect(pdfDocument.renderedPageNumbers.every((page) => page <= 2), isTrue);
  });

  test('finishes the active page, skips the rest, then closes', () async {
    final pdfDocument = FakePdfDocument(pagesCount: 5)
      ..renderGate = Completer<void>();
    final document = SheetDocument(pdfDocument)..preloadAround(1);
    await Future<void>.delayed(Duration.zero);

    final closeDocument = document.close();
    await Future<void>.delayed(Duration.zero);
    expect(pdfDocument.isClosed, isFalse);

    pdfDocument.renderGate!.complete();
    await closeDocument;

    expect(pdfDocument.events, [
      'page rendered',
      'page closed',
      'document closed',
    ]);
  });

  test('renders every page of a normal sheet when it opens', () async {
    final pdfDocument = FakePdfDocument(pagesCount: 12);
    final document = SheetDocument(pdfDocument)..preloadAround(1);

    await document.loadPage(12);

    expect(pdfDocument.renderedPageNumbers, [
      for (var number = 1; number <= 12; number++) number,
    ]);
  });

  test('forgets far away pages of a very long book', () async {
    final pdfDocument = FakePdfDocument(pagesCount: 100);
    final document = SheetDocument(pdfDocument)..preloadAround(1);
    await document.loadPage(1 + SheetDocument.preloadRadius);

    document.preloadAround(100);
    await document.loadPage(100 - SheetDocument.preloadRadius);
    await document.loadPage(1);

    expect(
      pdfDocument.renderedPageNumbers.where((page) => page == 1).length,
      2,
    );
  });
}
