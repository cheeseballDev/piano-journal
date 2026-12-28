import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/core/theme/app_theme.dart';
import 'package:piano_journal/data/repositories/backup_repository.dart';
import 'package:piano_journal/data/repositories/sheet_repository.dart';
import 'package:piano_journal/ui/library/views/library_screen.dart';

class PianoJournalApp extends StatelessWidget {
  const PianoJournalApp({
    super.key,
    required this.sheetRepository,
    this.backupRepository,
  });

  final SheetRepository sheetRepository;
  final BackupRepository? backupRepository;

  @override
  Widget build(BuildContext context) {
    return ShadApp.custom(
      themeMode: ThemeMode.system,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      appBuilder: (context) {
        return MaterialApp(
          title: 'Piano Journal',
          debugShowCheckedModeBanner: false,
          theme: Theme.of(context),
          localizationsDelegates: const [
            GlobalShadLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          builder: (context, child) => ShadAppBuilder(child: child),
          home: LibraryScreen(
            sheetRepository: sheetRepository,
            backupRepository: backupRepository,
          ),
        );
      },
    );
  }
}
