import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/core/widgets/page_stepper.dart';

class LibraryFooter extends StatelessWidget {
  const LibraryFooter({
    super.key,
    required this.currentPage,
    required this.pageCount,
    required this.onPreviousPressed,
    required this.onNextPressed,
  });

  static const double height = 80;

  final int currentPage;
  final int pageCount;
  final VoidCallback onPreviousPressed;
  final VoidCallback onNextPressed;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: ShadTheme.of(context).colorScheme.primary,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: height,
          child: pageCount == 0
              ? null
              : Center(
                  child: PageStepper(
                    pageNumber: currentPage + 1,
                    pageCount: pageCount,
                    onPreviousPressed: onPreviousPressed,
                    onNextPressed: onNextPressed,
                  ),
                ),
        ),
      ),
    );
  }
}
