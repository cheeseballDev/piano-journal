import 'package:flutter_test/flutter_test.dart';

import 'package:piano_journal/ui/library/view_models/library_view_model.dart';

import '../../fakes/fake_sheet_repository.dart';

void main() {
  const sheetsPerPage = 20;

  Future<LibraryViewModel> createLoadedViewModel(int sheetCount) async {
    final viewModel = LibraryViewModel(
      sheetRepository: FakeSheetRepository(sheetCount: sheetCount),
    );
    addTearDown(viewModel.dispose);
    await viewModel.loadSheets();
    viewModel.updateSheetsPerPage(sheetsPerPage);
    return viewModel;
  }

  test('splits sheets into pages', () async {
    final viewModel = await createLoadedViewModel(45);

    final lastPageSheets = viewModel.getPageSheets(2);

    expect(viewModel.status, LibraryStatus.success);
    expect(viewModel.pageCount, 3);
    expect(lastPageSheets.length, 5);
    expect(lastPageSheets.first.title, 'Sheet 41');
  });

  test('searches without case and returns to the first page', () async {
    final viewModel = await createLoadedViewModel(45);
    viewModel.setCurrentPage(2);

    viewModel.updateSearchQuery('  sHeEt 4 ');

    expect(viewModel.currentPage, 0);
    expect(viewModel.pageCount, 1);
    expect(viewModel.getPageSheets(0).length, 7);
  });

  test('keeps the first visible sheet when the page size changes', () async {
    final viewModel = await createLoadedViewModel(45);
    viewModel.setCurrentPage(2);

    viewModel.updateSheetsPerPage(16);

    expect(viewModel.currentPage, 2);
    expect(
      viewModel.getPageSheets(2).map((sheet) => sheet.title),
      contains('Sheet 41'),
    );
  });

  test('reports an error and recovers on retry', () async {
    final repository = FakeSheetRepository(sheetCount: 1, shouldFail: true);
    final viewModel = LibraryViewModel(sheetRepository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.loadSheets();
    expect(viewModel.status, LibraryStatus.error);

    repository.shouldFail = false;
    await viewModel.loadSheets();
    expect(viewModel.status, LibraryStatus.success);
    expect(viewModel.hasSheets, isTrue);
  });

  test('moves back a page when the last page becomes empty', () async {
    final viewModel = await createLoadedViewModel(41);
    viewModel.setCurrentPage(2);

    final isDeleted = await viewModel.deleteSheet('fake-41');

    expect(isDeleted, isTrue);
    expect(viewModel.pageCount, 2);
    expect(viewModel.currentPage, 1);
  });

  test('stays on page zero when the only sheet is deleted', () async {
    final viewModel = await createLoadedViewModel(1);

    await viewModel.deleteSheet('fake-1');

    expect(viewModel.hasSheets, isFalse);
    expect(viewModel.currentPage, 0);
  });

  test('updates the search results after a rename', () async {
    final viewModel = await createLoadedViewModel(5);
    viewModel.updateSearchQuery('sheet 3');

    await viewModel.renameSheet(sheetId: 'fake-3', title: 'Clair de Lune');
    expect(viewModel.hasMatches, isFalse);

    viewModel.updateSearchQuery('clair');
    expect(viewModel.getPageSheets(0).single.id, 'fake-3');
  });

  test('keeps the library when renaming or deleting fails', () async {
    final repository = FakeSheetRepository(sheetCount: 2);
    final viewModel = LibraryViewModel(sheetRepository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.loadSheets();
    repository.shouldFail = true;

    expect(await viewModel.deleteSheet('fake-1'), isFalse);
    expect(
      await viewModel.renameSheet(sheetId: 'fake-1', title: 'New'),
      isFalse,
    );
    expect(viewModel.status, LibraryStatus.success);
    expect(repository.sheets.length, 2);
  });

  test('prepares pages in the background after loading', () async {
    final repository = FakeSheetRepository(sheetCount: 1);
    final viewModel = LibraryViewModel(sheetRepository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.loadSheets();

    expect(repository.prepareCount, 1);
  });
}
