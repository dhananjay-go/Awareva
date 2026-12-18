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
  const TopicListScreen({super.key, required this.appState, this.onTopicTap});

  final AppState appState;
  final void Function(int topicIndex, Topic topic)? onTopicTap;

  @override
  State<TopicListScreen> createState() => _TopicListScreenState();
}

class _TopicListScreenState extends State<TopicListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedProgressFilter = 'All';

  static const List<String> _progressFilters = [
    'All',
    'Bookmarked',
    'In Progress',
    'Completed',
  ];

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
        final haystack = '${topic.title} ${topic.summary} ${topic.category}'
            .toLowerCase();
        if (!haystack.contains(query)) continue;
      }

      results.add((index: i, topic: topic));
    }

    return results;
  }

  List<({int index, Topic topic})> _applyProgressFilter(
    List<({int index, Topic topic})> topics,
  ) {
    if (_selectedProgressFilter == 'All') {
      return topics;
    }
    return topics.where((item) {
      switch (_selectedProgressFilter) {
        case 'Bookmarked':
          return widget.appState.isBookmarked(item.index);
        case 'In Progress':
          return getTopicStatus(item.index, widget.appState, sampleQuizzes) ==
              'In Progress';
        case 'Completed':
          return getTopicStatus(item.index, widget.appState, sampleQuizzes) ==
              'Completed';
        default:
          return true;
      }
    }).toList();
  }

  ({int total, int bookmarked, int inProgress, int completed})
  _summaryCounts() {
    var bookmarked = 0;
    var inProgress = 0;
    var completed = 0;
    for (var i = 0; i < sampleTopics.length; i++) {
      if (widget.appState.isBookmarked(i)) {
        bookmarked++;
      }
      final status = getTopicStatus(i, widget.appState, sampleQuizzes);
      if (status == 'In Progress') {
        inProgress++;
      } else if (status == 'Completed') {
        completed++;
      }
    }
    return (
      total: sampleTopics.length,
      bookmarked: bookmarked,
      inProgress: inProgress,
      completed: completed,
    );
  }

  ({IconData icon, String title, String message}) _emptyState() {
    if (_searchQuery.trim().isNotEmpty) {
      return (
        icon: Icons.search_off,
        title: 'No topics match your search',
        message: 'Try a different search term or category.',
      );
    }
    switch (_selectedProgressFilter) {
      case 'Bookmarked':
        return (
          icon: Icons.star_border,
          title: 'No bookmarked topics yet',
          message: 'Tap the star to save one.',
        );
      case 'In Progress':
        return (
          icon: Icons.play_circle_outline,
          title: 'No topics in progress yet',
          message: 'Take a quiz to start tracking your progress.',
        );
      case 'Completed':
        return (
          icon: Icons.emoji_events_outlined,
          title: 'No completed topics yet',
          message: 'Score 70% or higher on a quiz to complete a topic.',
        );
      default:
        return (
          icon: Icons.menu_book_outlined,
          title: 'No topics here yet',
          message: 'Try adjusting your search or filters.',
        );
    }
  }

  Future<void> _refresh() async {
    await widget.appState.loadFromStorage();
  }

  Widget _buildEmptyState() {
    final empty = _emptyState();
    return LayoutBuilder(
      builder: (context, constraints) {
        final minHeight = constraints.maxHeight > AppSpacing.lg * 2
            ? constraints.maxHeight - AppSpacing.lg * 2
            : 0.0;
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Center(
              child: _EmptyState(
                icon: empty.icon,
                title: empty.title,
                message: empty.message,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressFilterChips() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: _progressFilters.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final filter = _progressFilters[index];
          final selected = filter == _selectedProgressFilter;
          return FilterChip(
            label: Text(filter),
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
              setState(() => _selectedProgressFilter = filter);
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Legal Topics')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.appState,
          builder: (context, _) {
            final counts = _summaryCounts();
            final filtered = _applyProgressFilter(_filteredTopics());

            return Column(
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: _SummaryCard(
                    total: counts.total,
                    bookmarked: counts.bookmarked,
                    inProgress: counts.inProgress,
                    completed: counts.completed,
                  ),
                ),
                _buildProgressFilterChips(),
                const SizedBox(height: AppSpacing.xs),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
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
                          color: selected
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                        side: BorderSide(
                          color: selected
                              ? AppColors.primary
                              : AppColors.border,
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
                  child: RefreshIndicator(
                    color: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    onRefresh: _refresh,
                    child: filtered.isEmpty
                        ? _buildEmptyState()
                        : _buildTopicList(filtered),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopicList(List<({int index, Topic topic})> filtered) {
    final continueLearning = <({int index, Topic topic})>[];
    final notStarted = <({int index, Topic topic})>[];
    final completed = <({int index, Topic topic})>[];

    for (final item in filtered) {
      final status = getTopicStatus(item.index, widget.appState, sampleQuizzes);
      if (status == 'In Progress') {
        continueLearning.add(item);
      } else if (status == 'Completed') {
        completed.add(item);
      } else {
        notStarted.add(item);
      }
    }

    int byTitle(({int index, Topic topic}) a, ({int index, Topic topic}) b) =>
        a.topic.title.toLowerCase().compareTo(b.topic.title.toLowerCase());

    continueLearning.sort(byTitle);
    notStarted.sort(byTitle);
    completed.sort(byTitle);

    final sections = <({String title, List<({int index, Topic topic})> items})>[
      if (continueLearning.isNotEmpty)
        (title: 'Continue Learning', items: continueLearning),
      if (notStarted.isNotEmpty) (title: 'Not Started', items: notStarted),
      if (completed.isNotEmpty) (title: 'Completed', items: completed),
    ];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        for (final section in sections) ...[
          Padding(
            padding: const EdgeInsets.only(
              bottom: AppSpacing.sm,
              top: AppSpacing.xs,
            ),
            child: Text(
              '${section.title} (${section.items.length})',
              style: AppTextStyles.sectionTitle.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
          for (final item in section.items) _buildTopicCardPadding(item),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }

  Widget _buildTopicCardPadding(({int index, Topic topic}) item) {
    final topicIndex = item.index;
    final topic = item.topic;
    final isBookmarked = widget.appState.isBookmarked(topicIndex);
    final status = getTopicStatus(topicIndex, widget.appState, sampleQuizzes);
    final bestScore = widget.appState.getBestScore(topicIndex);
    final totalQuestions = countTopicQuestions(topicIndex, sampleQuizzes);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: _TopicCard(
        topic: topic,
        isBookmarked: isBookmarked,
        status: status,
        bestScoreText: bestScore != null && totalQuestions > 0
            ? 'Best: ${formatScore(bestScore, totalQuestions)}'
            : null,
        onBookmarkToggle: () => widget.appState.toggleBookmark(topicIndex),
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
                    tooltip: isBookmarked
                        ? 'Remove bookmark'
                        : 'Bookmark topic',
                    onPressed: onBookmarkToggle,
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(
                          scale: animation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Icon(
                        isBookmarked ? Icons.star : Icons.star_border,
                        key: ValueKey<bool>(isBookmarked),
                        color: isBookmarked
                            ? AppColors.accent
                            : AppColors.textSecondary,
                      ),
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
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        style: AppTextStyles.label.copyWith(color: textColor),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            label,
            key: ValueKey<String>(label),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            color: AppColors.accentSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 32, color: AppColors.primary),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          title,
          style: AppTextStyles.sectionTitle.copyWith(color: AppColors.primary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          message,
          style: AppTextStyles.bodyMuted,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.total,
    required this.bookmarked,
    required this.inProgress,
    required this.completed,
  });

  final int total;
  final int bookmarked;
  final int inProgress;
  final int completed;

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
                Expanded(
                  child: _SummaryStat(
                    label: 'Total',
                    count: total,
                    color: AppColors.primary,
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: 'Bookmarked',
                    count: bookmarked,
                    color: AppColors.accent,
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: 'In Progress',
                    count: inProgress,
                    color: AppColors.statusWarning,
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: 'Completed',
                    count: completed,
                    color: AppColors.statusSuccess,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              layoutBuilder: (currentChild, previousChildren) => Stack(
                alignment: Alignment.centerLeft,
                children: [...previousChildren, ?currentChild],
              ),
              child: Text(
                '$completed of $total topics completed',
                key: ValueKey<String>('$completed of $total'),
                style: AppTextStyles.bodyMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            );
          },
          child: Text(
            '$count',
            key: ValueKey<int>(count),
            style: AppTextStyles.sectionTitle.copyWith(
              color: color,
              fontSize: 20,
            ),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(label, style: AppTextStyles.label),
        ),
      ],
    );
  }
}
