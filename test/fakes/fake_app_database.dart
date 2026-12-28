import 'package:flutter_test/flutter_test.dart';

import 'package:piano_journal/data/models/backup_sheet.dart';
import 'package:piano_journal/data/services/app_database.dart';

class FakeAppDatabase extends Fake implements AppDatabase {
  final List<SheetRecord> records = [];
  bool shouldFail = false;

  @override
  Future<List<SheetRecord>> fetchSheetRecords() async => [...records];

  @override
  Future<void> restoreSheetRecord(BackupSheet sheet) async {
    if (shouldFail) {
      throw Exception('Fake failure');
    }
    records.add(
      SheetRecord(
        id: sheet.id,
        title: sheet.title,
        pageCount: sheet.pageCount,
        lastPage: sheet.lastPage,
        syncStatus: SyncStatus.pending,
        createdAt: sheet.createdAt,
        updatedAt: sheet.updatedAt,
      ),
    );
  }
}
