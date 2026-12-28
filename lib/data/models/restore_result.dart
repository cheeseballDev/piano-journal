import 'package:flutter/foundation.dart';

@immutable
class RestoreResult {
  const RestoreResult({
    this.restoredCount = 0,
    this.skippedCount = 0,
    this.failedCount = 0,
  }) : isCancelled = false;

  const RestoreResult.cancelled()
    : restoredCount = 0,
      skippedCount = 0,
      failedCount = 0,
      isCancelled = true;

  final int restoredCount;
  final int skippedCount;
  final int failedCount;
  final bool isCancelled;
}
