import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum NoteLabel { personal, work, ideas, important }

extension NoteLabelX on NoteLabel {
  String get label {
    switch (this) {
      case NoteLabel.personal:
        return 'Personal';
      case NoteLabel.work:
        return 'Work';
      case NoteLabel.ideas:
        return 'Ideas';
      case NoteLabel.important:
        return 'Important';
    }
  }

  Color get color {
    switch (this) {
      case NoteLabel.personal:
        return AppColors.personal;
      case NoteLabel.work:
        return AppColors.work;
      case NoteLabel.ideas:
        return AppColors.ideas;
      case NoteLabel.important:
        return AppColors.important;
    }
  }

  IconData get icon {
    switch (this) {
      case NoteLabel.personal:
        return Icons.person_rounded;
      case NoteLabel.work:
        return Icons.work_rounded;
      case NoteLabel.ideas:
        return Icons.lightbulb_rounded;
      case NoteLabel.important:
        return Icons.push_pin_rounded;
    }
  }
}

class Note {
  final String id;
  String title;
  String content;
  NoteLabel label;
  bool pinned;
  DateTime createdAt;
  DateTime updatedAt;

  Note({
    required this.id,
    this.title = '',
    this.content = '',
    this.label = NoteLabel.personal,
    this.pinned = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  bool get isEmpty => title.trim().isEmpty && content.trim().isEmpty;

  /// A short one-line preview of the content, for list rows.
  String get preview {
    final flattened = content.replaceAll('\n', ' ').trim();
    return flattened;
  }

  Note copyWith({
    String? title,
    String? content,
    NoteLabel? label,
    bool? pinned,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      label: label ?? this.label,
      pinned: pinned ?? this.pinned,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'label': label.name,
      'pinned': pinned,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<dynamic, dynamic> map) {
    return Note(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      label: _parseLabel(map['label'] as String?),
      pinned: map['pinned'] as bool? ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  static NoteLabel _parseLabel(String? name) {
    if (name == null) return NoteLabel.personal;
    return NoteLabel.values.firstWhere(
      (e) => e.name == name,
      orElse: () => NoteLabel.personal,
    );
  }
}
