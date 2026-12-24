/// A multiple-choice question belonging to a learning topic.
///
/// [correctIndex] is the zero-based index into [options] of the correct answer.
/// `fromJson` validates that it falls within `options`; the const constructor
/// only checks that it is not negative, so keep `correctIndex` in range when
/// building questions directly.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.topicID,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  }) : assert(correctIndex >= 0, 'correctIndex must not be negative');

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    final options = rawOptions is List
        ? rawOptions.whereType<String>().toList(growable: false)
        : const <String>[];
    if (options.isEmpty) {
      throw const FormatException('QuizQuestion options must not be empty.');
    }

    final correctIndex = (json['correctIndex'] as num).toInt();
    if (correctIndex < 0 || correctIndex >= options.length) {
      throw FormatException(
        'correctIndex $correctIndex is out of range for '
        '${options.length} options.',
      );
    }

    return QuizQuestion(
      id: json['id'] as String,
      topicID: json['topicID'] as String,
      question: json['question'] as String,
      options: options,
      correctIndex: correctIndex,
      explanation: json['explanation'] as String,
    );
  }

  final String id;
  final String topicID;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  /// The text of the correct option.
  String get correctAnswer => options[correctIndex];

  /// Whether [optionIndex] is the correct answer.
  bool isCorrect(int optionIndex) => optionIndex == correctIndex;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'topicID': topicID,
      'question': question,
      'options': options,
      'correctIndex': correctIndex,
      'explanation': explanation,
    };
  }
}
