import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class LibraryHeader extends StatelessWidget {
  const LibraryHeader({
    super.key,
    required this.onSearchChanged,
    required this.onMenuPressed,
  });

  static const double _horizontalPadding = 24;
  static const double _verticalPadding = 20;
  static const double _spacing = 16;
  static const double _controlSize = 48;
  static const double _searchPadding = 14;
  static const double _searchIconSize = 20;
  static const double _menuIconSize = 28;

  final ValueChanged<String> onSearchChanged;
  final VoidCallback onMenuPressed;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return ColoredBox(
      color: theme.colorScheme.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _horizontalPadding,
            vertical: _verticalPadding,
          ),
          child: Row(
            spacing: _spacing,
            children: [
              Expanded(
                child: ShadInput(
                  padding: const EdgeInsets.all(_searchPadding),
                  crossAxisAlignment: CrossAxisAlignment.center,
                  decoration: ShadDecoration(
                    color: theme.colorScheme.background,
                  ),
                  leading: Icon(
                    LucideIcons.search,
                    size: _searchIconSize,
                    color: theme.colorScheme.mutedForeground,
                  ),
                  placeholder: const Text('Search your sheets'),
                  textInputAction: TextInputAction.search,
                  onChanged: onSearchChanged,
                ),
              ),
              Semantics(
                label: 'Open menu',
                child: ShadIconButton.ghost(
                  width: _controlSize,
                  height: _controlSize,
                  iconSize: _menuIconSize,
                  foregroundColor: theme.colorScheme.primaryForeground,
                  icon: const Icon(LucideIcons.menu),
                  onPressed: onMenuPressed,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
