import 'package:material_ui/material_ui.dart';

import '../data/sample_topics.dart';
import '../models/topic.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress_utils.dart';
import '../widgets/status_badge.dart';

class TopicListScreen extends StatefulWidget {
  const TopicListScreen({super.key, required this.appState, this.onTopicTap});

  final AppState appState;
  final ValueChanged<Topic>? onTopicTap;

  @override
  State<TopicListScreen> createState() => _TopicListScreenState();
}

class _TopicListScreenState extends State<TopicListScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  bool _bookmarkedOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _categories {
    final cats = sampleLegalTopics.map((t) => t.category).toSet().toList();
    return ['All', ...cats];
  }

  List<Topic> get _filteredTopics {
    final query = _searchController.text.trim().toLowerCase();
    return sampleLegalTopics.where((topic) {
      final matchesCategory =
          _selectedCategory == 'All' || topic.category == _selectedCategory;
      final matchesBookmark =
          !_bookmarkedOnly || widget.appState.isBookmarked(topic.id);
      final matchesQuery =
          query.isEmpty ||
          topic.title.toLowerCase().contains(query) ||
          topic.description.toLowerCase().contains(query) ||
          topic.category.toLowerCase().contains(query);
      return matchesCategory && matchesBookmark && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final topics = _filteredTopics;
        final completedIds =
            widget.appState.currentUser?.completedTopicIds ?? const [];
        final scores = widget.appState.bestScores;

        return Scaffold(
          appBar: AppBar(title: const Text('Legal Topics')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search legal topics...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.menu_book, size: 16),
                      label: Text('${sampleLegalTopics.length} Topics'),
                    ),
                    Chip(
                      avatar: const Icon(
                        Icons.star,
                        size: 16,
                        color: AppTheme.gold,
                      ),
                      label: Text('${widget.appState.bookmarks.length} Saved'),
                    ),
                    Chip(
                      avatar: const Icon(
                        Icons.check_circle,
                        size: 16,
                        color: AppTheme.success,
                      ),
                      label: Text('${completedIds.length} Done'),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return FilterChip(
                        label: const Text('Bookmarked'),
                        selected: _bookmarkedOnly,
                        selectedColor: AppTheme.gold.withValues(alpha: 0.25),
                        onSelected: (val) {
                          setState(() {
                            _bookmarkedOnly = val;
                          });
                        },
                      );
                    }
                    final category = _categories[index - 1];
                    final selected = category == _selectedCategory;
                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      selectedColor: AppTheme.gold.withValues(alpha: 0.25),
                      onSelected: (_) {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => widget.appState.initialize(),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: topics.isEmpty
                        ? ListView(
                            key: const ValueKey('empty'),
                            children: [
                              const SizedBox(height: 80),
                              const Icon(
                                Icons.search_off,
                                size: 56,
                                color: Colors.black38,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'No matching topics found.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 12),
                              Center(
                                child: TextButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _selectedCategory = 'All';
                                      _bookmarkedOnly = false;
                                    });
                                  },
                                  child: const Text('Clear Filters'),
                                ),
                              ),
                            ],
                          )
                        : ListView(
                            key: ValueKey(
                              'list_${topics.length}_$_selectedCategory',
                            ),
                            padding: const EdgeInsets.all(16),
                            children: _buildGroupedSections(
                              topics: topics,
                              completedIds: completedIds,
                              scores: scores,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildGroupedSections({
    required List<Topic> topics,
    required List<String> completedIds,
    required Map<String, int> scores,
  }) {
    final inProgress = <Topic>[];
    final notStarted = <Topic>[];
    final completed = <Topic>[];

    for (final topic in topics) {
      final status = ProgressUtils.getTopicStatus(
        topicId: topic.id,
        completedTopicIds: completedIds,
        quizScores: scores,
      );
      switch (status) {
        case TopicStatus.inProgress:
          inProgress.add(topic);
        case TopicStatus.notStarted:
          notStarted.add(topic);
        case TopicStatus.completed:
          completed.add(topic);
      }
    }

    final sections = <(String, TopicStatus, List<Topic>)>[
      ('Continue Learning', TopicStatus.inProgress, inProgress),
      ('Not Started', TopicStatus.notStarted, notStarted),
      ('Completed', TopicStatus.completed, completed),
    ];

    final widgets = <Widget>[];
    for (final (title, status, list) in sections) {
      if (list.isEmpty) continue;
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Text(
            '$title (${list.length})',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.navy,
            ),
          ),
        ),
      );
      for (final topic in list) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildTopicCard(topic, status),
          ),
        );
      }
    }
    return widgets;
  }

  Widget _buildTopicCard(Topic topic, TopicStatus status) {
    final isBookmarked = widget.appState.isBookmarked(topic.id);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: widget.onTopicTap != null
            ? () => widget.onTopicTap!(topic)
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      topic.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.navy,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isBookmarked ? Icons.star : Icons.star_border,
                      color: isBookmarked ? AppTheme.gold : Colors.grey,
                    ),
                    onPressed: () {
                      widget.appState.toggleBookmark(topic.id);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                topic.description,
                style: const TextStyle(color: Colors.black87, fontSize: 14),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  StatusBadge(status: status),
                  const SizedBox(width: 8),
                  Text(
                    '${topic.estimatedMinutes} min read',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
