import 'package:material_ui/material_ui.dart';
import 'package:pdfx/pdfx.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/data/services/sheet_document.dart';
import 'package:piano_journal/ui/viewer/views/sheet_page_image.dart';

class SheetPageView extends StatefulWidget {
  const SheetPageView({
    super.key,
    required this.document,
    required this.pageController,
    required this.onPageChanged,
    required this.onPreviousFlicked,
    required this.onNextFlicked,
  });

  final SheetDocument document;
  final PageController pageController;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onPreviousFlicked;
  final VoidCallback onNextFlicked;

  @override
  State<SheetPageView> createState() => _SheetPageViewState();
}

class _SheetPageViewState extends State<SheetPageView> {
  static const double _maxZoom = 3;
  static const double _minFlickVelocity = 300;
  static const int _openingRadius = 1;
  static const int _decodeRadius = 3;

  final Set<SheetPageImage> _decodedPages = {};
  bool _isZoomed = false;
  bool _hasStarted = false;
  bool _isReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasStarted) {
      _hasStarted = true;
      _prepareFirstPages();
    }
  }

  @override
  void dispose() {
    for (final page in _decodedPages) {
      page.evict();
    }
    super.dispose();
  }

  Future<void> _prepareFirstPages() async {
    final pageNumber = widget.pageController.initialPage + 1;
    await _decodeAround(pageNumber, radius: _openingRadius);
    if (!mounted) {
      return;
    }
    setState(() => _isReady = true);
    await _decodeAround(pageNumber, radius: _decodeRadius);
  }

  Future<void> _decodeAround(int pageNumber, {required int radius}) async {
    await Future.wait([
      for (var distance = 0; distance <= radius; distance++)
        for (final candidate in {pageNumber + distance, pageNumber - distance})
          if (candidate >= 1 && candidate <= widget.document.pageCount)
            _decodePage(candidate),
    ]);
  }

  Future<void> _decodePage(int pageNumber) {
    final page = _createPageImage(pageNumber);
    _decodedPages.add(page);
    return precacheImage(
      page,
      context,
      onError: (error, stackTrace) =>
          debugPrint('Failed to prepare page $pageNumber: $error'),
    );
  }

  SheetPageImage _createPageImage(int pageNumber) {
    return SheetPageImage(
      documentId: widget.document.id,
      pageNumber: pageNumber,
      bytes: widget.document.loadPage(pageNumber),
    );
  }

  void _handlePageChanged(int index) {
    _isZoomed = false;
    widget.onPageChanged(index + 1);
    _decodeAround(index + 1, radius: _decodeRadius);
  }

  void _handleZoomChanged(PhotoViewScaleState scaleState) {
    _isZoomed = scaleState != PhotoViewScaleState.initial;
  }

  void _handleGestureEnd(ScaleEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond;
    final isHorizontalFlick =
        velocity.dx.abs() > _minFlickVelocity &&
        velocity.dx.abs() > velocity.dy.abs();
    if (_isZoomed || details.pointerCount > 0 || !isHorizontalFlick) {
      return;
    }
    if (velocity.dx < 0) {
      widget.onNextFlicked();
    } else {
      widget.onPreviousFlicked();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isReady) {
      return const Center(child: CircularProgressIndicator());
    }
    return PhotoViewGallery.builder(
      pageController: widget.pageController,
      itemCount: widget.document.pageCount,
      allowImplicitScrolling: true,
      onPageChanged: _handlePageChanged,
      scaleStateChangedCallback: _handleZoomChanged,
      backgroundDecoration: BoxDecoration(
        color: ShadTheme.of(context).colorScheme.background,
      ),
      loadingBuilder: (context, progress) =>
          const Center(child: CircularProgressIndicator()),
      builder: (context, index) => PhotoViewGalleryPageOptions(
        imageProvider: _createPageImage(index + 1),
        initialScale: PhotoViewComputedScale.contained,
        minScale: PhotoViewComputedScale.contained,
        maxScale: PhotoViewComputedScale.contained * _maxZoom,
        filterQuality: FilterQuality.medium,
        onScaleEnd: (context, details, value) => _handleGestureEnd(details),
      ),
    );
  }
}
