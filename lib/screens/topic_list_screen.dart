import 'package:material_ui/material_ui.dart';

import '../data/sample_quizzes.dart';
import '../data/sample_topics.dart';
import '../models/topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';
import 'topic_detail_screen.dart';

/// Displays the list of legal-awareness topics with bookmarks and progress badges.
class TopicListScreen extends StatelessWidget {
  const TopicListScreen({
    super.key,
    required this.appState,
    this.onTopicTap,
  });

  final AppState appState;
  final void Function(int topicIndex, Topic topic)? onTopicTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Legal Topics'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: sampleTopics.length,
            itemBuilder: (context, index) {
              final topic = sampleTopics[index];
              final isBookmarked = appState.isBookmarked(index);
              final status = getTopicStatus(index, appState, sampleQuizzes);

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _TopicCard(
                  topic: topic,
                  isBookmarked: isBookmarked,
                  status: status,
                  onBookmarkToggle: () => appState.toggleBookmark(index),
                  onTap: () {
                    appState.currentTopicId = index;
                    if (onTopicTap != null) {
                      onTopicTap!.call(index, topic);
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TopicDetailScreen(
                            topic: topic,
                            topicIndex: index,
                            appState: appState,
                          ),
                        ),
                      );
                    }
                  },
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
    required this.isBookmarked,
    required this.status,
    required this.onBookmarkToggle,
    required this.onTap,
  });

  final Topic topic;
  final bool isBookmarked;
  final String status;
  final VoidCallback onBookmarkToggle;
  final VoidCallback onTap;

  Color _statusColor() {
    switch (status) {
      case 'Completed':
        return AppColors.statusSuccess;
      case 'In Progress':
        return AppColors.statusWarning;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor();

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _Badge(
                          label: topic.category,
                          backgroundColor: AppColors.accentSoft,
                          textColor: AppColors.primary,
                        ),
                        _Badge(
                          label: status,
                          backgroundColor: statusColor.withValues(alpha: 0.12),
                          textColor: statusColor,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark topic',
                    onPressed: onBookmarkToggle,
                    icon: Icon(
                      isBookmarked ? Icons.star : Icons.star_border,
                      color: isBookmarked
                          ? AppColors.accent
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                topic.title,
                style: AppTextStyles.cardTitle.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                topic.summary,
                style: AppTextStyles.bodyMuted,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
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
      ),
    );
  }
}
