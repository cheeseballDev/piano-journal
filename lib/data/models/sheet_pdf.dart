import 'package:flutter/foundation.dart';

@immutable
class SheetPdf {
  const SheetPdf({
    required this.id,
    required this.title,
    required this.filePath,
    this.thumbnailPath,
    this.lastPage = 1,
  });

  final String id;
  final String title;
  final String filePath;
  final String? thumbnailPath;
  final int lastPage;
}
