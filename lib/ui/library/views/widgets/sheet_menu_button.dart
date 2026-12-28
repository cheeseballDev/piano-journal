import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class SheetMenuButton extends StatelessWidget {
  const SheetMenuButton({
    super.key,
    required this.sheetTitle,
    required this.controller,
    required this.onRenamePressed,
    required this.onDeletePressed,
  });

  static const double _size = 40;
  static const double _iconSize = 20;
  static const double _itemHeight = 48;
  static const double _menuWidth = 144;
  static const double _backgroundOpacity = 0.9;
  static const ShadAnchorAuto _anchor = ShadAnchorAuto(
    followerAnchor: Alignment.bottomLeft,
    targetAnchor: Alignment.bottomRight,
    fallback: ShadAnchorAuto(
      followerAnchor: Alignment.topLeft,
      targetAnchor: Alignment.topRight,
    ),
  );

  final String sheetTitle;
  final ShadContextMenuController controller;
  final VoidCallback onRenamePressed;
  final VoidCallback onDeletePressed;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colorScheme = theme.colorScheme;

    return ShadContextMenu(
      controller: controller,
      anchor: _anchor,
      constraints: const BoxConstraints(minWidth: _menuWidth),
      items: [
        TapRegion(
          consumeOutsideTaps: true,
          child: Column(
            children: [
              ShadContextMenuItem(
                height: _itemHeight,
                leading: Icon(
                  LucideIcons.pencil,
                  color: colorScheme.foreground,
                ),
                onPressed: onRenamePressed,
                child: const Text('Rename'),
              ),
              ShadContextMenuItem(
                height: _itemHeight,
                leading: Icon(
                  LucideIcons.trash2,
                  color: colorScheme.destructive,
                ),
                textStyle: theme.textTheme.small.copyWith(
                  color: colorScheme.destructive,
                  fontWeight: FontWeight.normal,
                ),
                onPressed: onDeletePressed,
                child: const Text('Delete'),
              ),
            ],
          ),
        ),
      ],
      child: Semantics(
        label: 'Options for $sheetTitle',
        child: ShadIconButton.ghost(
          width: _size,
          height: _size,
          iconSize: _iconSize,
          foregroundColor: colorScheme.primaryForeground,
          backgroundColor: colorScheme.primary.withValues(
            alpha: _backgroundOpacity,
          ),
          decoration: const ShadDecoration(
            shape: BoxShape.circle,
            border: ShadBorder.none,
          ),
          icon: const Icon(LucideIcons.ellipsisVertical),
          onPressed: controller.show,
        ),
      ),
    );
  }
}
