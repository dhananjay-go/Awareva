import 'package:material_ui/material_ui.dart';

import '../data/sample_quizzes.dart';
import '../data/sample_topics.dart';
import '../models/topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';
import 'topic_detail_screen.dart';

/// Displays legal-awareness topics with keyword search, category chips,
/// bookmarks, and progress badges.
class TopicListScreen extends StatefulWidget {
  const TopicListScreen({
    super.key,
    required this.appState,
    this.onTopicTap,
  });

  final AppState appState;
  final void Function(int topicIndex, Topic topic)? onTopicTap;

  @override
  State<TopicListScreen> createState() => _TopicListScreenState();
}

class _TopicListScreenState extends State<TopicListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  late final List<String> _categories = [
    'All',
    ...sampleTopics.map((t) => t.category).toSet(),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<({int index, Topic topic})> _filteredTopics() {
    final query = _searchQuery.trim().toLowerCase();
    final results = <({int index, Topic topic})>[];

    for (var i = 0; i < sampleTopics.length; i++) {
      final topic = sampleTopics[i];
      final matchesCategory =
          _selectedCategory == 'All' || topic.category == _selectedCategory;
      if (!matchesCategory) continue;

      if (query.isNotEmpty) {
        final haystack =
            '${topic.title} ${topic.summary} ${topic.category}'.toLowerCase();
        if (!haystack.contains(query)) continue;
      }

      results.add((index: i, topic: topic));
    }

    return results;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredTopics();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Legal Topics'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search topics by title, summary, or category',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          icon: const Icon(Icons.clear),
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                itemCount: _categories.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final selected = category == _selectedCategory;
                  return ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    labelStyle: AppTextStyles.label.copyWith(
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                    onSelected: (_) {
                      setState(() => _selectedCategory = category);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.search_off,
                              size: 48,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'No topics match your search',
                              style: AppTextStyles.sectionTitle,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListenableBuilder(
                      listenable: widget.appState,
                      builder: (context, _) {
                        return ListView.builder(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          itemCount: filtered.length,
                          itemBuilder: (context, i) {
                            final item = filtered[i];
                            final topicIndex = item.index;
                            final topic = item.topic;
                            final isBookmarked =
                                widget.appState.isBookmarked(topicIndex);
                            final status = getTopicStatus(
                              topicIndex,
                              widget.appState,
                              sampleQuizzes,
                            );
                            final bestScore =
                                widget.appState.getBestScore(topicIndex);
                            final totalQuestions =
                                countTopicQuestions(topicIndex, sampleQuizzes);

                            return Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.md),
                              child: _TopicCard(
                                topic: topic,
                                isBookmarked: isBookmarked,
                                status: status,
                                bestScoreText: bestScore != null &&
                                        totalQuestions > 0
                                    ? 'Best: ${formatScore(bestScore, totalQuestions)}'
                                    : null,
                                onBookmarkToggle: () =>
                                    widget.appState.toggleBookmark(topicIndex),
                                onTap: () {
                                  widget.appState.currentTopicId = topicIndex;
                                  if (widget.onTopicTap != null) {
                                    widget.onTopicTap!.call(topicIndex, topic);
                                  } else {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => TopicDetailScreen(
                                          topic: topic,
                                          topicIndex: topicIndex,
                                          appState: widget.appState,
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
          ],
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
    required this.bestScoreText,
    required this.onBookmarkToggle,
    required this.onTap,
  });

  final Topic topic;
  final bool isBookmarked;
  final String status;
  final String? bestScoreText;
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
                        if (bestScoreText != null)
                          _Badge(
                            label: bestScoreText!,
                            backgroundColor: AppColors.surfaceMuted,
                            textColor: AppColors.primary,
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
