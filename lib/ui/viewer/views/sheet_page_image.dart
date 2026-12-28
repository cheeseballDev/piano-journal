import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@immutable
class SheetPageImage extends ImageProvider<SheetPageImage> {
  const SheetPageImage({
    required this.documentId,
    required this.pageNumber,
    required this.bytes,
  });

  final String documentId;
  final int pageNumber;
  final Future<Uint8List> bytes;

  @override
  Future<SheetPageImage> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture(this);
  }

  @override
  ImageStreamCompleter loadImage(
    SheetPageImage key,
    ImageDecoderCallback decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _createCodec(decode),
      scale: 1,
      debugLabel: 'Page $pageNumber',
    );
  }

  Future<ui.Codec> _createCodec(ImageDecoderCallback decode) async {
    return decode(await ui.ImmutableBuffer.fromUint8List(await bytes));
  }

  @override
  bool operator ==(Object other) {
    return other is SheetPageImage &&
        other.documentId == documentId &&
        other.pageNumber == pageNumber;
  }

  @override
  int get hashCode => Object.hash(documentId, pageNumber);
}
