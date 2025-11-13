class Task {
  final String id;
  final String title;
  final String description;
  final bool isDone;
  final String type; // "easy", "medium", "hard"

  Task({
    required this.id,
    required this.title,
    required this.description,
    this.isDone = false,
    required this.type,
  });

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      isDone: map['isDone'] ?? false,
      type: map['type'] ?? 'easy',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isDone': isDone,
      'type': type,
    };
  }
}
