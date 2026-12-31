import 'package:material_ui/material_ui.dart';

import '../data/sample_quiz_questions.dart';
import '../models/quiz_question.dart';
import '../models/topic.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress_utils.dart';
import '../widgets/app_button.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.topic,
    required this.appState,
  });

  final Topic topic;
  final AppState appState;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<QuizQuestion> _questions;
  int _currentIndex = 0;
  int? _selectedOption;
  int _correctCount = 0;
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _questions = sampleQuizQuestions
        .where((q) => q.topicId == widget.topic.id)
        .toList();
  }

  void _submitAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (_questions[_currentIndex].isCorrect(index)) {
        _correctCount++;
      }
    });
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
      });
      return;
    }

    final pct = ProgressUtils.getQuizPercentage(
      _correctCount,
      _questions.length,
    );
    await widget.appState.recordQuizScore(widget.topic.id, pct);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('${widget.topic.title} Quiz')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'No quiz questions available for this topic yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Back to Topic',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.topic.title} (${_currentIndex + 1}/${_questions.length})'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                question.question,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(question.options.length, (index) {
                final isSelected = _selectedOption == index;
                final isCorrect = question.isCorrect(index);
                Color? tileColor;
                if (_answered) {
                  if (isCorrect) {
                    tileColor = AppTheme.success.withValues(alpha: 0.15);
                  } else if (isSelected) {
                    tileColor = AppTheme.error.withValues(alpha: 0.15);
                  }
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    color: tileColor,
                    child: ListTile(
                      title: Text(question.options[index]),
                      onTap: () => _submitAnswer(index),
                    ),
                  ),
                );
              }),
              if (_answered) ...[
                const SizedBox(height: 8),
                Card(
                  color: AppTheme.creamSurface,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      question.explanation,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              ],
              const Spacer(),
              if (_answered)
                AppButton(
                  label: _currentIndex + 1 < _questions.length
                      ? 'Next Question'
                      : 'Finish (${ProgressUtils.formatScore(_correctCount, _questions.length)})',
                  onPressed: _nextQuestion,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
