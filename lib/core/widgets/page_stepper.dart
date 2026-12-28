import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class PageStepper extends StatelessWidget {
  const PageStepper({
    super.key,
    required this.pageNumber,
    required this.pageCount,
    required this.onPreviousPressed,
    required this.onNextPressed,
  });

  static const double _controlSize = 48;
  static const double _iconSize = 28;
  static const double _spacing = 16;

  final int pageNumber;
  final int pageCount;
  final VoidCallback onPreviousPressed;
  final VoidCallback onNextPressed;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _spacing,
      children: [
        _buildArrow(
          theme: theme,
          label: 'Previous page',
          icon: LucideIcons.chevronLeft,
          isEnabled: pageNumber > 1,
          onPressed: onPreviousPressed,
        ),
        Text(
          '$pageNumber / $pageCount',
          style: theme.textTheme.large.copyWith(
            color: theme.colorScheme.primaryForeground,
          ),
        ),
        _buildArrow(
          theme: theme,
          label: 'Next page',
          icon: LucideIcons.chevronRight,
          isEnabled: pageNumber < pageCount,
          onPressed: onNextPressed,
        ),
      ],
    );
  }

  Widget _buildArrow({
    required ShadThemeData theme,
    required String label,
    required IconData icon,
    required bool isEnabled,
    required VoidCallback onPressed,
  }) {
    return Semantics(
      label: label,
      child: ShadIconButton.ghost(
        width: _controlSize,
        height: _controlSize,
        iconSize: _iconSize,
        enabled: isEnabled,
        foregroundColor: theme.colorScheme.primaryForeground,
        icon: Icon(icon),
        onPressed: onPressed,
      ),
    );
  }
}
