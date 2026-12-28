import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class AddPdfButton extends StatelessWidget {
  const AddPdfButton({
    super.key,
    required this.isImporting,
    required this.onPressed,
  });

  static const double _size = 72;
  static const double _iconSize = 32;
  static const List<BoxShadow> _shadows = [
    BoxShadow(color: Color(0x40000000), blurRadius: 12, offset: Offset(0, 4)),
  ];

  final bool isImporting;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Semantics(
      label: 'Add PDF',
      child: ShadIconButton(
        width: _size,
        height: _size,
        iconSize: _iconSize,
        decoration: const ShadDecoration(
          shape: BoxShape.circle,
          border: ShadBorder.none,
        ),
        shadows: _shadows,
        icon: isImporting
            ? SizedBox.square(
                dimension: _iconSize,
                child: CircularProgressIndicator(
                  color: theme.colorScheme.primaryForeground,
                ),
              )
            : const Icon(LucideIcons.plus),
        onPressed: isImporting ? null : onPressed,
      ),
    );
  }
}
