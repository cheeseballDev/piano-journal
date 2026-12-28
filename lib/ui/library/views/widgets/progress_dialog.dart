import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ProgressDialog extends StatelessWidget {
  const ProgressDialog({super.key, required this.message});

  static const double _spacing = 16;
  static const double _indicatorSize = 24;

  final String message;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: ShadDialog(
        closeIcon: const SizedBox.shrink(),
        child: Row(
          spacing: _spacing,
          children: [
            const SizedBox.square(
              dimension: _indicatorSize,
              child: CircularProgressIndicator(),
            ),
            Expanded(
              child: Text(message, style: ShadTheme.of(context).textTheme.p),
            ),
          ],
        ),
      ),
    );
  }
}
