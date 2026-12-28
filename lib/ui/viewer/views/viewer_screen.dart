import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/core/widgets/status_message.dart';
import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/data/repositories/sheet_repository.dart';
import 'package:piano_journal/ui/viewer/view_models/viewer_view_model.dart';
import 'package:piano_journal/ui/viewer/views/widgets/sheet_page_view.dart';
import 'package:piano_journal/ui/viewer/views/widgets/viewer_header.dart';

class ViewerScreen extends StatefulWidget {
  const ViewerScreen({
    super.key,
    required this.sheet,
    required this.sheetRepository,
  });

  final SheetPdf sheet;
  final SheetRepository sheetRepository;

  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  static const Duration _pageTurnDuration = Duration(milliseconds: 250);
  static const Curve _pageTurnCurve = Curves.easeOutCubic;

  late final ViewerViewModel _viewModel;
  late final PageController _pageController = PageController(
    initialPage: widget.sheet.lastPage - 1,
  );

  @override
  void initState() {
    super.initState();
    _viewModel = ViewerViewModel(
      sheet: widget.sheet,
      sheetRepository: widget.sheetRepository,
    );
    _viewModel.openSheet();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _viewModel.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, child) => Column(
          children: [
            ViewerHeader(
              title: widget.sheet.title,
              pageNumber: _viewModel.pageNumber,
              pageCount: _viewModel.pageCount,
              onBackPressed: () => Navigator.of(context).pop(),
              onPreviousPressed: _handlePreviousPressed,
              onNextPressed: _handleNextPressed,
            ),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final document = _viewModel.document;
    if (_viewModel.status == ViewerStatus.error) {
      return StatusMessage(
        icon: LucideIcons.circleAlert,
        title: 'Could not open this sheet',
        description: 'The PDF may be missing or damaged.',
        action: ShadButton(
          onPressed: _viewModel.openSheet,
          child: const Text('Try again'),
        ),
      );
    }
    if (document == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return SheetPageView(
      document: document,
      pageController: _pageController,
      onPageChanged: _viewModel.setPageNumber,
      onPreviousFlicked: _handlePreviousPressed,
      onNextFlicked: _handleNextPressed,
    );
  }
}
