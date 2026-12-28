import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/data/repositories/sheet_repository.dart';

class FakeSheetRepository implements SheetRepository {
  FakeSheetRepository({int sheetCount = 0, this.shouldFail = false})
    : sheets = [
        for (var number = 1; number <= sheetCount; number++)
          SheetPdf(id: 'fake-$number', title: 'Sheet $number'),
      ];

  final List<SheetPdf> sheets;
  bool shouldFail;

  @override
  Future<List<SheetPdf>> fetchSheets() async {
    if (shouldFail) {
      throw Exception('Fake failure');
    }
    return sheets;
  }
}
