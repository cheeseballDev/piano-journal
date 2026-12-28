import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:piano_journal/app.dart';
import 'package:piano_journal/data/repositories/local_backup_repository.dart';
import 'package:piano_journal/data/repositories/local_sheet_repository.dart';
import 'package:piano_journal/data/repositories/sample_sheet_repository.dart';
import 'package:piano_journal/data/services/app_database.dart';
import 'package:piano_journal/data/services/backup_picker_service.dart';
import 'package:piano_journal/data/services/page_image_cache.dart';
import 'package:piano_journal/data/services/pdf_picker_service.dart';
import 'package:piano_journal/data/services/sheet_file_service.dart';

const int maxImageCacheBytes = 200 * 1024 * 1024;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  PaintingBinding.instance.imageCache.maximumSizeBytes = maxImageCacheBytes;
  runApp(createApp());
}

PianoJournalApp createApp() {
  if (kIsWeb) {
    return const PianoJournalApp(sheetRepository: SampleSheetRepository());
  }
  final database = AppDatabase();
  const fileService = SheetFileService();
  return PianoJournalApp(
    sheetRepository: LocalSheetRepository(
      database: database,
      fileService: fileService,
      pickerService: const PdfPickerService(),
      pageCache: const PageImageCache(),
    ),
    backupRepository: LocalBackupRepository(
      database: database,
      fileService: fileService,
      pickerService: const BackupPickerService(),
    ),
  );
}
