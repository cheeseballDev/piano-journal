import 'package:piano_journal/data/models/backup_result.dart';
import 'package:piano_journal/data/models/restore_result.dart';

abstract interface class BackupRepository {
  Future<BackupResult> backUpLibrary();

  Future<RestoreResult> restoreLibrary();
}
