import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/app.dart';
import 'package:piano_journal/data/models/backup_result.dart';
import 'package:piano_journal/data/models/restore_result.dart';
import 'package:piano_journal/ui/library/views/widgets/progress_dialog.dart';
import 'package:piano_journal/ui/library/views/widgets/sheet_card.dart';

import '../../fakes/fake_backup_repository.dart';
import '../../fakes/fake_sheet_repository.dart';

void main() {
  const toastTime = Duration(milliseconds: 500);

  Future<FakeBackupRepository> openMenu(
    WidgetTester tester, {
    required int sheetCount,
  }) async {
    final sheetRepository = FakeSheetRepository(sheetCount: sheetCount);
    final backupRepository = FakeBackupRepository(
      sheetRepository: sheetRepository,
    );
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      PianoJournalApp(
        sheetRepository: sheetRepository,
        backupRepository: backupRepository,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(LucideIcons.menu));
    await tester.pumpAndSettle();
    return backupRepository;
  }

  Future<void> tapAndWait(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump(toastTime);
    }
    expect(find.byType(ProgressDialog), findsNothing);
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpAndSettle(const Duration(seconds: 1));
  }

  testWidgets('backs up the library', (tester) async {
    await openMenu(tester, sheetCount: 2);
    await tapAndWait(tester, 'Back up library');
    expect(find.text('Library backed up'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('says nothing when the backup is cancelled', (tester) async {
    final repository = await openMenu(tester, sheetCount: 2);
    repository.backupResult = BackupResult.cancelled;
    await tapAndWait(tester, 'Back up library');
    expect(find.byType(ShadToast), findsNothing);
  });

  testWidgets('does not back up an empty library', (tester) async {
    await openMenu(tester, sheetCount: 0);
    final button = tester.widget<ShadButton>(
      find.widgetWithText(ShadButton, 'Back up library'),
    );
    expect(button.enabled, isFalse);
  });

  testWidgets('shows restored sheets', (tester) async {
    final repository = await openMenu(tester, sheetCount: 0);
    repository.restoreResult = const RestoreResult(
      restoredCount: 2,
      skippedCount: 1,
    );
    await tapAndWait(tester, 'Restore from backup');
    expect(find.byType(SheetCard), findsNWidgets(2));
    expect(find.text('2 sheets restored'), findsOneWidget);
    expect(find.text('1 already in your library.'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('explains a failed restore', (tester) async {
    final repository = await openMenu(tester, sheetCount: 1);
    repository.shouldFail = true;
    await tapAndWait(tester, 'Restore from backup');
    expect(find.text('Could not restore'), findsOneWidget);
    expect(find.byType(SheetCard), findsOneWidget);
    await finish(tester);
  });
}
