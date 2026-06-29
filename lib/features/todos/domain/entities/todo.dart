class Todo {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final String updatedAt;
  final String dueAt;
  final bool isPendingSync; // Custom flag to indicate item was updated offline

  const Todo({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.updatedAt,
    required this.dueAt,
    this.isPendingSync = false,
  });

  Todo copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    String? updatedAt,
    String? dueAt,
    bool? isPendingSync,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      updatedAt: updatedAt ?? this.updatedAt,
      dueAt: dueAt ?? this.dueAt,
      isPendingSync: isPendingSync ?? this.isPendingSync,
    );
  }
}
