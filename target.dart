class Target {
  final String id;
  String title;
  String description;
  DateTime deadline;
  bool isCompleted;

  Target({
    required this.id,
    required this.title,
    this.description = '',
    required this.deadline,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'deadline': deadline.toIso8601String(),
        'isCompleted': isCompleted,
      };

  factory Target.fromJson(Map<String, dynamic> json) => Target(
        id: json['id'] as String,
        title: json['title'] as String,
        description: (json['description'] ?? '') as String,
        deadline: DateTime.parse(json['deadline'] as String),
        isCompleted: (json['isCompleted'] ?? false) as bool,
      );
}
