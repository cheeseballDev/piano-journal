import 'package:flutter/foundation.dart';

@immutable
class ImportResult {
  const ImportResult({this.importedCount = 0, this.failedNames = const []});

  final int importedCount;
  final List<String> failedNames;

  bool get hasFailures => failedNames.isNotEmpty;
  bool get isCancelled => importedCount == 0 && !hasFailures;
}
