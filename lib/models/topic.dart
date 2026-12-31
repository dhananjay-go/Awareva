class Topic {
  const Topic({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.iconName = 'lightbulb',
    this.estimatedMinutes = 5,
    this.isCompleted = false,
    this.summary = '',
    this.explanation = '',
    this.examples = const [],
    this.keyPoints = const [],
    this.lawRefs = const [],
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String iconName;
  final int estimatedMinutes;
  final bool isCompleted;
  final String summary;
  final String explanation;
  final List<String> examples;
  final List<String> keyPoints;
  final List<String> lawRefs;

  Topic copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? iconName,
    int? estimatedMinutes,
    bool? isCompleted,
    String? summary,
    String? explanation,
    List<String>? examples,
    List<String>? keyPoints,
    List<String>? lawRefs,
  }) {
    return Topic(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      iconName: iconName ?? this.iconName,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
      summary: summary ?? this.summary,
      explanation: explanation ?? this.explanation,
      examples: examples ?? this.examples,
      keyPoints: keyPoints ?? this.keyPoints,
      lawRefs: lawRefs ?? this.lawRefs,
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
      summary: json['summary'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      examples: List<String>.from(
        json['examples'] as List<dynamic>? ?? const [],
      ),
      keyPoints: List<String>.from(
        json['keyPoints'] as List<dynamic>? ?? const [],
      ),
      lawRefs: List<String>.from(json['lawRefs'] as List<dynamic>? ?? const []),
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
      'summary': summary,
      'explanation': explanation,
      'examples': examples,
      'keyPoints': keyPoints,
      'lawRefs': lawRefs,
    };
  }
}
