import '../../domain/entities/todo.dart';

class TodoModel extends Todo {
  const TodoModel({
    required super.id,
    required super.title,
    required super.description,
    required super.isCompleted,
    required super.updatedAt,
    required super.dueAt,
    super.isPendingSync = false,
  });

  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      isCompleted: json['is_completed'] ?? json['isCompleted'] ?? false,
      updatedAt:
          json['updated_at'] ??
          json['updatedAt'] ??
          DateTime.now().toIso8601String(),
      dueAt:
          json['due_at'] ?? json['dueAt'] ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'is_completed': isCompleted,
      'updated_at': updatedAt,
      'due_at': dueAt,
    };
  }
}
