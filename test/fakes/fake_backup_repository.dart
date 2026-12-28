import 'package:piano_journal/data/models/backup_result.dart';
import 'package:piano_journal/data/models/restore_result.dart';
import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/data/repositories/backup_repository.dart';

import 'fake_sheet_repository.dart';

class FakeBackupRepository implements BackupRepository {
  FakeBackupRepository({required this.sheetRepository});

  final FakeSheetRepository sheetRepository;
  BackupResult backupResult = BackupResult.saved;
  RestoreResult restoreResult = const RestoreResult.cancelled();
  bool shouldFail = false;

  @override
  Future<BackupResult> backUpLibrary() async {
    if (shouldFail) {
      throw Exception('Fake failure');
    }
    return backupResult;
  }

  @override
  Future<RestoreResult> restoreLibrary() async {
    if (shouldFail) {
      throw Exception('Fake failure');
    }
    for (var number = 1; number <= restoreResult.restoredCount; number++) {
      sheetRepository.sheets.add(
        SheetPdf(
          id: 'restored-$number',
          title: 'Restored $number',
          filePath: 'fake.pdf',
        ),
      );
    }
    return restoreResult;
  }
}
