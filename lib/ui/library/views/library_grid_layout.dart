import 'dart:math' as math;

import 'package:flutter/widgets.dart';

@immutable
class LibraryGridLayout {
  const LibraryGridLayout({required this.columns, required this.rows});

  factory LibraryGridLayout.fit(Size size) {
    final contentWidth = size.width - padding * 2;
    final contentHeight = size.height - padding * 2;
    final columns = math.max(
      1,
      ((contentWidth + spacing) / (_minCardWidth + spacing)).floor(),
    );
    final cardWidth = (contentWidth - spacing * (columns - 1)) / columns;
    final cardHeight = cardWidth * _paperAspectRatio + _titleHeight;
    final rows = math.max(
      1,
      ((contentHeight + spacing) / (cardHeight + spacing)).floor(),
    );
    return LibraryGridLayout(columns: columns, rows: rows);
  }

  static const double padding = 24;
  static const double spacing = 16;
  static const double _minCardWidth = 130;
  static const double _paperAspectRatio = 1.414;
  static const double _titleHeight = 32;

  final int columns;
  final int rows;

  int get sheetsPerPage => columns * rows;
}
