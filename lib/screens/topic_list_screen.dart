import 'package:material_ui/material_ui.dart';

import '../data/sample_topics.dart';
import '../models/topic.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress_utils.dart';
import '../widgets/status_badge.dart';

class TopicListScreen extends StatefulWidget {
  const TopicListScreen({
    super.key,
    required this.appState,
    this.onTopicTap,
  });

  final AppState appState;
  final ValueChanged<Topic>? onTopicTap;

  @override
  State<TopicListScreen> createState() => _TopicListScreenState();
}

class _TopicListScreenState extends State<TopicListScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';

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
      final matchesQuery = query.isEmpty ||
          topic.title.toLowerCase().contains(query) ||
          topic.description.toLowerCase().contains(query) ||
          topic.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final topics = _filteredTopics;
        final completedIds = widget.appState.currentUser?.completedTopicIds ?? const [];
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
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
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
                child: topics.isEmpty
                    ? const Center(
                        child: Text('No matching topics found.'),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: topics.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final topic = topics[index];
                          final isBookmarked =
                              widget.appState.isBookmarked(topic.id);
                          final status = ProgressUtils.getTopicStatus(
                            topicId: topic.id,
                            completedTopicIds: completedIds,
                            quizScores: scores,
                          );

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
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.navy,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            isBookmarked
                                                ? Icons.star
                                                : Icons.star_border,
                                            color: isBookmarked
                                                ? AppTheme.gold
                                                : Colors.grey,
                                          ),
                                          onPressed: () {
                                            widget.appState
                                                .toggleBookmark(topic.id);
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      topic.description,
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        StatusBadge(status: status),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${topic.estimatedMinutes} min read',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
