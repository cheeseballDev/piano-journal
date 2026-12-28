import 'package:flutter/foundation.dart';

@immutable
class BackupSheet {
  const BackupSheet({
    required this.id,
    required this.title,
    required this.pageCount,
    required this.lastPage,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BackupSheet.fromJson(Map<String, Object?> json) {
    if (json
        case {
          'id': final String id,
          'title': final String title,
          'pageCount': final int pageCount,
          'lastPage': final int lastPage,
          'createdAt': final String createdAt,
          'updatedAt': final String updatedAt,
        }
        when _idPattern.hasMatch(id) && pageCount >= 1) {
      return BackupSheet(
        id: id,
        title: title,
        pageCount: pageCount,
        lastPage: lastPage.clamp(1, pageCount),
        createdAt: DateTime.parse(createdAt),
        updatedAt: DateTime.parse(updatedAt),
      );
    }
    throw const FormatException('Invalid sheet in backup');
  }

  static final RegExp _idPattern = RegExp(r'^[0-9a-f]{32}$');

  final String id;
  final String title;
  final int pageCount;
  final int lastPage;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'title': title,
      'pageCount': pageCount,
      'lastPage': lastPage,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }
}
