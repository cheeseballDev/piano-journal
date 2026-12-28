import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/ui/library/views/widgets/sheet_menu_button.dart';
import 'package:piano_journal/ui/library/views/widgets/sheet_thumbnail.dart';

class SheetCard extends StatefulWidget {
  const SheetCard({
    super.key,
    required this.sheet,
    required this.onPressed,
    required this.onRenamePressed,
    required this.onDeletePressed,
  });

  final SheetPdf sheet;
  final VoidCallback onPressed;
  final VoidCallback onRenamePressed;
  final VoidCallback onDeletePressed;

  @override
  State<SheetCard> createState() => _SheetCardState();
}

class _SheetCardState extends State<SheetCard> {
  static const double _titleSpacing = 8;
  static const double _titleLineHeight = 1.4;
  static const double _menuButtonInset = 4;

  final ShadContextMenuController _menuController = ShadContextMenuController();

  @override
  void dispose() {
    _menuController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _titleSpacing,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildThumbnail(theme),
              Positioned(
                top: _menuButtonInset,
                right: _menuButtonInset,
                child: SheetMenuButton(
                  sheetTitle: widget.sheet.title,
                  controller: _menuController,
                  onRenamePressed: widget.onRenamePressed,
                  onDeletePressed: widget.onDeletePressed,
                ),
              ),
            ],
          ),
        ),
        ExcludeSemantics(
          child: Text(
            widget.sheet.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.small.copyWith(height: _titleLineHeight),
          ),
        ),
      ],
    );
  }

  Widget _buildThumbnail(ShadThemeData theme) {
    return Semantics(
      button: true,
      label: widget.sheet.title,
      excludeSemantics: true,
      onTap: widget.onPressed,
      onLongPress: _menuController.show,
      child: Material(
        color: theme.colorScheme.muted,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: theme.radius,
          side: BorderSide(color: theme.colorScheme.border),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            SheetThumbnail(thumbnailPath: widget.sheet.thumbnailPath),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onPressed,
                onLongPress: _menuController.show,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
