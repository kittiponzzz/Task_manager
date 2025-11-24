// Simple Task model with JSON (de)serialization
class Task {
  final String id;
  String title;
  String description;
  DateTime? dueDate;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.isCompleted = false,
  });

  // Update fields in place (mutable model)
  void update({
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  }) {
    if (title != null) this.title = title;
    if (description != null) this.description = description;
    if (dueDate != null) this.dueDate = dueDate;
    if (isCompleted != null) this.isCompleted = isCompleted;
  }

  bool isOverdue({DateTime? now}) {
    final effectiveNow = now ?? DateTime.now();
    if (dueDate == null) return false;
    return effectiveNow.isAfter(dueDate!);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'dueDate': dueDate?.toIso8601String(),
        'isCompleted': isCompleted,
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    final due = json['dueDate'] as String?;
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: (json['description'] as String?) ?? '',
      dueDate: due != null ? DateTime.parse(due) : null,
      isCompleted: (json['isCompleted'] as bool?) ?? false,
    );
  }

  @override
  String toString() {
    final status = isCompleted ? 'Completed' : 'Pending';
    final dueText =
        dueDate != null ? 'Due: ${dueDate!.toLocal().toString().split(' ')[0]}' : 'No due date';
    return '[$id] $title ($status) - $dueText';
  }
}
