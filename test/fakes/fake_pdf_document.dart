import 'dart:async';
import 'dart:convert';

import 'package:flutter/painting.dart';
import 'package:pdfx/pdfx.dart';

class FakePdfDocument extends PdfDocument {
  FakePdfDocument({required super.pagesCount})
    : super(sourceName: 'fake', id: 'fake-document');

  final List<String> events = [];
  final List<int> renderedPageNumbers = [];
  Completer<void>? renderGate;

  @override
  Future<PdfPage> getPage(
    int pageNumber, {
    bool autoCloseAndroid = false,
  }) async {
    return FakePdfPage(fakeDocument: this, pageNumber: pageNumber);
  }

  @override
  Future<void> close() async {
    isClosed = true;
    events.add('document closed');
  }

  @override
  bool operator ==(Object other) => identical(this, other);

  @override
  int get hashCode => identityHashCode(this);
}

class FakePdfPage extends PdfPage {
  FakePdfPage({required this.fakeDocument, required super.pageNumber})
    : super(
        document: fakeDocument,
        id: 'fake-page-$pageNumber',
        width: 595,
        height: 842,
        autoCloseAndroid: false,
      );

  final FakePdfDocument fakeDocument;

  @override
  Future<PdfPageImage?> render({
    required double width,
    required double height,
    PdfPageImageFormat format = PdfPageImageFormat.jpeg,
    String? backgroundColor,
    Rect? cropRect,
    int quality = 100,
    bool forPrint = false,
    bool removeTempFile = true,
  }) async {
    await fakeDocument.renderGate?.future;
    fakeDocument.events.add('page rendered');
    fakeDocument.renderedPageNumbers.add(pageNumber);
    return FakePdfPageImage(pageNumber: pageNumber);
  }

  @override
  Future<PdfPageTexture> createTexture() => throw UnimplementedError();

  @override
  Future<void> close() async {
    isClosed = true;
    fakeDocument.events.add('page closed');
  }

  @override
  bool operator ==(Object other) => identical(this, other);

  @override
  int get hashCode => identityHashCode(this);
}

class FakePdfPageImage extends PdfPageImage {
  FakePdfPageImage({required super.pageNumber})
    : super(
        id: 'fake-image-$pageNumber',
        width: 1,
        height: 1,
        bytes: base64Decode(_pixel),
        format: PdfPageImageFormat.png,
        quality: 100,
      );

  static const String _pixel =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

  @override
  bool operator ==(Object other) => identical(this, other);

  @override
  int get hashCode => identityHashCode(this);
}
