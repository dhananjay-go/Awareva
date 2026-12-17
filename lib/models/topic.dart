/// Represents a legal awareness topic in Awareva.
class Topic {
  final String id;
  final String title;
  final String category;
  final String summary;
  final String explanation;
  final List<String> examples;
  final List<String> keyPoints;
  final List<String> lawReferences;

  const Topic({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.explanation,
    required this.examples,
    required this.keyPoints,
    required this.lawReferences,
  });

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      summary: json['summary'] as String,
      explanation: json['explanation'] as String,
      examples: List<String>.from(json['examples'] as List),
      keyPoints: List<String>.from(json['keyPoints'] as List),
      lawReferences: List<String>.from(json['lawReferences'] as List),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'summary': summary,
      'explanation': explanation,
      'examples': examples,
      'keyPoints': keyPoints,
      'lawReferences': lawReferences,
    };
  }
}
