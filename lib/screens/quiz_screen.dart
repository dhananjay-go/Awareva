import 'package:material_ui/material_ui.dart';

import '../data/sample_quizzes.dart';
import '../models/quiz_questions.dart';
import '../models/topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';

/// Multiple-choice quiz for a single topic.
///
/// Shows one question at a time with its four option buttons and a
/// "Question X of Y" progress label. Tapping an option immediately reveals
/// green/red feedback and the explanation, after which the user can continue
/// to the next question. When the last question is completed, the score is
/// saved as the topic's best score through [appState].
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.topic,
    required this.appState,
    this.quizzes,
  });

  final Topic topic;
  final AppState appState;

  /// Questions to draw from. Defaults to [sampleQuizQuestions]; only those
  /// whose `topicID` matches [topic] are asked.
  final List<QuizQuestion>? quizzes;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static String _resultMessage(int percentage) {
    if (percentage >= 100) {
      return 'Perfect score! You have mastered this topic.';
    }
    if (percentage >= 80) {
      return 'Great job! You have a strong understanding of this topic.';
    }
    if (percentage >= 60) {
      return 'Nice work! Review the explanations and try again to improve.';
    }
    if (percentage >= 40) {
      return 'Good effort! A quick review of this topic will help you improve.';
    }
    return 'Keep going! Review this topic and try the quiz again.';
  }

  late List<QuizQuestion> _questions;
  final ScrollController _scrollController = ScrollController();
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedIndex;
  bool _answered = false;
  bool _finished = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _questions = _validQuestions();
  }

  @override
  void didUpdateWidget(covariant QuizScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.topic.id != widget.topic.id ||
        !_sameQuizzes(oldWidget.quizzes, widget.quizzes)) {
      _questions = _validQuestions();
      _resetQuiz();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<QuizQuestion> _validQuestions() {
    final allQuizzes = widget.quizzes ?? sampleQuizQuestions;
    return allQuizzes
        .where(
          (quiz) =>
              quiz.topicID == widget.topic.id &&
              quiz.options.length == 4 &&
              quiz.correctIndex >= 0 &&
              quiz.correctIndex < quiz.options.length,
        )
        .toList(growable: false);
  }

  bool _sameQuizzes(List<QuizQuestion>? a, List<QuizQuestion>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!identical(a[i], b[i]) && a[i] != b[i]) return false;
    }
    return true;
  }

  void _resetQuiz() {
    _currentIndex = 0;
    _score = 0;
    _selectedIndex = null;
    _answered = false;
    _finished = false;
    _isSubmitting = false;
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.jumpTo(0);
    });
  }

  QuizQuestion get _currentQuestion => _questions[_currentIndex];

  void _selectOption(int index) {
    if (_answered) return;
    final question = _currentQuestion;
    setState(() {
      _selectedIndex = index;
      _answered = true;
      if (question.isCorrect(index)) {
        _score++;
      }
    });
  }

  Future<void> _next() async {
    if (_isSubmitting || _finished || !_answered) return;
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedIndex = null;
        _answered = false;
      });
      _scrollToTop();
      return;
    }

    setState(() {
      _isSubmitting = true;
    });
    await widget.appState.setBestScore(widget.topic.id, _score);
    if (!mounted) return;
    setState(() {
      _finished = true;
      _isSubmitting = false;
    });
  }

  void _retry() {
    if (_isSubmitting) return;
    setState(_resetQuiz);
    _scrollToTop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_finished ? 'Quiz Results' : 'Quiz')),
      body: SafeArea(
        top: false,
        child: _questions.isEmpty
            ? _buildEmpty(context)
            : _finished
            ? _buildResults(context)
            : _buildQuestion(context),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.pagePadding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  color: AppColors.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.quiz_rounded,
                  size: 42,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'No quiz available yet',
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'There are no quiz questions for ${widget.topic.title} yet. '
                'Check back later.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text('Back to Topic'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final question = _currentQuestion;
    final total = _questions.length;
    final isLast = _currentIndex == total - 1;
    final selectedIndex = _selectedIndex;
    final isCorrect =
        selectedIndex != null && question.isCorrect(selectedIndex);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey<String>('quiz-question-$_currentIndex'),
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Question ${_currentIndex + 1} of $total',
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            widget.topic.title,
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: AppRadius.pillAll,
                      child: LinearProgressIndicator(
                        value: (_currentIndex + 1) / total,
                        minHeight: 8,
                        backgroundColor: AppColors.surfaceMuted,
                        color: AppColors.accent,
                        semanticsLabel: 'Quiz progress',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      question.question,
                      style: textTheme.titleLarge?.copyWith(
                        fontSize: 20,
                        height: 1.4,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    for (var i = 0; i < question.options.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.md),
                      _OptionTile(
                        label: String.fromCharCode(65 + i),
                        text: question.options[i],
                        isSelected: selectedIndex == i,
                        isCorrect: question.isCorrect(i),
                        answered: _answered,
                        onTap: _answered ? null : () => _selectOption(i),
                      ),
                    ],
                    if (_answered && selectedIndex != null) ...[
                      const SizedBox(height: AppSpacing.xl),
                      _FeedbackCard(
                        isCorrect: isCorrect,
                        explanation: question.explanation,
                        correctAnswer: question.correctAnswer,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _answered && !_isSubmitting ? _next : null,
                  child: Text(isLast ? 'See Results' : 'Next Question'),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResults(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = _questions.length;
    final percentage = getQuizPercentage(_score, total);
    final best = widget.appState.getBestScore(widget.topic.id);
    final status = getTopicStatus(widget.topic.id, widget.appState, _questions);
    final message = _resultMessage(percentage);

    return SingleChildScrollView(
      key: const ValueKey('quiz-results'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xxl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: AppColors.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Quiz Complete',
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                widget.topic.title,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xl),
              Container(
                width: double.infinity,
                padding: AppSpacing.cardPadding,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      'Your score',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      formatScore(_score, total),
                      style: textTheme.displayLarge?.copyWith(
                        fontSize: 40,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '$percentage%',
                      style: textTheme.titleLarge?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _ResultStatusBadge(status: status),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Best score: ${formatScore(best, total)}',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Topic'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _retry,
                  child: const Text('Retry Quiz'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.text,
    required this.isSelected,
    required this.isCorrect,
    required this.answered,
    this.onTap,
  });

  final String label;
  final String text;
  final bool isSelected;
  final bool isCorrect;
  final bool answered;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    var background = AppColors.surface;
    var borderColor = AppColors.border;
    var labelBackground = AppColors.primary;
    var labelColor = AppColors.white;
    var textColor = AppColors.textPrimary;
    IconData? trailingIcon;
    Color? trailingColor;

    if (answered) {
      if (isCorrect) {
        background = AppColors.statusGreenSoft;
        borderColor = AppColors.statusGreen;
        labelBackground = AppColors.statusGreen;
        trailingIcon = Icons.check_circle_rounded;
        trailingColor = AppColors.statusGreen;
      } else if (isSelected) {
        background = AppColors.statusRedSoft;
        borderColor = AppColors.statusRed;
        labelBackground = AppColors.statusRed;
        trailingIcon = Icons.cancel_rounded;
        trailingColor = AppColors.statusRed;
      } else {
        background = AppColors.surfaceMuted;
        labelBackground = AppColors.border;
        labelColor = AppColors.textSecondary;
        textColor = AppColors.textSecondary;
      }
    }

    return Material(
      color: background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.button,
        side: BorderSide(
          color: borderColor,
          width: answered && (isCorrect || isSelected) ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: labelBackground,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: labelColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w500,
                      height: 1.45,
                    ),
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Icon(trailingIcon, size: 20, color: trailingColor),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({
    required this.isCorrect,
    required this.explanation,
    required this.correctAnswer,
  });

  final bool isCorrect;
  final String explanation;
  final String correctAnswer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final foreground = isCorrect ? AppColors.statusGreen : AppColors.statusRed;
    final background = isCorrect
        ? AppColors.statusGreenSoft
        : AppColors.statusRedSoft;

    return Container(
      width: double.infinity,
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.card,
        border: Border.all(color: foreground.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 20,
                color: foreground,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                isCorrect ? 'Correct!' : 'Not quite',
                style: textTheme.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (!isCorrect) ...[
            Text(
              'Correct answer: $correctAnswer',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(
            explanation,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultStatusBadge extends StatelessWidget {
  const _ResultStatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    var foreground = AppColors.textSecondary;
    var background = AppColors.surfaceMuted;
    var icon = Icons.radio_button_unchecked_rounded;

    if (status == topicStatusCompleted) {
      foreground = AppColors.statusGreen;
      background = AppColors.statusGreenSoft;
      icon = Icons.check_circle_rounded;
    } else if (status == topicStatusInProgress) {
      foreground = AppColors.statusOrange;
      background = AppColors.statusOrangeSoft;
      icon = Icons.timelapse_rounded;
    } else if (status == topicStatusNoQuiz) {
      icon = Icons.help_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: foreground.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: AppSpacing.xs + 2),
          Text(
            status,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
