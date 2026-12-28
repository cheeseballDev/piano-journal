import 'package:piano_journal/data/models/import_result.dart';
import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/data/repositories/sheet_repository.dart';
import 'package:piano_journal/data/services/sheet_document.dart';

import 'fake_pdf_document.dart';

class FakeSheetRepository implements SheetRepository {
  FakeSheetRepository({int sheetCount = 0, this.shouldFail = false})
    : sheets = [
        for (var number = 1; number <= sheetCount; number++)
          SheetPdf(
            id: 'fake-$number',
            title: 'Sheet $number',
            filePath: 'fake.pdf',
          ),
      ];

  final List<SheetPdf> sheets;
  bool shouldFail;
  int prepareCount = 0;
  ImportResult importResult = const ImportResult();
  final FakePdfDocument pdfDocument = FakePdfDocument(pagesCount: 3);

  @override
  Future<List<SheetPdf>> fetchSheets() async {
    if (shouldFail) {
      throw Exception('Fake failure');
    }
    return sheets;
  }

  @override
  Future<ImportResult> importSheets() async {
    if (shouldFail) {
      throw Exception('Fake failure');
    }
    for (var count = 0; count < importResult.importedCount; count++) {
      final number = sheets.length + 1;
      sheets.add(
        SheetPdf(
          id: 'imported-$number',
          title: 'Imported $number',
          filePath: 'fake.pdf',
        ),
      );
    }
    return importResult;
  }

  @override
  Future<void> saveLastPage({
    required String sheetId,
    required int lastPage,
  }) async {
    final index = sheets.indexWhere((sheet) => sheet.id == sheetId);
    sheets[index] = SheetPdf(
      id: sheetId,
      title: sheets[index].title,
      filePath: sheets[index].filePath,
      lastPage: lastPage,
    );
  }

  @override
  Future<void> renameSheet({
    required String sheetId,
    required String title,
  }) async {
    if (shouldFail) {
      throw Exception('Fake failure');
    }
    final index = sheets.indexWhere((sheet) => sheet.id == sheetId);
    sheets[index] = SheetPdf(
      id: sheetId,
      title: title,
      filePath: sheets[index].filePath,
      lastPage: sheets[index].lastPage,
    );
  }

  @override
  Future<void> deleteSheet(String sheetId) async {
    if (shouldFail) {
      throw Exception('Fake failure');
    }
    sheets.removeWhere((sheet) => sheet.id == sheetId);
  }

  @override
  Future<void> prepareSheets() async {
    prepareCount++;
  }

  @override
  Future<SheetDocument> openSheet(SheetPdf sheet) async {
    if (shouldFail) {
      throw Exception('Fake failure');
    }
    return SheetDocument(pdfDocument);
  }
}
