import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/data/repositories/sheet_repository.dart';
import 'package:piano_journal/ui/library/view_models/library_view_model.dart';
import 'package:piano_journal/ui/library/views/library_grid_layout.dart';
import 'package:piano_journal/ui/library/views/widgets/library_footer.dart';
import 'package:piano_journal/ui/library/views/widgets/library_header.dart';
import 'package:piano_journal/ui/library/views/widgets/library_menu.dart';
import 'package:piano_journal/ui/library/views/widgets/library_message.dart';
import 'package:piano_journal/ui/library/views/widgets/sheet_grid_page.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.sheetRepository});

  final SheetRepository sheetRepository;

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
    _viewModel = LibraryViewModel(sheetRepository: widget.sheetRepository);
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
      if (_pageController.hasClients) {
        _pageController.jumpToPage(_viewModel.currentPage);
      }
    });
  }

  void _handleMenuPressed() {
    showShadSheet<void>(
      context: context,
      side: ShadSheetSide.right,
      builder: (context) => const LibraryMenu(),
    );
  }

  void _handleAddPressed() {
    _showToast(
      title: 'Add PDF',
      description: 'Importing your own PDFs comes in step 4.',
    );
  }

  void _handleSheetPressed(SheetPdf sheet) {
    _showToast(
      title: sheet.title,
      description: 'The page-by-page viewer comes in step 3.',
    );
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
        Expanded(child: _buildContent(layout)),
        LibraryFooter(
          currentPage: _viewModel.currentPage,
          pageCount: _viewModel.pageCount,
          onPreviousPressed: _handlePreviousPressed,
          onNextPressed: _handleNextPressed,
          onAddPressed: _handleAddPressed,
        ),
      ],
    );
  }

  Widget _buildContent(LibraryGridLayout layout) {
    switch (_viewModel.status) {
      case LibraryStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case LibraryStatus.error:
        return LibraryMessage(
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
          return const LibraryMessage(
            icon: LucideIcons.music,
            title: 'No sheet music yet',
            description: 'Your PDFs will appear here.',
          );
        }
        if (!_viewModel.hasMatches) {
          return LibraryMessage(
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
          ),
        );
    }
  }
}
