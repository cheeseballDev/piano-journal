import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class LibraryMenu extends StatelessWidget {
  const LibraryMenu({
    super.key,
    required this.canBackUp,
    required this.canRestore,
    required this.onBackUpPressed,
    required this.onRestorePressed,
  });

  static const double _width = 384;
  static const double _buttonHeight = 48;
  static const double _spacing = 12;
  static const double _topSpacing = 24;

  final bool canBackUp;
  final bool canRestore;
  final VoidCallback onBackUpPressed;
  final VoidCallback onRestorePressed;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return ShadSheet(
      constraints: const BoxConstraints(minWidth: _width, maxWidth: _width),
      scrollable: false,
      title: const Text('Menu'),
      description: const Text('Your sheets are stored only on this device.'),
      child: Padding(
        padding: const EdgeInsets.only(top: _topSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _spacing,
          children: [
            ShadButton(
              height: _buttonHeight,
              enabled: canBackUp,
              onPressed: onBackUpPressed,
              leading: const Icon(LucideIcons.archive),
              child: const Text('Back up library'),
            ),
            ShadButton.outline(
              height: _buttonHeight,
              enabled: canRestore,
              foregroundColor: theme.colorScheme.foreground,
              onPressed: onRestorePressed,
              leading: const Icon(LucideIcons.archiveRestore),
              child: const Text('Restore from backup'),
            ),
            Text(
              'A backup is one file with all your PDFs, titles and last pages. '
              'Save it outside this device, such as in Google Drive.',
              style: theme.textTheme.muted,
            ),
            const Spacer(),
            const ShadButton.destructive(
              height: _buttonHeight,
              enabled: false,
              child: Text('Log out'),
            ),
          ],
        ),
      ),
    );
  }
}
