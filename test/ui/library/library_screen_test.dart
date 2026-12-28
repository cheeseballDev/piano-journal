import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/app.dart';
import 'package:piano_journal/data/models/import_result.dart';
import 'package:piano_journal/ui/library/views/widgets/add_pdf_button.dart';
import 'package:piano_journal/ui/library/views/widgets/rename_sheet_dialog.dart';
import 'package:piano_journal/ui/library/views/widgets/sheet_card.dart';
import 'package:piano_journal/ui/viewer/views/viewer_screen.dart';

import '../../fakes/fake_sheet_repository.dart';

void main() {
  const portraitSize = Size(800, 1280);
  const landscapeSize = Size(1280, 800);
  const toastTime = Duration(milliseconds: 500);

  Future<FakeSheetRepository> pumpLibrary(
    WidgetTester tester, {
    int sheetCount = 45,
  }) async {
    final repository = FakeSheetRepository(sheetCount: sheetCount);
    tester.view.physicalSize = portraitSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(PianoJournalApp(sheetRepository: repository));
    await tester.pumpAndSettle();
    return repository;
  }

  testWidgets('shows one full page and turns pages with the arrows', (
    tester,
  ) async {
    await pumpLibrary(tester);
    expect(find.byType(SheetCard), findsNWidgets(20));
    expect(find.text('1 / 3'), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.chevronRight));
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.text('Sheet 21'), findsOneWidget);
    expect(find.text('Sheet 1'), findsNothing);

    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
  });

  testWidgets('always snaps to a whole page after a swipe', (tester) async {
    await pumpLibrary(tester);
    final controller = tester
        .widget<PageView>(find.byType(PageView))
        .controller!;

    await tester.drag(find.byType(PageView), const Offset(-150, 0));
    await tester.pumpAndSettle();
    expect(controller.page, 0);

    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(controller.page, 1);
    expect(find.text('2 / 3'), findsOneWidget);
  });

  testWidgets('does not move when swiped up', (tester) async {
    await pumpLibrary(tester);
    final startPosition = tester.getTopLeft(find.text('Sheet 1'));

    await tester.drag(find.byType(PageView), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('Sheet 1')), startPosition);
  });

  testWidgets('returns to the first page when searching', (tester) async {
    await pumpLibrary(tester);
    await tester.tap(find.byIcon(LucideIcons.chevronRight));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), 'sheet 4');
    await tester.pumpAndSettle();
    expect(find.text('1 / 1'), findsOneWidget);
    expect(find.byType(SheetCard), findsNWidgets(7));

    await tester.enterText(find.byType(EditableText), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), '');
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.text('Sheet 1'), findsOneWidget);
  });

  testWidgets('keeps a valid page when the tablet is rotated', (tester) async {
    await pumpLibrary(tester, sheetCount: 37);
    tester.view.physicalSize = landscapeSize;
    await tester.pumpAndSettle();
    for (var turn = 0; turn < 2; turn++) {
      await tester.tap(find.byIcon(LucideIcons.chevronRight));
      await tester.pumpAndSettle();
    }
    expect(find.text('3 / 3'), findsOneWidget);

    tester.view.physicalSize = portraitSize;
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('Sheet 21'), findsOneWidget);
  });

  testWidgets('adds picked PDFs and reports failures', (tester) async {
    final repository = await pumpLibrary(tester, sheetCount: 0);
    expect(find.text('No sheet music yet'), findsOneWidget);
    repository.importResult = const ImportResult(
      importedCount: 2,
      failedNames: ['broken.pdf'],
    );

    await tester.tap(find.byType(AddPdfButton));
    await tester.pump();
    await tester.pump(toastTime);

    expect(find.byType(SheetCard), findsNWidgets(2));
    expect(find.text('2 sheets added'), findsOneWidget);
    expect(find.text('Could not add: broken.pdf'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('opens the menu', (tester) async {
    await pumpLibrary(tester);
    await tester.tap(find.byIcon(LucideIcons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Log out'), findsOneWidget);
  });

  Finder findMenuButton(String title) {
    return find.descendant(
      of: find.widgetWithText(SheetCard, title),
      matching: find.byIcon(LucideIcons.ellipsisVertical),
    );
  }

  Future<void> openRenameDialog(WidgetTester tester, String title) async {
    await tester.tap(findMenuButton(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
  }

  Future<void> openDeleteDialog(WidgetTester tester, String title) async {
    await tester.tap(findMenuButton(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
  }

  final titleInput = find.descendant(
    of: find.byType(RenameSheetDialog),
    matching: find.byType(EditableText),
  );

  testWidgets('renames a sheet and trims the title', (tester) async {
    final repository = await pumpLibrary(tester, sheetCount: 3);
    await openRenameDialog(tester, 'Sheet 2');
    expect(tester.widget<EditableText>(titleInput).controller.text, 'Sheet 2');

    await tester.enterText(titleInput, '  Clair de Lune ');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.sheets[1].title, 'Clair de Lune');
    expect(find.text('Clair de Lune'), findsOneWidget);
    expect(find.text('Sheet 2'), findsNothing);
  });

  testWidgets('does not save a blank title', (tester) async {
    final repository = await pumpLibrary(tester, sheetCount: 1);
    await openRenameDialog(tester, 'Sheet 1');

    await tester.enterText(titleInput, '   ');
    await tester.pump();
    await tester.tap(find.text('Save'), warnIfMissed: false);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(RenameSheetDialog), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.sheets.single.title, 'Sheet 1');
  });

  testWidgets('deletes a sheet only after confirming', (tester) async {
    final repository = await pumpLibrary(tester, sheetCount: 21);
    await tester.tap(find.byIcon(LucideIcons.chevronRight));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);

    await openDeleteDialog(tester, 'Sheet 21');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.sheets.length, 21);

    await openDeleteDialog(tester, 'Sheet 21');
    await tester.tap(find.widgetWithText(ShadButton, 'Delete'));
    await tester.pump();
    await tester.pump(toastTime);

    expect(repository.sheets.length, 20);
    expect(find.text('1 / 1'), findsOneWidget);
    expect(find.text('Sheet 1'), findsOneWidget);
    expect(find.text('Sheet deleted'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('opens the menu with a long press', (tester) async {
    await pumpLibrary(tester, sheetCount: 1);

    await tester.longPress(find.byType(SheetCard));
    await tester.pumpAndSettle();

    expect(find.text('Rename'), findsOneWidget);
    expect(find.byType(ViewerScreen), findsNothing);
  });

  testWidgets('closing the menu does not open another sheet', (tester) async {
    await pumpLibrary(tester, sheetCount: 10);
    await tester.tap(findMenuButton('Sheet 1'));
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);

    await tester.tap(find.byType(SheetCard).at(8));
    await tester.pumpAndSettle();

    expect(find.text('Rename'), findsNothing);
    expect(find.byType(ViewerScreen), findsNothing);
  });

  testWidgets('keeps the menu inside the screen in every column', (
    tester,
  ) async {
    await pumpLibrary(tester, sheetCount: 20);
    for (final title in ['Sheet 1', 'Sheet 5', 'Sheet 16', 'Sheet 20']) {
      await tester.tap(findMenuButton(title));
      await tester.pumpAndSettle();
      final rename = tester.getRect(
        find.widgetWithText(ShadContextMenuItem, 'Rename'),
      );
      final delete = tester.getRect(
        find.widgetWithText(ShadContextMenuItem, 'Delete'),
      );
      expect(rename.left, greaterThanOrEqualTo(0), reason: title);
      expect(rename.right, lessThanOrEqualTo(800), reason: title);
      expect(delete.bottom, lessThanOrEqualTo(1280), reason: title);
      await tester.tapAt(const Offset(400, 20));
      await tester.pumpAndSettle();
    }
  });
}
