import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/app.dart';
import 'package:piano_journal/core/theme/app_colors.dart';
import 'package:piano_journal/core/theme/app_theme.dart';
import 'package:piano_journal/ui/library/views/library_screen.dart';

import 'fakes/fake_sheet_repository.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('opens the library with the ${brightness.name} theme', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await tester.pumpWidget(
        PianoJournalApp(sheetRepository: FakeSheetRepository()),
      );
      await tester.pumpAndSettle();

      final theme = ShadTheme.of(tester.element(find.byType(LibraryScreen)));

      expect(find.text('No sheet music yet'), findsOneWidget);
      expect(theme.brightness, brightness);
      expect(theme.colorScheme.primary, AppColors.sand);
      expect(theme.textTheme.p.fontFamily, AppTheme.fontFamily);
      expect(theme.textTheme.muted.color, theme.colorScheme.mutedForeground);
    });
  }
}
