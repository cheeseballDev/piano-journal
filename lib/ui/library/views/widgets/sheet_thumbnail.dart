import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class SheetThumbnail extends StatelessWidget {
  const SheetThumbnail({super.key, required this.thumbnailPath});

  static const double _iconSize = 32;

  final String? thumbnailPath;

  @override
  Widget build(BuildContext context) {
    final imagePath = thumbnailPath;
    if (imagePath == null) {
      return _buildPlaceholder(context);
    }
    return ColoredBox(
      color: Colors.white,
      child: Image.file(
        File(imagePath),
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) =>
            _buildPlaceholder(context),
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final theme = ShadTheme.of(context);

    return ColoredBox(
      color: theme.colorScheme.muted,
      child: Center(
        child: Icon(
          LucideIcons.music,
          size: _iconSize,
          color: theme.colorScheme.mutedForeground,
        ),
      ),
    );
  }
}
