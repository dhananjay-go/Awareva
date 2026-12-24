import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/sample_quizzes.dart';
import '../models/quiz_questions.dart';
import '../models/topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';
import '../widgets/progress_indicators.dart';
import 'quiz_screen.dart';
import 'reference_screen.dart';

/// Full reading view for a single topic.
///
/// Shows the topic's summary, explanation, examples, key points and law
/// references, with a bookmark toggle in the app bar and actions to start the
/// quiz or open the quick reference screen.
class TopicDetailScreen extends StatelessWidget {
  const TopicDetailScreen({
    super.key,
    required this.topic,
    required this.appState,
    this.quizzes = sampleQuizQuestions,
    this.onTestKnowledge,
    this.onQuickReference,
  });

  final Topic topic;
  final AppState appState;

  /// Questions to look through for this topic's quiz. Defaults to
  /// [sampleQuizQuestions].
  final List<QuizQuestion> quizzes;

  /// Called when "Test your knowledge" is tapped and the topic has a quiz.
  /// When null, [QuizScreen] for this topic is pushed with a
  /// [MaterialPageRoute].
  final VoidCallback? onTestKnowledge;

  /// Called when "Quick Reference" is tapped. When null, [ReferenceScreen]
  /// for this topic is pushed with a [MaterialPageRoute].
  final VoidCallback? onQuickReference;

  /// Valid quiz questions belonging to [topic].
  List<QuizQuestion> get _topicQuizzes => quizzes
      .where(
        (quiz) =>
            quiz.topicID == topic.id &&
            quiz.options.length == 4 &&
            quiz.correctIndex >= 0 &&
            quiz.correctIndex < quiz.options.length,
      )
      .toList(growable: false);

  void _openQuiz(BuildContext context, List<QuizQuestion> questions) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              QuizScreen(topic: topic, appState: appState, quizzes: questions),
        ),
      ),
    );
  }

  void _openQuickReference(BuildContext context) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ReferenceScreen(topic: topic)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topicQuizzes = _topicQuizzes;
    final hasQuiz = topicQuizzes.isNotEmpty;
    final totalQuestions = getTopicQuestionCount(topic.id, quizzes);

    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final textTheme = Theme.of(context).textTheme;
        final isBookmarked = appState.isBookmarked(topic.id);
        final status = getTopicStatus(topic.id, appState, quizzes);
        final bestScore = getTopicBestScore(topic.id, appState);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              topic.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                isSelected: isBookmarked,
                onPressed: () {
                  unawaited(appState.toggleBookmark(topic.id));
                },
                icon: Icon(
                  isBookmarked ? Icons.star_rounded : Icons.star_border_rounded,
                  color: isBookmarked ? AppColors.accent : AppColors.primary,
                ),
                tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark topic',
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
          ),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _CategoryPill(category: topic.category),
                          TopicStatusBadge(status: status),
                          if (bestScore != null)
                            BestScoreChip(
                              score: bestScore,
                              total: totalQuestions,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        topic.title,
                        style: textTheme.headlineMedium?.copyWith(
                          fontSize: 28,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        width: double.infinity,
                        padding: AppSpacing.cardPadding,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.card,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          topic.summary,
                          style: textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.55,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const _SectionTitle('Explanation'),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        topic.explanation,
                        style: textTheme.bodyLarge?.copyWith(height: 1.6),
                      ),
                      if (topic.examples.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xl),
                        const _SectionTitle('Examples'),
                        const SizedBox(height: AppSpacing.md),
                        for (var i = 0; i < topic.examples.length; i++) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.md),
                          _ExampleItem(index: i + 1, text: topic.examples[i]),
                        ],
                      ],
                      if (topic.keyPoints.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xl),
                        const _SectionTitle('Key Points'),
                        const SizedBox(height: AppSpacing.md),
                        for (var i = 0; i < topic.keyPoints.length; i++) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.sm),
                          _KeyPointItem(text: topic.keyPoints[i]),
                        ],
                      ],
                      if (topic.lawReferences.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xl),
                        const _SectionTitle('Law References'),
                        const SizedBox(height: AppSpacing.md),
                        for (
                          var i = 0;
                          i < topic.lawReferences.length;
                          i++
                        ) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.sm),
                          _LawReferenceItem(reference: topic.lawReferences[i]),
                        ],
                      ],
                      const SizedBox(height: AppSpacing.xxl),
                      FilledButton(
                        onPressed: hasQuiz
                            ? (onTestKnowledge ??
                                  () => _openQuiz(context, topicQuizzes))
                            : null,
                        child: Text(
                          hasQuiz ? 'Test your knowledge' : 'Quiz comming soon',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      OutlinedButton(
                        onPressed:
                            onQuickReference ??
                            () => _openQuickReference(context),
                        child: const Text('Quick Reference'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: const BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: AppRadius.chip,
      ),
      child: Text(
        category,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: const BoxDecoration(
            color: AppColors.accent,
            borderRadius: AppRadius.pillAll,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}

class _ExampleItem extends StatelessWidget {
  const _ExampleItem({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.accentSoft,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$index',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
        ),
      ],
    );
  }
}

class _KeyPointItem extends StatelessWidget {
  const _KeyPointItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(
            Icons.check_circle_rounded,
            size: 18,
            color: AppColors.statusGreen,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
        ),
      ],
    );
  }
}

class _LawReferenceItem extends StatelessWidget {
  const _LawReferenceItem({required this.reference});

  final String reference;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.button,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.menu_book_rounded,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              reference,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textPrimary, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
