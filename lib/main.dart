import 'package:material_ui/material_ui.dart';

import 'package:piano_journal/app.dart';
import 'package:piano_journal/data/repositories/sample_sheet_repository.dart';

void main() {
  runApp(const PianoJournalApp(sheetRepository: SampleSheetRepository()));
}
