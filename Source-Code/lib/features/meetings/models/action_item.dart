class ActionItem {
  const ActionItem({
    required this.id,
    required this.title,
    required this.assignee,
    required this.dueDate,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String assignee;
  final String dueDate;
  final bool isCompleted;

  ActionItem copyWith({
    String? id,
    String? title,
    String? assignee,
    String? dueDate,
    bool? isCompleted,
  }) {
    return ActionItem(
      id: id ?? this.id,
      title: title ?? this.title,
      assignee: assignee ?? this.assignee,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'assignee': assignee,
      'dueDate': dueDate,
      'isCompleted': isCompleted,
    };
  }

  factory ActionItem.fromJson(Map<String, dynamic> json) {
    return ActionItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      assignee: json['assignee'] as String? ?? 'Unassigned',
      dueDate: json['dueDate'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}
