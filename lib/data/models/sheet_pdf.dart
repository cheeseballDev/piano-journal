import 'package:flutter/foundation.dart';

@immutable
class SheetPdf {
  const SheetPdf({required this.id, required this.title});

  final String id;
  final String title;
}
