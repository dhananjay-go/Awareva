/// A learning topic shown in AwareVA.
///
/// Topics are read-only reference content: a short summary, a longer
/// explanation, illustrative examples, key takeaways and the laws they cite.
class Topic {
  const Topic({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.explanation,
    this.examples = const <String>[],
    this.keyPoints = const <String>[],
    this.lawReferences = const <String>[],
  });

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      summary: json['summary'] as String,
      explanation: json['explanation'] as String,
      examples: _stringList(json['examples']),
      keyPoints: _stringList(json['keyPoints']),
      lawReferences: _stringList(json['lawReferences']),
    );
  }

  final String id;
  final String title;
  final String category;
  final String summary;
  final String explanation;
  final List<String> examples;
  final List<String> keyPoints;
  final List<String> lawReferences;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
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

  static List<String> _stringList(Object? value) {
    if (value is! List) return const <String>[];
    return value.whereType<String>().toList(growable: false);
  }
}
