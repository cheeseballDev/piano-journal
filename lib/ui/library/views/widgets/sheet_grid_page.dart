import 'package:material_ui/material_ui.dart';

import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/ui/library/views/library_grid_layout.dart';
import 'package:piano_journal/ui/library/views/widgets/sheet_card.dart';

class SheetGridPage extends StatelessWidget {
  const SheetGridPage({
    super.key,
    required this.sheets,
    required this.layout,
    required this.onSheetPressed,
    required this.onRenamePressed,
    required this.onDeletePressed,
  });

  final List<SheetPdf> sheets;
  final LibraryGridLayout layout;
  final ValueChanged<SheetPdf> onSheetPressed;
  final ValueChanged<SheetPdf> onRenamePressed;
  final ValueChanged<SheetPdf> onDeletePressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(LibraryGridLayout.padding),
      child: Column(
        spacing: LibraryGridLayout.spacing,
        children: [
          for (var row = 0; row < layout.rows; row++)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LibraryGridLayout.spacing,
                children: [
                  for (var column = 0; column < layout.columns; column++)
                    Expanded(child: _buildCell(row * layout.columns + column)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCell(int index) {
    if (index >= sheets.length) {
      return const SizedBox.shrink();
    }
    final sheet = sheets[index];
    return SheetCard(
      key: ValueKey(sheet.id),
      sheet: sheet,
      onPressed: () => onSheetPressed(sheet),
      onRenamePressed: () => onRenamePressed(sheet),
      onDeletePressed: () => onDeletePressed(sheet),
    );
  }
}
