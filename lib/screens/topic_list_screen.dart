import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/sample_quizzes.dart';
import '../data/sample_topics.dart';
import '../models/quiz_questions.dart';
import '../models/topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';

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
  });

  final AppState appState;
  final List<Topic> topics;
  final List<QuizQuestion> quizzes;

  /// Called when a topic card is tapped. When null, cards are not tappable.
  final ValueChanged<Topic>? onTopicTap;

  @override
  State<TopicListScreen> createState() => _TopicListScreenState();
}

class _TopicListScreenState extends State<TopicListScreen> {
  static const String _allCategory = 'All';

  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _selectedCategory = _allCategory;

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

  List<Topic> get _filteredTopics {
    final query = _query.trim().toLowerCase();
    return widget.topics
        .where((topic) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore Topics')),
      body: SafeArea(
        top: false,
        child: widget.topics.isEmpty
            ? Center(
                child: Text(
                  'No topics available yet.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.sm,
                      AppSpacing.xl,
                      0,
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
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    child: Row(
                      children: [
                        for (final category in _categories) ...[
                          if (category != _categories.first)
                            const SizedBox(width: AppSpacing.sm),
                          _CategoryFilterChip(
                            label: category,
                            selected: _selectedCategory == category,
                            onSelected: () => _selectCategory(category),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: widget.appState,
                      builder: (context, _) {
                        final topics = _filteredTopics;
                        if (topics.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: AppSpacing.pagePadding,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.search_off_rounded,
                                    size: 44,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Text(
                                    'No topics match your search',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            0,
                            AppSpacing.xl,
                            AppSpacing.xxl,
                          ),
                          itemCount: topics.length,
                          itemBuilder: (context, index) {
                            final topic = topics[index];
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.lg,
                              ),
                              child: _TopicCard(
                                topic: topic,
                                status: getTopicStatus(
                                  topic.id,
                                  widget.appState,
                                  widget.quizzes,
                                ),
                                isBookmarked: widget.appState.isBookmarked(
                                  topic.id,
                                ),
                                onToggleBookmark: () {
                                  unawaited(
                                    widget.appState.toggleBookmark(topic.id),
                                  );
                                },
                                onTap: widget.onTopicTap == null
                                    ? null
                                    : () => widget.onTopicTap!(topic),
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

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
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
                    isSelected: isBookmarked,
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
