import 'package:piano_journal/data/models/import_result.dart';
import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/data/services/sheet_document.dart';

abstract interface class SheetRepository {
  Future<List<SheetPdf>> fetchSheets();

  Future<ImportResult> importSheets();

  Future<SheetDocument> openSheet(SheetPdf sheet);

  Future<void> saveLastPage({required String sheetId, required int lastPage});

  Future<void> renameSheet({required String sheetId, required String title});

  Future<void> deleteSheet(String sheetId);

  Future<void> prepareSheets();
}
