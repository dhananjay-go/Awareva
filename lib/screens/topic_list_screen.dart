import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/sample_quizzes.dart';
import '../data/sample_topics.dart';
import '../models/quiz_questions.dart';
import '../models/topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';
import '../widgets/bookmark_star.dart';
import '../widgets/progress_indicators.dart';

/// Browsable list of learning topics with search, category filters, bookmarks
/// and quiz progress.
///
/// Rebuilds automatically when [appState] changes. Defaults to the built-in
/// [sampleTopics] and [sampleQuizQuestions], but both can be supplied for
/// previews and tests.
class TopicListScreen extends StatefulWidget {
  const TopicListScreen({
    super.key,
    required this.appState,
    this.topics = sampleTopics,
    this.quizzes = sampleQuizQuestions,
    this.onTopicTap,
    this.onRefresh,
  });

  final AppState appState;
  final List<Topic> topics;
  final List<QuizQuestion> quizzes;

  /// Called when a topic card is tapped. When null, cards are not tappable.
  final ValueChanged<Topic>? onTopicTap;

  /// Called when the user pulls down to refresh. When null, [appState] is
  /// reloaded from storage.
  final Future<void> Function()? onRefresh;

  @override
  State<TopicListScreen> createState() => _TopicListScreenState();
}

/// Quick filters for the topic list.
enum _TopicFilter {
  all('All', 'all'),
  bookmarked('Bookmarked', 'bookmarked'),
  inProgress('In Progress', 'in-progress'),
  completed('Completed', 'completed');

  const _TopicFilter(this.label, this.keyName);

  final String label;
  final String keyName;
}

class _TopicListScreenState extends State<TopicListScreen> {
  static const String _allCategory = 'All';

  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _selectedCategory = _allCategory;
  _TopicFilter _selectedFilter = _TopicFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _categories {
    final categories = <String>[_allCategory];
    for (final topic in widget.topics) {
      if (!categories.contains(topic.category)) {
        categories.add(topic.category);
      }
    }
    return categories;
  }

  bool _matchesFilter(Topic topic) {
    switch (_selectedFilter) {
      case _TopicFilter.all:
        return true;
      case _TopicFilter.bookmarked:
        return widget.appState.isBookmarked(topic.id);
      case _TopicFilter.inProgress:
        return getTopicStatus(topic.id, widget.appState, widget.quizzes) ==
            topicStatusInProgress;
      case _TopicFilter.completed:
        return getTopicStatus(topic.id, widget.appState, widget.quizzes) ==
            topicStatusCompleted;
    }
  }

