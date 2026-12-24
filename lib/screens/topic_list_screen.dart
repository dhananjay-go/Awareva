import 'package:material_ui/material_ui.dart';

import '../data/sample_quizzes.dart';
import '../data/sample_topics.dart';
import '../models/quiz_questions.dart';
import '../models/topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';

/// Browsable list of learning topics with bookmarks and quiz progress.
///
/// Rebuilds automatically when [appState] changes. Defaults to the built-in
/// [sampleTopics] and [sampleQuizQuestions], but both can be supplied for
/// previews and tests.
class TopicListScreen extends StatelessWidget {
  const TopicListScreen({
    super.key,
    required this.appState,
    this.topics = sampleTopics,
    this.quizzes = sampleQuizQuestions,
    this.onTopicTap,
  });

  final AppState appState;
  final List<Topic> topics;
  final List<QuizQuestion> quizzes;

  /// Called when a topic card is tapped. When null, cards are not tappable.
  final ValueChanged<Topic>? onTopicTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore Topics')),
      body: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: appState,
          builder: (context, _) {
            if (topics.isEmpty) {
              return Center(
                child: Text(
                  'No topics available yet.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              itemCount: topics.length,
              itemBuilder: (context, index) {
                final topic = topics[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: _TopicCard(
                    topic: topic,
                    status: getTopicStatus(topic.id, appState, quizzes),
                    isBookmarked: appState.isBookmarked(topic.id),
                    onToggleBookmark: () {
                      appState.toggleBookmark(topic.id);
                    },
                    onTap: onTopicTap == null ? null : () => onTopicTap!(topic),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.status,
    required this.isBookmarked,
    required this.onToggleBookmark,
    this.onTap,
  });

  final Topic topic;
  final String status;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _CategoryBadge(category: topic.category),
                    ),
                  ),
                  IconButton(
                    onPressed: onToggleBookmark,
                    icon: Icon(
                      isBookmarked
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: isBookmarked
                          ? AppColors.accent
                          : AppColors.textSecondary,
                    ),
                    tooltip: isBookmarked
                        ? 'Remove bookmark'
                        : 'Bookmark topic',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(topic.title, style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(
                topic.summary,
                style: textTheme.bodyMedium,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.lg),
              _StatusBadge(status: status),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.category});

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
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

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
