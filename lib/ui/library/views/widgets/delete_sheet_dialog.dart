import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class DeleteSheetDialog extends StatelessWidget {
  const DeleteSheetDialog({super.key, required this.sheetTitle});

  static const double _descriptionSpacing = 8;

  final String sheetTitle;

  @override
  Widget build(BuildContext context) {
    return ShadDialog.alert(
      title: const Text('Delete this sheet?'),
      description: Padding(
        padding: const EdgeInsets.only(bottom: _descriptionSpacing),
        child: Text(
          '"$sheetTitle" will be removed from Piano Journal. This cannot be '
          'undone. The original file you added it from is not touched.',
        ),
      ),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ShadButton.destructive(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