  List<Topic> get _filteredTopics {
    final query = _query.trim().toLowerCase();
    return widget.topics
        .where((topic) {
          if (!_matchesFilter(topic)) return false;
          if (_selectedCategory != _allCategory &&
              topic.category != _selectedCategory) {
            return false;
          }
          if (query.isEmpty) return true;
          return topic.title.toLowerCase().contains(query) ||
              topic.summary.toLowerCase().contains(query) ||
              topic.category.toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  _TopicSummary _summarize(List<Topic> topics) {
    var bookmarked = 0;
    var inProgress = 0;
    var completed = 0;

    for (final topic in topics) {
      if (widget.appState.isBookmarked(topic.id)) bookmarked++;
      final status = getTopicStatus(topic.id, widget.appState, widget.quizzes);
      if (status == topicStatusInProgress) {
        inProgress++;
      } else if (status == topicStatusCompleted) {
        completed++;
      }
    }

    return _TopicSummary(
      total: topics.length,
      bookmarked: bookmarked,
      inProgress: inProgress,
      completed: completed,
    );
  }

  void _onSearchChanged(String value) {
    setState(() {
      _query = value;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _query = '';
    });
  }

  void _selectCategory(String category) {
    if (_selectedCategory == category) return;
    setState(() {
      _selectedCategory = category;
    });
  }

  void _selectFilter(_TopicFilter filter) {
    if (_selectedFilter == filter) return;
    setState(() {
      _selectedFilter = filter;
    });
  }

  Future<void> _refresh() async {
    final onRefresh = widget.onRefresh;
    if (onRefresh != null) {
      await onRefresh();
    } else {
      await widget.appState.load();
    }
    if (!mounted) return;
    setState(() {});
  }

  int _compareByTitle(Topic a, Topic b) {
    final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
    return byTitle != 0 ? byTitle : a.id.compareTo(b.id);
  }

  List<_TopicGroup> _groupTopics(List<Topic> topics) {
    final continueLearning = <Topic>[];
    final notStarted = <Topic>[];
    final completed = <Topic>[];

    for (final topic in topics) {
      final status = getTopicStatus(topic.id, widget.appState, widget.quizzes);
      if (status == topicStatusInProgress) {
        continueLearning.add(topic);
      } else if (status == topicStatusCompleted) {
        completed.add(topic);
      } else {
        // Topics with no quiz yet are still waiting to be started.
        notStarted.add(topic);
      }
    }

    continueLearning.sort(_compareByTitle);
    notStarted.sort(_compareByTitle);
    completed.sort(_compareByTitle);

    return <_TopicGroup>[
      if (continueLearning.isNotEmpty)
        _TopicGroup(title: 'Continue Learning', topics: continueLearning),
      if (notStarted.isNotEmpty)
        _TopicGroup(title: 'Not Started', topics: notStarted),
      if (completed.isNotEmpty)
        _TopicGroup(title: 'Completed', topics: completed),
    ];
  }

  Widget _buildTopicCard(Topic topic) {
    final totalQuestions = getTopicQuestionCount(topic.id, widget.quizzes);
    final bestScore = getTopicBestScore(topic.id, widget.appState);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: _TopicCard(
        topic: topic,
        status: getTopicStatus(topic.id, widget.appState, widget.quizzes),
        bestScore: bestScore,
        totalQuestions: totalQuestions,
        isBookmarked: widget.appState.isBookmarked(topic.id),
        onToggleBookmark: () {
          unawaited(widget.appState.toggleBookmark(topic.id));
        },
        onTap: widget.onTopicTap == null
            ? null
            : () => widget.onTopicTap!(topic),
      ),
    );
  }

  Widget _buildStatusFilters() {
    return SingleChildScrollView(
      key: const ValueKey('status-filter-row'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Row(
        children: [
          for (final filter in _TopicFilter.values) ...[
            if (filter != _TopicFilter.values.first)
              const SizedBox(width: AppSpacing.sm),
            _FilterChip(
              key: ValueKey('status-filter-${filter.keyName}'),
              label: filter.label,
              selected: _selectedFilter == filter,
              onSelected: () => _selectFilter(filter),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    final categories = _categories;
    return SingleChildScrollView(
      key: const ValueKey('category-filter-row'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Row(
        children: [
          for (final category in categories) ...[
            if (category != categories.first)
              const SizedBox(width: AppSpacing.sm),
            _FilterChip(
              key: ValueKey('category-filter-$category'),
              label: category,
              selected: _selectedCategory == category,
              onSelected: () => _selectCategory(category),
            ),
          ],
        ],
      ),
    );
  }

  _EmptyStateData _emptyStateData() {
    if (_query.trim().isNotEmpty) {
      return const _EmptyStateData(
        keyName: 'search',
        icon: Icons.search_off_rounded,
        title: 'No topics match your search',
        message: 'Try a different keyword or clear your search.',
      );
    }

    switch (_selectedFilter) {
      case _TopicFilter.bookmarked:
        return const _EmptyStateData(
          keyName: 'bookmarked',
          icon: Icons.bookmark_border_rounded,
          title: 'No bookmarked topics yet',
          message: 'Tap the star to save one.',
        );
      case _TopicFilter.inProgress:
        return const _EmptyStateData(
          keyName: 'in-progress',
          icon: Icons.hourglass_empty_rounded,
          title: 'No topics here yet',
          message: 'Partially complete a quiz and it will show up here.',
        );
      case _TopicFilter.completed:
        return const _EmptyStateData(
          keyName: 'completed',
          icon: Icons.task_alt_rounded,
          title: 'No topics here yet',
          message: 'Ace a quiz and it will show up here.',
        );
      case _TopicFilter.all:
        return const _EmptyStateData(
          keyName: 'all',
          icon: Icons.menu_book_rounded,
          title: 'No topics here yet',
          message: 'Try another category or pull down to refresh.',
        );
    }
  }

  Widget _buildScrollableEmptyState({
    required String keyName,
    required IconData icon,
    required String title,
    required String message,
  }) {
    return CustomScrollView(
      key: ValueKey<String>('empty-$keyName'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyState(icon: icon, title: title, message: message),
        ),
      ],
    );
  }

  Widget _buildRefreshIndicator(Widget child) {
    return RefreshIndicator(
      key: const ValueKey('topic-list-refresh'),
      onRefresh: _refresh,
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: child,
    );
  }

  Widget _buildTopicList(List<Topic> topics) {
    if (topics.isEmpty) {
      final data = _emptyStateData();
      return _buildScrollableEmptyState(
        keyName: data.keyName,
        icon: data.icon,
        title: data.title,
        message: data.message,
      );
    }

    final groups = _groupTopics(topics);
    return ListView(
      key: const ValueKey('topic-list'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xxl,
      ),
      children: [
        for (var i = 0; i < groups.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xl),
          _SectionHeader(
            key: ValueKey('section-${groups[i].title}'),
            title: groups[i].title,
            count: groups[i].topics.length,
          ),
          const SizedBox(height: AppSpacing.md),
          for (final topic in groups[i].topics) _buildTopicCard(topic),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore Topics')),
      body: SafeArea(
        top: false,
        child: widget.topics.isEmpty
            ? _buildRefreshIndicator(
                _buildScrollableEmptyState(
                  keyName: 'topics',
                  icon: Icons.menu_book_rounded,
                  title: 'No topics here yet',
                  message: 'Pull down to refresh, or check back soon for new topics.',
                ),
              )
            : AnimatedBuilder(
                animation: widget.appState,
                builder: (context, _) {
                  final summary = _summarize(widget.topics);
                  final topics = _filteredTopics;
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xl,
                          AppSpacing.sm,
                          AppSpacing.xl,
                          0,
                        ),
                        child: _SummaryRow(summary: summary),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _buildStatusFilters(),
                      const SizedBox(height: AppSpacing.md),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Search by title, summary or category',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _query.isEmpty
                                ? null
                                : IconButton(
                                    onPressed: _clearSearch,
                                    tooltip: 'Clear search',
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _buildCategoryFilters(),
                      const SizedBox(height: AppSpacing.md),
                      Expanded(
                        child: _buildRefreshIndicator(_buildTopicList(topics)),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _TopicSummary {
  const _TopicSummary({
    required this.total,
    required this.bookmarked,
    required this.inProgress,
    required this.completed,
  });

  final int total;
  final int bookmarked;
  final int inProgress;
  final int completed;
}

class _EmptyStateData {
  const _EmptyStateData({
    required this.keyName,
    required this.icon,
    required this.title,
    required this.message,
  });

  final String keyName;
  final IconData icon;
  final String title;
  final String message;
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
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(icon, size: 34, color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.summary});

  final _TopicSummary summary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryStat(
                  key: const ValueKey('summary-total'),
                  label: 'Total',
                  value: summary.total,
                ),
              ),
              Expanded(
                child: _SummaryStat(
                  key: const ValueKey('summary-bookmarked'),
                  label: 'Bookmarked',
                  value: summary.bookmarked,
                ),
              ),
              Expanded(
                child: _SummaryStat(
                  key: const ValueKey('summary-in-progress'),
                  label: 'In Progress',
                  value: summary.inProgress,
                ),
              ),
              Expanded(
                child: _SummaryStat(
                  key: const ValueKey('summary-completed'),
                  label: 'Completed',
                  value: summary.completed,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,
              end: summary.total == 0 ? 0 : summary.completed / summary.total,
            ),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: AppRadius.pillAll,
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: AppColors.surfaceMuted,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.statusGreen,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${summary.completed} of ${summary.total} topics completed',
            key: const ValueKey('summary-progress-text'),
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({super.key, required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: textTheme.titleLarge?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
        ),
      ],
    );
  }
}

class _TopicGroup {
  const _TopicGroup({required this.title, required this.topics});

  final String title;
  final List<Topic> topics;
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({super.key, required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
            style: textTheme.titleLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Container(
          constraints: const BoxConstraints(minWidth: 28),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: AppRadius.pillAll,
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            '$count',
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.chip),
      labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: selected ? AppColors.white : AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.status,
    required this.bestScore,
    required this.totalQuestions,
    required this.isBookmarked,
    required this.onToggleBookmark,
    this.onTap,
  });

  final Topic topic;
  final String status;
  final int? bestScore;
  final int totalQuestions;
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
                    isSelected: isBookmarked,
                    onPressed: onToggleBookmark,
                    icon: BookmarkStar(isBookmarked: isBookmarked),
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
              Text(
                topic.title,
                style: textTheme.titleLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                topic.summary,
                style: textTheme.bodyMedium,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TopicStatusBadge(status: status),
                  if (bestScore != null)
                    BestScoreChip(score: bestScore!, total: totalQuestions),
                ],
              ),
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
