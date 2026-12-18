import 'package:material_ui/material_ui.dart';

import '../data/sample_quizzes.dart';
import '../models/quiz_question.dart';
import '../models/topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';

/// Interactive multiple-choice quiz screen for a [Topic].
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.topic,
    required this.topicIndex,
    required this.appState,
  });

  final Topic topic;
  final int topicIndex;
  final AppState appState;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<QuizQuestion> _questions;

  int _currentIndex = 0;
  int? _selectedOption;
  int _score = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _questions = _questionsFor(widget.topic);
  }

  @override
  void didUpdateWidget(covariant QuizScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.topic.id != widget.topic.id ||
        oldWidget.topicIndex != widget.topicIndex) {
      _questions = _questionsFor(widget.topic);
      _resetState();
    }
  }

  List<QuizQuestion> _questionsFor(Topic topic) =>
      sampleQuizzes.where((q) => q.topicId == topic.id).toList();

  void _resetState() {
    _currentIndex = 0;
    _selectedOption = null;
    _score = 0;
    _completed = false;
  }

  void _selectOption(int index) {
    if (_completed || _selectedOption != null) return;
    final question = _questions[_currentIndex];
    setState(() {
      _selectedOption = index;
      if (index == question.correctIndex) {
        _score++;
      }
    });
  }

  void _nextStep() {
    if (_completed || _selectedOption == null) return;
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
      });
    } else {
      widget.appState.setBestScore(widget.topicIndex, _score);
      setState(() {
        _completed = true;
      });
    }
  }

  void _retryQuiz() {
    setState(_resetState);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          '${widget.topic.title} Quiz',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: _questions.isEmpty
            ? _EmptyQuizView(onBack: () => Navigator.of(context).pop())
            : _completed
            ? _QuizResultView(
                score: _score,
                total: _questions.length,
                bestScore:
                    widget.appState.getBestScore(widget.topicIndex) ?? _score,
                onRetry: _retryQuiz,
                onBack: () => Navigator.of(context).pop(),
              )
            : _buildQuestionView(),
      ),
    );
  }

  Widget _buildQuestionView() {
    final question = _questions[_currentIndex];
    final answered = _selectedOption != null;
    final isLast = _currentIndex + 1 == _questions.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Question ${_currentIndex + 1} of ${_questions.length}',
            style: AppTextStyles.label.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: (_currentIndex + 1) / _questions.length,
              minHeight: 6,
              backgroundColor: AppColors.surfaceMuted,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(question.question, style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < question.options.length; i++) ...[
            _OptionTile(
              optionIndex: i,
              label: question.options[i],
              isSelected: _selectedOption == i,
              isCorrect: i == question.correctIndex,
              showFeedback: answered,
              onTap: () => _selectOption(i),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (answered) ...[
            const SizedBox(height: AppSpacing.sm),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedOption == question.correctIndex
                          ? 'Correct!'
                          : 'Not quite right',
                      style: AppTextStyles.cardTitle.copyWith(
                        color: _selectedOption == question.correctIndex
                            ? AppColors.statusSuccess
                            : AppColors.statusError,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(question.explanation, style: AppTextStyles.bodyMuted),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _nextStep,
                child: Text(isLast ? 'Finish Quiz' : 'Next Question'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.optionIndex,
    required this.label,
    required this.isSelected,
    required this.isCorrect,
    required this.showFeedback,
    required this.onTap,
  });

  final int optionIndex;
  final String label;
  final bool isSelected;
  final bool isCorrect;
  final bool showFeedback;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color borderColor = AppColors.border;
    Color fillColor = AppColors.surface;
    IconData? statusIcon;
    Color? statusColor;

    if (showFeedback) {
      if (isCorrect) {
        borderColor = AppColors.statusSuccess;
        fillColor = AppColors.statusSuccess.withValues(alpha: 0.08);
        statusIcon = Icons.check_circle;
        statusColor = AppColors.statusSuccess;
      } else if (isSelected) {
        borderColor = AppColors.statusError;
        fillColor = AppColors.statusError.withValues(alpha: 0.08);
        statusIcon = Icons.cancel;
        statusColor = AppColors.statusError;
      }
    }

    final letter = String.fromCharCode(65 + optionIndex);

    return Material(
      color: fillColor,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: showFeedback ? null : onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.surfaceMuted,
                child: Text(
                  letter,
                  style: AppTextStyles.label.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(label, style: AppTextStyles.body)),
              if (statusIcon != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Icon(statusIcon, color: statusColor, size: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizResultView extends StatelessWidget {
  const _QuizResultView({
    required this.score,
    required this.total,
    required this.bestScore,
    required this.onRetry,
    required this.onBack,
  });

  final int score;
  final int total;
  final int bestScore;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  String _friendlyMessage(int percentage) {
    if (percentage >= 80) {
      return 'Great job! You have a strong grasp of this topic.';
    }
    if (percentage >= 50) {
      return 'Good effort! Review the key points and try again.';
    }
    return 'Keep learning! Revisit the topic summary and give it another try.';
  }

  @override
  Widget build(BuildContext context) {
    final percentage = getQuizPercentage(score, total);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events_outlined,
                  size: 52,
                  color: AppColors.accent,
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Quiz Complete', style: AppTextStyles.displayTitle),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '$score / $total',
                  style: AppTextStyles.displayTitle.copyWith(
                    color: AppColors.primary,
                    fontSize: 32,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '$percentage%',
                  style: AppTextStyles.sectionTitle.copyWith(
                    color: percentage >= 70
                        ? AppColors.statusSuccess
                        : AppColors.statusWarning,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _friendlyMessage(percentage),
                  style: AppTextStyles.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Best Score: ${formatScore(bestScore, total)}',
                  style: AppTextStyles.bodyMuted,
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry Quiz'),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onBack,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: const Text('Back to Topic'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyQuizView extends StatelessWidget {
  const _EmptyQuizView({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.quiz_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No quiz questions available for this topic yet.',
              style: AppTextStyles.bodyMuted,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: onBack,
              child: const Text('Back to Topic'),
            ),
          ],
        ),
      ),
    );
  }
}
