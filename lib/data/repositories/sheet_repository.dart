import 'package:piano_journal/data/models/sheet_pdf.dart';

abstract interface class SheetRepository {
  Future<List<SheetPdf>> fetchSheets();
}
