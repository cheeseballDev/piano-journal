import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class LibraryMessage extends StatelessWidget {
  const LibraryMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.action,
  });

  static const double _iconSize = 56;
  static const double _spacing = 12;

  final IconData icon;
  final String title;
  final String description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: _spacing,
        children: [
          Icon(icon, size: _iconSize, color: theme.colorScheme.mutedForeground),
          Text(title, style: theme.textTheme.h4),
          Text(description, style: theme.textTheme.muted),
          ?action,
        ],
      ),
    );
  }
}
