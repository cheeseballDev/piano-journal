import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class RenameSheetDialog extends StatefulWidget {
  const RenameSheetDialog({super.key, required this.currentTitle});

  final String currentTitle;

  @override
  State<RenameSheetDialog> createState() => _RenameSheetDialogState();
}

class _RenameSheetDialogState extends State<RenameSheetDialog> {
  static const int _maxTitleLength = 255;
  static const double _inputSpacing = 12;

  late final TextEditingController _titleController;

  bool get _canSave => _titleController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.currentTitle)
      ..selection = TextSelection(
        baseOffset: 0,
        extentOffset: widget.currentTitle.length,
      );
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _handleCancelPressed() {
    Navigator.of(context).pop();
  }

  void _handleSavePressed() {
    if (_canSave) {
      Navigator.of(context).pop(_titleController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ShadDialog(
      title: const Text('Rename sheet'),
      actions: [
        ShadButton.outline(
          onPressed: _handleCancelPressed,
          child: const Text('Cancel'),
        ),
        ListenableBuilder(
          listenable: _titleController,
          builder: (context, child) => ShadButton(
            enabled: _canSave,
            onPressed: _handleSavePressed,
            child: const Text('Save'),
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _inputSpacing),
        child: ShadInput(
          controller: _titleController,
          autofocus: true,
          maxLength: _maxTitleLength,
          placeholder: const Text('Title'),
          textInputAction: TextInputAction.done,
          onEditingComplete: _handleSavePressed,
        ),
      ),
    );
  }
}
