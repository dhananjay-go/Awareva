import 'package:material_ui/material_ui.dart';

import '../models/topic.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress_utils.dart';
import '../widgets/app_button.dart';
import '../widgets/status_badge.dart';

class TopicDetailScreen extends StatelessWidget {
  const TopicDetailScreen({
    super.key,
    required this.topic,
    required this.appState,
    this.onTestKnowledge,
  });

  final Topic topic;
  final AppState appState;
  final VoidCallback? onTestKnowledge;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final isBookmarked = appState.isBookmarked(topic.id);
        final completedIds =
            appState.currentUser?.completedTopicIds ?? const [];
        final status = ProgressUtils.getTopicStatus(
          topicId: topic.id,
          completedTopicIds: completedIds,
          quizScores: appState.bestScores,
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(topic.title),
            actions: [
              IconButton(
                icon: Icon(
                  isBookmarked ? Icons.star : Icons.star_border,
                  color: isBookmarked ? AppTheme.gold : AppTheme.cream,
                ),
                onPressed: () => appState.toggleBookmark(topic.id),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    StatusBadge(status: status),
                    const SizedBox(width: 8),
                    Text(
                      '${topic.estimatedMinutes} min read',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Summary',
                  child: Text(
                    topic.summary.isNotEmpty
                        ? topic.summary
                        : topic.description,
                    style: const TextStyle(fontSize: 15, height: 1.4),
                  ),
                ),
                const SizedBox(height: 12),
                if (topic.explanation.isNotEmpty) ...[
                  _SectionCard(
                    title: 'Explanation',
                    child: Text(
                      topic.explanation,
                      style: const TextStyle(fontSize: 15, height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (topic.examples.isNotEmpty) ...[
                  _SectionCard(
                    title: 'Examples',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: topic.examples
                          .map((e) => _BulletItem(text: e))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (topic.keyPoints.isNotEmpty) ...[
                  _SectionCard(
                    title: 'Key Points',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: topic.keyPoints
                          .map((p) => _BulletItem(text: p))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (topic.lawRefs.isNotEmpty) ...[
                  _SectionCard(
                    title: 'Law References',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: topic.lawRefs
                          .map((r) => _BulletItem(text: r, icon: Icons.gavel))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                _SectionCard(
                  title: 'Quick Reference',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Category: ${topic.category}'),
                      const SizedBox(height: 4),
                      Text('Estimated Read: ${topic.estimatedMinutes} min'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: 'Test Knowledge',
                  icon: Icons.quiz_outlined,
                  onPressed: onTestKnowledge,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppTheme.navy,
              ),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _BulletItem extends StatelessWidget {
  const _BulletItem({
    required this.text,
    this.icon = Icons.check_circle_outline,
  });

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
