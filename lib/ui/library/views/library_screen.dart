import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/core/widgets/status_message.dart';
import 'package:piano_journal/data/models/backup_result.dart';
import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/data/repositories/backup_repository.dart';
import 'package:piano_journal/data/repositories/sheet_repository.dart';
import 'package:piano_journal/ui/library/view_models/library_view_model.dart';
import 'package:piano_journal/ui/library/views/library_grid_layout.dart';
import 'package:piano_journal/ui/library/views/widgets/add_pdf_button.dart';
import 'package:piano_journal/ui/library/views/widgets/delete_sheet_dialog.dart';
import 'package:piano_journal/ui/library/views/widgets/library_footer.dart';
import 'package:piano_journal/ui/library/views/widgets/library_header.dart';
import 'package:piano_journal/ui/library/views/widgets/library_menu.dart';
import 'package:piano_journal/ui/library/views/widgets/progress_dialog.dart';
import 'package:piano_journal/ui/library/views/widgets/rename_sheet_dialog.dart';
import 'package:piano_journal/ui/library/views/widgets/sheet_grid_page.dart';
import 'package:piano_journal/ui/viewer/views/viewer_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.sheetRepository,
    this.backupRepository,
  });

  final SheetRepository sheetRepository;
  final BackupRepository? backupRepository;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  static const Duration _pageTurnDuration = Duration(milliseconds: 250);
  static const Curve _pageTurnCurve = Curves.easeOutCubic;

  late final LibraryViewModel _viewModel;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _viewModel = LibraryViewModel(
      sheetRepository: widget.sheetRepository,
      backupRepository: widget.backupRepository,
    );
    _viewModel.loadSheets();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _handleSearchChanged(String query) {
    _viewModel.updateSearchQuery(query);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
  }

  void _handlePreviousPressed() {
    _pageController.previousPage(
      duration: _pageTurnDuration,
      curve: _pageTurnCurve,
    );
  }

  void _handleNextPressed() {
    _pageController.nextPage(
      duration: _pageTurnDuration,
      curve: _pageTurnCurve,
    );
  }

  void _syncSheetsPerPage(int sheetsPerPage) {
    if (sheetsPerPage == _viewModel.sheetsPerPage) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _viewModel.updateSheetsPerPage(sheetsPerPage);
      _syncCurrentPage();
    });
  }

  void _handleMenuPressed() {
    showShadSheet<void>(
      context: context,
      side: ShadSheetSide.right,
      builder: (menuContext) => LibraryMenu(
        canBackUp: _viewModel.canBackUp,
        canRestore: _viewModel.canRestore,
        onBackUpPressed: () {
          Navigator.of(menuContext).pop();
          _handleBackUpPressed();
        },
        onRestorePressed: () {
          Navigator.of(menuContext).pop();
          _handleRestorePressed();
        },
      ),
    );
  }

  Future<void> _handleBackUpPressed() async {
    final result = await _showProgressWhile(
      message: 'Backing up your library...',
      task: _viewModel.backUpLibrary,
    );
    if (!mounted) {
      return;
    }
    switch (result) {
      case BackupResult.saved:
        _showToast(
          title: 'Library backed up',
          description: 'Keep the file somewhere safe outside this device.',
        );
      case BackupResult.failed:
        _showToast(
          title: 'Could not back up your library',
          description: 'Check your free space and try again.',
        );
      case BackupResult.cancelled:
        break;
    }
  }

  Future<void> _handleRestorePressed() async {
    final result = await _showProgressWhile(
      message: 'Restoring your library...',
      task: _viewModel.restoreLibrary,
    );
    if (!mounted) {
      return;
    }
    if (result == null) {
      _showToast(
        title: 'Could not restore',
        description: 'Choose a backup file made by Piano Journal.',
      );
      return;
    }
    if (result.isCancelled) {
      return;
    }
    _syncCurrentPage();
    _showToast(
      title: _formatSheetCount(result.restoredCount, 'restored'),
      description: [
        if (result.skippedCount > 0)
          '${result.skippedCount} already in your library.',
        if (result.failedCount > 0)
          '${result.failedCount} could not be restored.',
        if (result.skippedCount + result.failedCount == 0)
          'Your library is ready.',
      ].join(' '),
    );
  }

  Future<T> _showProgressWhile<T>({
    required String message,
    required Future<T> Function() task,
  }) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    showShadDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ProgressDialog(message: message),
    );
    final result = await task();
    if (mounted) {
      navigator.pop();
    }
    return result;
  }

  String _formatSheetCount(int count, String action) {
    return count == 1 ? '1 sheet $action' : '$count sheets $action';
  }

  Future<void> _handleAddPressed() async {
    final result = await _viewModel.importSheets();
    if (!mounted) {
      return;
    }
    if (result == null) {
      _showToast(
        title: 'Could not add PDFs',
        description: 'Something went wrong. Please try again.',
      );
      return;
    }
    if (result.isCancelled) {
      return;
    }
    _showToast(
      title: _formatSheetCount(result.importedCount, 'added'),
      description: result.hasFailures
          ? 'Could not add: ${result.failedNames.join(', ')}'
          : 'Saved on this tablet.',
    );
  }

  Future<void> _handleSheetPressed(SheetPdf sheet) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            ViewerScreen(sheet: sheet, sheetRepository: widget.sheetRepository),
      ),
    );
    if (mounted) {
      await _viewModel.loadSheets();
    }
  }

  Future<void> _handleRenamePressed(SheetPdf sheet) async {
    final title = await showShadDialog<String>(
      context: context,
      builder: (context) => RenameSheetDialog(currentTitle: sheet.title),
    );
    if (!mounted || title == null || title == sheet.title) {
      return;
    }
    final isRenamed = await _viewModel.renameSheet(
      sheetId: sheet.id,
      title: title,
    );
    if (!mounted) {
      return;
    }
    if (!isRenamed) {
      _showToast(
        title: 'Could not rename the sheet',
        description: 'Something went wrong. Please try again.',
      );
      return;
    }
    _syncCurrentPage();
  }

  Future<void> _handleDeletePressed(SheetPdf sheet) async {
    final shouldDelete = await showShadDialog<bool>(
      context: context,
      builder: (context) => DeleteSheetDialog(sheetTitle: sheet.title),
    );
    if (!mounted || shouldDelete != true) {
      return;
    }
    final isDeleted = await _viewModel.deleteSheet(sheet.id);
    if (!mounted) {
      return;
    }
    if (!isDeleted) {
      _showToast(
        title: 'Could not delete the sheet',
        description: 'Something went wrong. Please try again.',
      );
      return;
    }
    _syncCurrentPage();
    _showToast(title: 'Sheet deleted', description: sheet.title);
  }

  void _syncCurrentPage() {
    if (_pageController.hasClients) {
      _pageController.jumpToPage(_viewModel.currentPage);
    }
  }

  void _showToast({required String title, required String description}) {
    ShadToaster.of(context)
        .show(ShadToast(title: Text(title), description: Text(description)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          LibraryHeader(
            onSearchChanged: _handleSearchChanged,
            onMenuPressed: _handleMenuPressed,
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _viewModel,
              builder: (context, child) => LayoutBuilder(builder: _buildBody),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, BoxConstraints constraints) {
    final footerHeight =
        LibraryFooter.height + MediaQuery.paddingOf(context).bottom;
    final layout = LibraryGridLayout.fit(
      Size(constraints.maxWidth, constraints.maxHeight - footerHeight),
    );
    _syncSheetsPerPage(layout.sheetsPerPage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: _buildContent(layout)),
              Positioned(
                right: LibraryGridLayout.padding,
                bottom: LibraryGridLayout.padding,
                child: AddPdfButton(
                  isImporting: _viewModel.isImporting,
                  onPressed: _handleAddPressed,
                ),
              ),
            ],
          ),
        ),
        LibraryFooter(
          currentPage: _viewModel.currentPage,
          pageCount: _viewModel.pageCount,
          onPreviousPressed: _handlePreviousPressed,
          onNextPressed: _handleNextPressed,
        ),
      ],
    );
  }

  Widget _buildContent(LibraryGridLayout layout) {
    switch (_viewModel.status) {
      case LibraryStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case LibraryStatus.error:
        return StatusMessage(
          icon: LucideIcons.circleAlert,
          title: 'Could not load your library',
          description: 'Something went wrong while reading your sheets.',
          action: ShadButton(
            onPressed: _viewModel.loadSheets,
            child: const Text('Try again'),
          ),
        );
      case LibraryStatus.success:
        if (!_viewModel.hasSheets) {
          return const StatusMessage(
            icon: LucideIcons.music,
            title: 'No sheet music yet',
            description: 'Tap the + button to add your first PDF.',
          );
        }
        if (!_viewModel.hasMatches) {
          return StatusMessage(
            icon: LucideIcons.searchX,
            title: 'No matches',
            description: 'Nothing found for "${_viewModel.searchQuery}".',
          );
        }
        return PageView.builder(
          controller: _pageController,
          itemCount: _viewModel.pageCount,
          onPageChanged: _viewModel.setCurrentPage,
          itemBuilder: (context, page) => SheetGridPage(
            sheets: _viewModel.getPageSheets(page),
            layout: layout,
            onSheetPressed: _handleSheetPressed,
            onRenamePressed: _handleRenamePressed,
            onDeletePressed: _handleDeletePressed,
          ),
        );
    }
  }
}
