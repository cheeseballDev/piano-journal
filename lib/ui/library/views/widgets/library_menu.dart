import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class LibraryMenu extends StatelessWidget {
  const LibraryMenu({super.key});

  static const double _width = 384;
  static const double _buttonHeight = 48;

  @override
  Widget build(BuildContext context) {
    return const ShadSheet(
      constraints: BoxConstraints(minWidth: _width, maxWidth: _width),
      scrollable: false,
      title: Text('Menu'),
      description: Text('You are using Piano Journal as a guest.'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Spacer(),
          ShadButton.destructive(
            height: _buttonHeight,
            enabled: false,
            child: Text('Log out'),
          ),
        ],
      ),
    );
  }
}
