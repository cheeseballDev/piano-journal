import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/app.dart';
import 'package:piano_journal/ui/library/views/widgets/sheet_card.dart';

import '../../fakes/fake_sheet_repository.dart';

void main() {
  const portraitSize = Size(800, 1280);
  const landscapeSize = Size(1280, 800);

  Future<void> pumpLibrary(WidgetTester tester, {int sheetCount = 45}) async {
    tester.view.physicalSize = portraitSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      PianoJournalApp(
        sheetRepository: FakeSheetRepository(sheetCount: sheetCount),
      ),
    );
    await tester.pumpAndSettle();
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

  testWidgets('opens the menu', (tester) async {
    await pumpLibrary(tester);
    await tester.tap(find.byIcon(LucideIcons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Log out'), findsOneWidget);
  });
}
