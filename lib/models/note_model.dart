import 'package:flutter/material.dart';

class Note {
  final String id;
  final String title;
  final String content;
  final String tag;
  final DateTime createdDate;
  final DateTime modifiedDate;
  final Color color;
  final bool isPinned;
  final bool isArchived;
  final List<String> labels;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.tag,
    required this.createdDate,
    required this.modifiedDate,
    this.color = const Color(0xFFFEF3C7),
    this.isPinned = false,
    this.isArchived = false,
    this.labels = const [],
  });

  // Convert Note to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'tag': tag,
    'createdDate': createdDate.toIso8601String(),
    'modifiedDate': modifiedDate.toIso8601String(),
    'colorValue': color.value,
    'isPinned': isPinned,
    'isArchived': isArchived,
    'labels': labels,
  };

  // Create Note from JSON
  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'] as String,
    title: json['title'] as String,
    content: json['content'] as String,
    tag: json['tag'] as String,
    createdDate: DateTime.parse(json['createdDate'] as String),
    modifiedDate: DateTime.parse(json['modifiedDate'] as String),
    color: Color(json['colorValue'] as int? ?? 0xFFFEF3C7),
    isPinned: json['isPinned'] as bool? ?? false,
    isArchived: json['isArchived'] as bool? ?? false,
    labels: List<String>.from(json['labels'] as List? ?? []),
  );

  // Create a copy with modifications
  Note copyWith({
    String? id,
    String? title,
    String? content,
    String? tag,
    DateTime? createdDate,
    DateTime? modifiedDate,
    Color? color,
    bool? isPinned,
    bool? isArchived,
    List<String>? labels,
  }) => Note(
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    tag: tag ?? this.tag,
    createdDate: createdDate ?? this.createdDate,
    modifiedDate: modifiedDate ?? this.modifiedDate,
    color: color ?? this.color,
    isPinned: isPinned ?? this.isPinned,
    isArchived: isArchived ?? this.isArchived,
    labels: labels ?? this.labels,
  );

  @override
  String toString() => 'Note(id: $id, title: $title, tag: $tag)';
}