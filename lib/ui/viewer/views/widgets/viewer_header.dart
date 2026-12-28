import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/core/widgets/page_stepper.dart';

class ViewerHeader extends StatelessWidget {
  const ViewerHeader({
    super.key,
    required this.title,
    required this.pageNumber,
    required this.pageCount,
    required this.onBackPressed,
    required this.onPreviousPressed,
    required this.onNextPressed,
  });

  static const double _padding = 12;
  static const double _spacing = 16;
  static const double _buttonHeight = 48;
  static const double _iconSize = 28;

  final String title;
  final int pageNumber;
  final int pageCount;
  final VoidCallback onBackPressed;
  final VoidCallback onPreviousPressed;
  final VoidCallback onNextPressed;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final foreground = theme.colorScheme.primaryForeground;

    return ColoredBox(
      color: theme.colorScheme.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: Row(
            spacing: _spacing,
            children: [
              ShadButton.ghost(
                height: _buttonHeight,
                foregroundColor: foreground,
                leading: const Icon(LucideIcons.chevronLeft, size: _iconSize),
                onPressed: onBackPressed,
                child: const Text('Go back'),
              ),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.large.copyWith(color: foreground),
                ),
              ),
              if (pageCount > 0)
                PageStepper(
                  pageNumber: pageNumber,
                  pageCount: pageCount,
                  onPreviousPressed: onPreviousPressed,
                  onNextPressed: onNextPressed,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
