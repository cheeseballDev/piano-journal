import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfx/pdfx.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/app.dart';
import 'package:piano_journal/data/services/sheet_document.dart';
import 'package:piano_journal/ui/library/views/widgets/sheet_card.dart';
import 'package:piano_journal/ui/viewer/views/sheet_page_image.dart';
import 'package:piano_journal/ui/viewer/views/viewer_screen.dart';

import '../../fakes/fake_sheet_repository.dart';

void main() {
  const tabletSize = Size(800, 1280);
  const settleTime = Duration(milliseconds: 600);
  const decodeTime = Duration(milliseconds: 300);
  const frameTime = Duration(milliseconds: 8);

  Future<void> settle(WidgetTester tester) async {
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump(settleTime);
    }
  }

  Future<void> waitForPages(WidgetTester tester) async {
    for (var round = 0; round < 2; round++) {
      await settle(tester);
      await tester.runAsync(() => Future<void>.delayed(decodeTime));
    }
    await settle(tester);
  }

  Future<void> openFirstSheet(
    WidgetTester tester,
    FakeSheetRepository repository, {
    bool shouldFail = false,
  }) async {
    tester.view.physicalSize = tabletSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(PianoJournalApp(sheetRepository: repository));
    await tester.pumpAndSettle();
    repository.shouldFail = shouldFail;
    await tester.tap(find.byType(SheetCard));
    await waitForPages(tester);
  }

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await settle(tester);
  }

  Future<void> swipe(
    WidgetTester tester, {
    required double distance,
    required double stepDistance,
    bool shouldRelease = true,
    Duration holdTime = Duration.zero,
  }) async {
    final gesture = await tester.startGesture(const Offset(400, 600));
    final stepCount = (distance / stepDistance).abs().round();
    for (var step = 1; step <= stepCount; step++) {
      await gesture.moveBy(
        Offset(stepDistance * distance.sign, 0),
        timeStamp: frameTime * step,
      );
      await tester.pump(frameTime);
    }
    if (shouldRelease) {
      await tester.pump(holdTime);
      await gesture.up(timeStamp: frameTime * stepCount + holdTime);
      await settle(tester);
    }
  }

  int countPreparedPages(FakeSheetRepository repository) {
    final document = SheetDocument(repository.pdfDocument);
    return [
      for (var number = 1; number <= document.pageCount; number++)
        SheetPageImage(
          documentId: document.id,
          pageNumber: number,
          bytes: document.loadPage(number),
        ),
    ].where(PaintingBinding.instance.imageCache.containsKey).length;
  }

  PageController getPageController(WidgetTester tester) {
    return tester
        .widget<PageView>(
          find.descendant(
            of: find.byType(ViewerScreen),
            matching: find.byType(PageView),
          ),
        )
        .controller!;
  }

  testWidgets('swipes one whole page at a time', (tester) async {
    await openFirstSheet(tester, FakeSheetRepository(sheetCount: 1));
    expect(find.text('1 / 3'), findsOneWidget);

    await swipe(
      tester,
      distance: -150,
      stepDistance: 10,
      holdTime: const Duration(milliseconds: 200),
    );
    expect(getPageController(tester).page, 0);

    await swipe(tester, distance: -300, stepDistance: 10);
    expect(getPageController(tester).page, 1);
    expect(find.text('2 / 3'), findsOneWidget);

    await tester.drag(find.byType(ViewerScreen), const Offset(0, -600));
    await settle(tester);
    expect(getPageController(tester).page, 1);
    await closeApp(tester);
  });

  testWidgets('has the next page ready before the swipe starts', (
    tester,
  ) async {
    await openFirstSheet(tester, FakeSheetRepository(sheetCount: 1));
    expect(find.byType(PhotoView, skipOffstage: false), findsNWidgets(2));
    final spinners = find.descendant(
      of: find.byType(ViewerScreen),
      matching: find.byType(CircularProgressIndicator, skipOffstage: false),
    );
    expect(spinners, findsNothing);

    await swipe(tester, distance: -300, stepDistance: 10, shouldRelease: false);

    expect(getPageController(tester).page, greaterThan(0));
    expect(
      find.descendant(
        of: find.byType(ViewerScreen),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsNothing,
    );
    await closeApp(tester);
  });

  testWidgets('prepares every page of a short sheet when it opens', (
    tester,
  ) async {
    final repository = FakeSheetRepository(sheetCount: 1);
    await openFirstSheet(tester, repository);

    expect(countPreparedPages(repository), 3);

    await tester.tap(find.text('Go back'));
    await settle(tester);
    expect(countPreparedPages(repository), 0);
  });

  testWidgets('turns the page on a very fast flick', (tester) async {
    await openFirstSheet(tester, FakeSheetRepository(sheetCount: 1));

    await swipe(tester, distance: -200, stepDistance: 50);
    expect(getPageController(tester).page, 1);

    await swipe(tester, distance: 200, stepDistance: 50);
    expect(getPageController(tester).page, 0);
    await closeApp(tester);
  });

  testWidgets('reopens a sheet on the last page viewed', (tester) async {
    await openFirstSheet(tester, FakeSheetRepository(sheetCount: 1));
    await tester.tap(find.byIcon(LucideIcons.chevronRight));
    await settle(tester);
    await tester.tap(find.text('Go back'));
    await settle(tester);

    await tester.tap(find.byType(SheetCard));
    await waitForPages(tester);

    expect(find.text('2 / 3'), findsOneWidget);
    expect(getPageController(tester).page, 1);
    await closeApp(tester);
  });

  testWidgets('turns pages with the arrows', (tester) async {
    await openFirstSheet(tester, FakeSheetRepository(sheetCount: 1));

    await tester.tap(find.byIcon(LucideIcons.chevronRight));
    await settle(tester);
    expect(find.text('2 / 3'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('goes back and closes the document', (tester) async {
    final repository = FakeSheetRepository(sheetCount: 1);
    await openFirstSheet(tester, repository);
    expect(repository.pdfDocument.isClosed, isFalse);

    await tester.tap(find.text('Go back'));
    await settle(tester);

    expect(find.byType(ViewerScreen), findsNothing);
    expect(repository.pdfDocument.isClosed, isTrue);
  });

  testWidgets('recovers after a sheet fails to open', (tester) async {
    final repository = FakeSheetRepository(sheetCount: 1);
    await openFirstSheet(tester, repository, shouldFail: true);
    expect(find.text('Could not open this sheet'), findsOneWidget);

    repository.shouldFail = false;
    await tester.tap(find.text('Try again'));
    await waitForPages(tester);
    expect(find.text('1 / 3'), findsOneWidget);
    await closeApp(tester);
  });
}
