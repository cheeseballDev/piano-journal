import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/data/models/sheet_pdf.dart';

class SheetCard extends StatelessWidget {
  const SheetCard({super.key, required this.sheet, required this.onPressed});

  static const double _iconSize = 32;
  static const double _titleSpacing = 8;
  static const double _titleLineHeight = 1.4;

  final SheetPdf sheet;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Semantics(
      button: true,
      label: sheet.title,
      excludeSemantics: true,
      onTap: onPressed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _titleSpacing,
        children: [
          Expanded(
            child: Material(
              color: theme.colorScheme.muted,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: theme.radius,
                side: BorderSide(color: theme.colorScheme.border),
              ),
              child: InkWell(
                onTap: onPressed,
                child: Center(
                  child: Icon(
                    LucideIcons.music,
                    size: _iconSize,
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
              ),
            ),
          ),
          Text(
            sheet.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.small.copyWith(height: _titleLineHeight),
          ),
        ],
      ),
    );
  }
}
