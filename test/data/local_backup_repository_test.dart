import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;

import 'package:piano_journal/data/models/backup_result.dart';
import 'package:piano_journal/data/repositories/local_backup_repository.dart';
import 'package:piano_journal/data/services/app_database.dart';
import 'package:piano_journal/data/services/sheet_file_service.dart';

import '../fakes/fake_app_database.dart';
import '../fakes/fake_backup_picker_service.dart';

void main() {
  const pdfSize = 300000;
  final firstId = 'a' * 32;
  final secondId = 'b' * 32;

  late Directory root;
  late FakeBackupPickerService picker;

  setUp(() {
    root = Directory.systemTemp.createTempSync('backup_test');
    picker = FakeBackupPickerService(savedPath: path.join(root.path, 'b.zip'));
  });

  tearDown(() => root.deleteSync(recursive: true));

  File getSheetFile(String device, String fileName) {
    return File(path.join(root.path, device, 'sheets', fileName));
  }

  LocalBackupRepository createRepository(
    String device,
    FakeAppDatabase database,
  ) {
    final documents = Directory(path.join(root.path, device))..createSync();
    final temporary = Directory(path.join(root.path, '$device-tmp'))
      ..createSync();
    return LocalBackupRepository(
      database: database,
      fileService: SheetFileService(getRootDirectory: () async => documents),
      pickerService: picker,
      getTemporaryRoot: () async => temporary,
    );
  }

  void addSheet(FakeAppDatabase database, String id, String title, int fill) {
    database.records.add(
      SheetRecord(
        id: id,
        title: title,
        pageCount: 5,
        lastPage: 3,
        syncStatus: SyncStatus.pending,
        createdAt: DateTime(2026, 12, 1, 8, 30),
        updatedAt: DateTime(2026, 12, 28, 20, 15),
      ),
    );
    getSheetFile('old', '$id.pdf')
      ..createSync(recursive: true)
      ..writeAsBytesSync(List.filled(pdfSize, fill));
    getSheetFile('old', '$id.jpg').writeAsBytesSync([fill, fill]);
  }

  Future<FakeAppDatabase> backUpTwoSheets() async {
    final database = FakeAppDatabase();
    final repository = createRepository('old', database);
    addSheet(database, firstId, 'Für Elise', 1);
    addSheet(database, secondId, 'Träumerei "live"', 2);
    expect(await repository.backUpLibrary(), BackupResult.saved);
    picker.pickedPath = picker.savedPath;
    return database;
  }

  test('restores everything on a new device', () async {
    await backUpTwoSheets();
    final database = FakeAppDatabase();

    final result = await createRepository('new', database).restoreLibrary();

    expect(result.restoredCount, 2);
    expect(result.failedCount, 0);
    final restored = database.records.last;
    expect(restored.title, 'Träumerei "live"');
    expect(restored.lastPage, 3);
    expect(
      restored.createdAt.isAtSameMomentAs(DateTime(2026, 12, 1, 8, 30)),
      isTrue,
    );
    for (final fileName in ['$firstId.pdf', '$firstId.jpg', '$secondId.pdf']) {
      expect(
        getSheetFile('new', fileName).readAsBytesSync(),
        getSheetFile('old', fileName).readAsBytesSync(),
      );
    }
  });

  test('leaves sheets that are already in the library alone', () async {
    final database = await backUpTwoSheets();
    database.records.removeLast();
    getSheetFile('old', '$firstId.pdf').writeAsBytesSync([9]);

    final result = await createRepository('old', database).restoreLibrary();

    expect(result.restoredCount, 1);
    expect(result.skippedCount, 1);
    expect(getSheetFile('old', '$firstId.pdf').readAsBytesSync(), [9]);
  });

  test('cleans up when a sheet cannot be saved', () async {
    await backUpTwoSheets();
    final database = FakeAppDatabase()..shouldFail = true;

    final result = await createRepository('new', database).restoreLibrary();

    expect(result.failedCount, 2);
    expect(getSheetFile('new', '$firstId.pdf').existsSync(), isFalse);
  });

  test('rejects files that are not complete backups', () async {
    await backUpTwoSheets();
    final repository = createRepository('new', FakeAppDatabase());
    final bytes = File(picker.savedPath).readAsBytesSync();
    final badFiles = {
      'text.zip': 'hello'.codeUnits,
      'cut.zip': bytes.sublist(0, bytes.length ~/ 2),
      'other.zip': ZipEncoder().encode(
        Archive()..add(ArchiveFile.string('notes.txt', 'hello')),
      ),
      'unsafe.zip': ZipEncoder().encode(
        Archive()..add(
          ArchiveFile.string(
            'library.json',
            '{"version":1,"sheets":[{"id":"../../evil","title":"x",'
                '"pageCount":1,"lastPage":1,"createdAt":"2026-12-28",'
                '"updatedAt":"2026-12-28"}]}',
          ),
        ),
      ),
    };

    for (final MapEntry(key: name, value: content) in badFiles.entries) {
      picker.pickedPath = path.join(root.path, name);
      File(picker.pickedPath!).writeAsBytesSync(content);
      await expectLater(
        repository.restoreLibrary(),
        throwsA(anything),
        reason: name,
      );
    }
    expect(Directory(path.join(root.path, 'new')).listSync(), isEmpty);
  });

  test('removes the temporary copy when saving is cancelled', () async {
    final database = FakeAppDatabase();
    final repository = createRepository('old', database);
    addSheet(database, firstId, 'Lullaby', 1);
    picker.shouldSave = false;

    expect(await repository.backUpLibrary(), BackupResult.cancelled);
    expect(Directory(path.join(root.path, 'old-tmp')).listSync(), isEmpty);
    expect(
      (await createRepository('new', database).restoreLibrary()).isCancelled,
      isTrue,
    );
  });
}
