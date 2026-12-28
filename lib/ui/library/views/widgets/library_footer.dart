import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/core/theme/app_colors.dart';

class LibraryFooter extends StatelessWidget {
  const LibraryFooter({
    super.key,
    required this.currentPage,
    required this.pageCount,
    required this.onPreviousPressed,
    required this.onNextPressed,
    required this.onAddPressed,
  });

  static const double height = 80;
  static const double _horizontalPadding = 24;
  static const double _controlSize = 48;
  static const double _iconSize = 28;
  static const double _pagerSpacing = 16;

  final int currentPage;
  final int pageCount;
  final VoidCallback onPreviousPressed;
  final VoidCallback onNextPressed;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return ColoredBox(
      color: theme.colorScheme.primary,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (pageCount > 0) _buildPager(theme),
              Positioned(
                right: _horizontalPadding,
                child: Semantics(
                  label: 'Add PDF',
                  child: ShadIconButton(
                    width: _controlSize,
                    height: _controlSize,
                    iconSize: _iconSize,
                    backgroundColor: AppColors.ink,
                    hoverBackgroundColor: AppColors.inkHover,
                    pressedBackgroundColor: AppColors.inkHover,
                    foregroundColor: AppColors.sand,
                    icon: const Icon(LucideIcons.plus),
                    onPressed: onAddPressed,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPager(ShadThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _pagerSpacing,
      children: [
        _buildArrow(
          theme: theme,
          label: 'Previous page',
          icon: LucideIcons.chevronLeft,
          isEnabled: currentPage > 0,
          onPressed: onPreviousPressed,
        ),
        Text(
          '${currentPage + 1} / $pageCount',
          style: theme.textTheme.large.copyWith(
            color: theme.colorScheme.primaryForeground,
          ),
        ),
        _buildArrow(
          theme: theme,
          label: 'Next page',
          icon: LucideIcons.chevronRight,
          isEnabled: currentPage < pageCount - 1,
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
