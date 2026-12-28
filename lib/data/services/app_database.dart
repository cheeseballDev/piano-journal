import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:piano_journal/data/models/backup_sheet.dart';

part 'app_database.g.dart';

enum SyncStatus { pending, synced }

class SheetRecords extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  IntColumn get pageCount => integer()();
  IntColumn get lastPage => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => textEnum<SyncStatus>()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [SheetRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: _databaseName));

  static const String _databaseName = 'piano_journal';

  @override
  int get schemaVersion => 1;

  Future<List<SheetRecord>> fetchSheetRecords() {
    final query = select(sheetRecords)
      ..orderBy([
        (record) =>
            OrderingTerm(expression: record.title.collate(Collate.noCase)),
      ]);
    return query.get();
  }

  Future<void> addSheetRecord({
    required String id,
    required String title,
    required int pageCount,
  }) {
    final now = DateTime.now();
    return into(sheetRecords).insert(
      SheetRecordsCompanion.insert(
        id: id,
        title: title,
        pageCount: pageCount,
        syncStatus: SyncStatus.pending,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> restoreSheetRecord(BackupSheet sheet) {
    return into(sheetRecords).insert(
      SheetRecordsCompanion.insert(
        id: sheet.id,
        title: sheet.title,
        pageCount: sheet.pageCount,
        lastPage: Value(sheet.lastPage),
        syncStatus: SyncStatus.pending,
        createdAt: sheet.createdAt,
        updatedAt: sheet.updatedAt,
      ),
    );
  }

  Future<void> updateLastPage({required String id, required int lastPage}) {
    return _updateSheetRecord(
      id,
      SheetRecordsCompanion(lastPage: Value(lastPage)),
    );
  }

  Future<void> updateTitle({required String id, required String title}) {
    return _updateSheetRecord(id, SheetRecordsCompanion(title: Value(title)));
  }

  Future<void> deleteSheetRecord(String id) {
    final query = delete(sheetRecords)..where((record) => record.id.equals(id));
    return query.go();
  }

  Future<void> _updateSheetRecord(String id, SheetRecordsCompanion changes) {
    final query = update(sheetRecords)..where((record) => record.id.equals(id));
    return query.write(
      changes.copyWith(
        syncStatus: const Value(SyncStatus.pending),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}
