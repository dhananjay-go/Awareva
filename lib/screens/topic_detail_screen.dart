import 'package:material_ui/material_ui.dart';

import '../data/sample_quizzes.dart';
import '../models/topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';
import 'quiz_screen.dart';
import 'reference_screen.dart';

/// Displays full educational details, examples, key points, and law references for a [Topic].
class TopicDetailScreen extends StatelessWidget {
  const TopicDetailScreen({
    super.key,
    required this.topic,
    required this.topicIndex,
    required this.appState,
    this.onTestKnowledge,
    this.onQuickReference,
  });

  final Topic topic;
  final int topicIndex;
  final AppState appState;
  final VoidCallback? onTestKnowledge;
  final VoidCallback? onQuickReference;

  @override
  Widget build(BuildContext context) {
    final hasQuiz = sampleQuizzes.any((q) => q.topicId == topic.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(topic.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          ListenableBuilder(
            listenable: appState,
            builder: (context, _) {
              final bookmarked = appState.isBookmarked(topicIndex);
              return IconButton(
                tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark topic',
                onPressed: () => appState.toggleBookmark(topicIndex),
                icon: Icon(
                  bookmarked ? Icons.star : Icons.star_border,
                  color: bookmarked ? AppColors.accent : Colors.white,
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListenableBuilder(
                listenable: appState,
                builder: (context, _) {
                  final status = getTopicStatus(
                    topicIndex,
                    appState,
                    sampleQuizzes,
                  );
                  final bestScore = appState.getBestScore(topicIndex);
                  final totalQuestions = countTopicQuestions(
                    topicIndex,
                    sampleQuizzes,
                  );
                  final statusColor = status == 'Completed'
                      ? AppColors.statusSuccess
                      : status == 'In Progress'
                      ? AppColors.statusWarning
                      : AppColors.textSecondary;

                  return Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      _DetailBadge(
                        label: topic.category,
                        backgroundColor: AppColors.accentSoft,
                        textColor: AppColors.primary,
                      ),
                      _DetailBadge(
                        label: status,
                        backgroundColor: statusColor.withValues(alpha: 0.12),
                        textColor: statusColor,
                      ),
                      if (bestScore != null && totalQuestions > 0)
                        _DetailBadge(
                          label:
                              'Best: ${formatScore(bestScore, totalQuestions)}',
                          backgroundColor: AppColors.surfaceMuted,
                          textColor: AppColors.primary,
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                topic.title,
                style: AppTextStyles.displayTitle.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(topic.summary, style: AppTextStyles.body),
              const SizedBox(height: AppSpacing.md),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Overview', style: AppTextStyles.sectionTitle),
                      const SizedBox(height: AppSpacing.sm),
                      Text(topic.explanation, style: AppTextStyles.body),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _SectionCard(
                title: 'Examples',
                icon: Icons.lightbulb_outline,
                iconColor: AppColors.accent,
                items: topic.examples,
                numbered: true,
              ),
              const SizedBox(height: AppSpacing.md),
              _SectionCard(
                title: 'Key Points',
                icon: Icons.check_circle_outline,
                iconColor: AppColors.statusSuccess,
                items: topic.keyPoints,
              ),
              const SizedBox(height: AppSpacing.md),
              _SectionCard(
                title: 'Law References',
                icon: Icons.gavel_outlined,
                iconColor: AppColors.primary,
                items: topic.lawReferences,
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: hasQuiz
                      ? (onTestKnowledge ??
                            () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => QuizScreen(
                                    topic: topic,
                                    topicIndex: topicIndex,
                                    appState: appState,
                                  ),
                                ),
                              );
                            })
                      : null,
                  icon: const Icon(Icons.quiz_outlined),
                  label: Text(
                    hasQuiz ? 'Test Your Knowledge' : 'Quiz coming soon',
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed:
                      onQuickReference ??
                      () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ReferenceScreen(topic: topic),
                          ),
                        );
                      },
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
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('Quick Reference'),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.items,
    this.numbered = false,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final List<String> items;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: iconColor),
                const SizedBox(width: AppSpacing.sm),
                Text(title, style: AppTextStyles.sectionTitle),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < items.length; i++) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      numbered ? '${i + 1}. ' : '• ',
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    Expanded(child: Text(items[i], style: AppTextStyles.body)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailBadge extends StatelessWidget {
  const _DetailBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: AppTextStyles.label.copyWith(color: textColor),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
