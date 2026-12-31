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
  bool _showResults = false;
  bool _isSubmitting = false;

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
    if (_isSubmitting) return;
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
    });
    final pct = ProgressUtils.getQuizPercentage(
      _correctCount,
      _questions.length,
    );
    await widget.appState.recordQuizScore(widget.topic.id, pct);
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _showResults = true;
    });
  }

  void _retryQuiz() {
    setState(() {
      _currentIndex = 0;
      _selectedOption = null;
      _correctCount = 0;
      _answered = false;
      _showResults = false;
    });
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

    if (_showResults) {
      final pct = ProgressUtils.getQuizPercentage(
        _correctCount,
        _questions.length,
      );
      final passed = pct >= 60;

      return Scaffold(
        appBar: AppBar(title: Text('${widget.topic.title} Results')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  passed ? Icons.emoji_events_outlined : Icons.refresh,
                  size: 72,
                  color: passed ? AppTheme.gold : AppTheme.warning,
                ),
                const SizedBox(height: 16),
                Text(
                  passed ? 'Great Job!' : 'Keep Practicing!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Score: ${ProgressUtils.formatScore(_correctCount, _questions.length)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.navyLight,
                  ),
                ),
                const SizedBox(height: 32),
                AppButton(
                  label: 'Retry Quiz',
                  icon: Icons.replay,
                  onPressed: _retryQuiz,
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Back to Topic',
                  icon: Icons.arrow_back,
                  isOutlined: true,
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
        title: Text('${widget.topic.title} Quiz'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Question ${_currentIndex + 1} of ${_questions.length}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.navyLight,
                ),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (_currentIndex + 1) / _questions.length,
                backgroundColor: AppTheme.creamSurface,
                color: AppTheme.gold,
              ),
              const SizedBox(height: 16),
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
                IconData? trailingIcon;
                Color? iconColor;

                if (_answered) {
                  if (isCorrect) {
                    tileColor = AppTheme.success.withValues(alpha: 0.15);
                    trailingIcon = Icons.check_circle;
                    iconColor = AppTheme.success;
                  } else if (isSelected) {
                    tileColor = AppTheme.error.withValues(alpha: 0.15);
                    trailingIcon = Icons.cancel;
                    iconColor = AppTheme.error;
                  }
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    color: tileColor,
                    child: ListTile(
                      title: Text(question.options[index]),
                      trailing: trailingIcon != null
                          ? Icon(trailingIcon, color: iconColor)
                          : null,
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
                      : 'View Results',
                  onPressed: _nextQuestion,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
