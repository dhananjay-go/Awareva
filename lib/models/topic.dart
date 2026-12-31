class Topic {
  const Topic({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.iconName = 'lightbulb',
    this.estimatedMinutes = 5,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String iconName;
  final int estimatedMinutes;
  final bool isCompleted;

  Topic copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? iconName,
    int? estimatedMinutes,
    bool? isCompleted,
  }) {
    return Topic(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      iconName: iconName ?? this.iconName,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      iconName: json['iconName'] as String? ?? 'lightbulb',
      estimatedMinutes: json['estimatedMinutes'] as int? ?? 5,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'iconName': iconName,
      'estimatedMinutes': estimatedMinutes,
      'isCompleted': isCompleted,
    };
  }
}
