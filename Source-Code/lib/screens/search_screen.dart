import 'package:material_ui/material_ui.dart';

import '../models/daily_topic.dart';
import '../models/lesson.dart';
import '../models/scenario.dart';
import '../models/search_result.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import '../widgets/section_header.dart';
import 'category_detail_screen.dart';
import 'daily_topic_screen.dart';
import 'lesson_detail_screen.dart';
import 'roleplay_screen.dart';

const List<String> _kSuggestedQueries = [
  'feedback',
  'interview',
  'small talk',
  'listening',
  'boundaries',
  'pause',
  'office hours',
  'story',
];

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.controller,
    this.initialQuery = '',
    this.initialCategory,
  });

  final TalkoraController controller;
  final String initialQuery;
  final LessonCategory? initialCategory;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _searchController;
  final FocusNode _focusNode = FocusNode();
  SearchFilter _activeFilter = SearchFilter.all;
  LessonCategory? _selectedCategory;
  final List<String> _recentSearches = [];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _selectedCategory = widget.initialCategory;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String get _query => _searchController.text.trim();
  bool get _hasActiveQuery => _query.isNotEmpty || _selectedCategory != null;

  void _recordSearch(String value) {
    final cleaned = value.trim();
    if (cleaned.length < 2) return;
    _recentSearches.removeWhere(
      (entry) => entry.toLowerCase() == cleaned.toLowerCase(),
    );
    _recentSearches.insert(0, cleaned);
    if (_recentSearches.length > 5) {
      _recentSearches.removeLast();
    }
  }

  void _applyQuery(String value) {
    setState(() {
      _searchController.text = value;
      _searchController.selection = TextSelection.fromPosition(
        TextPosition(offset: value.length),
      );
      _recordSearch(value);
    });
  }

  void _clearAll() {
    setState(() {
      _searchController.clear();
      _selectedCategory = null;
      _activeFilter = SearchFilter.all;
    });
    _focusNode.requestFocus();
  }

  void _openLesson(Lesson lesson) {
    _recordSearch(_query);
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        LessonDetailScreen(
          controller: widget.controller,
          lesson: lesson,
        ),
      ),
    );
  }

  void _openDailyTopic(DailyConversationTopic topic) {
    _recordSearch(_query);
    final topicDate = widget.controller.dateForDailyTopic(topic);
    final isToday =
        Formatters.dateKey(topicDate) == Formatters.dateKey(DateTime.now());
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        DailyTopicScreen(
          controller: widget.controller,
          topic: topic,
          topicDate: topicDate,
          isToday: isToday,
        ),
      ),
    );
  }

  void _openScenario(RoleplayScenario scenario) {
    _recordSearch(_query);
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        RoleplayScreen(
          controller: widget.controller,
          scenario: scenario,
        ),
      ),
    );
  }

  void _openCategory(LessonCategory category) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        CategoryDetailScreen(
          controller: widget.controller,
          category: category,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final results = widget.controller.searchContent(
          _query,
          category: _selectedCategory,
        );

        final showLessons = _activeFilter == SearchFilter.all ||
            _activeFilter == SearchFilter.lessons;
        final showTopics = _activeFilter == SearchFilter.all ||
            _activeFilter == SearchFilter.topics;
        final showRoleplays = _activeFilter == SearchFilter.all ||
            _activeFilter == SearchFilter.roleplays;

        final visibleCount = (showLessons ? results.lessons.length : 0) +
            (showTopics ? results.dailyTopics.length : 0) +
            (showRoleplays ? results.scenarios.length : 0);

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: TextField(
                controller: _searchController,
                focusNode: _focusNode,
                autofocus: widget.initialQuery.isEmpty,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                onSubmitted: (value) => setState(() => _recordSearch(value)),
                decoration: InputDecoration(
                  hintText: 'Search topics, lessons, or roleplays...',
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: colors.onSurfaceVariant,
                  ),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          tooltip: 'Clear query',
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                ),
              ),
            ),
          ),
          body: Column(
            children: [
              // Filter Chips Row
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  children: SearchFilter.values.map((filter) {
                    final count = switch (filter) {
                      SearchFilter.all => results.totalCount,
                      SearchFilter.lessons => results.lessons.length,
                      SearchFilter.topics => results.dailyTopics.length,
                      SearchFilter.roleplays => results.scenarios.length,
                    };
                    final label = _hasActiveQuery
                        ? '${filter.label} ($count)'
                        : filter.label;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(label),
                        selected: _activeFilter == filter,
                        onSelected: (_) =>
                            setState(() => _activeFilter = filter),
                      ),
                    );
                  }).toList(),
                ),
              ),
              // Category Chips Row
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                  children: [
                    ChoiceChip(
                      label: const Text('All categories'),
                      selected: _selectedCategory == null,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = null),
                    ),
                    const SizedBox(width: 8),
                    ...LessonCategory.values.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category.label),
                          selected: _selectedCategory == category,
                          onSelected: (_) => setState(() {
                            _selectedCategory = _selectedCategory == category
                                ? null
                                : category;
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: !_hasActiveQuery
                    ? _buildDiscoveryView(context)
                    : visibleCount == 0
                        ? Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: EmptyState(
                                icon: Icons.search_off_rounded,
                                title: 'No matching results',
                                message:
                                    'Try another keyword like "feedback", "interview", or "small talk", or clear your category filter.',
                                actionLabel: 'Clear search',
                                onAction: _clearAll,
                              ),
                            ),
                          )
                        : _buildResultsList(
                            context,
                            results: results,
                            visibleCount: visibleCount,
                            showLessons: showLessons,
                            showTopics: showTopics,
                            showRoleplays: showRoleplays,
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDiscoveryView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: [
        if (_recentSearches.isNotEmpty) ...[
          FadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Recent searches',
                  actionLabel: 'Clear',
                  onAction: () => setState(_recentSearches.clear),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _recentSearches.map((query) {
                    return ActionChip(
                      avatar: const Icon(Icons.history_rounded, size: 16),
                      label: Text(query),
                      onPressed: () => _applyQuery(query),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
        FadeSlideIn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'Try searching for',
                subtitle: 'Jump straight into lessons, daily prompts, or roleplays',
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _kSuggestedQueries.map((term) {
                  return ActionChip(
                    avatar: Icon(
                      Icons.search_rounded,
                      size: 16,
                      color: colors.primary,
                    ),
                    label: Text(term),
                    onPressed: () => _applyQuery(term),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        FadeSlideIn(
          delay: const Duration(milliseconds: 50),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'Browse by category',
                subtitle: 'Explore all six conversation areas',
              ),
              const SizedBox(height: 12),
              ...LessonCategory.values.map(
                (category) {
                  final lessonCount =
                      widget.controller.lessonsInCategory(category).length;
                  final topicCount =
                      widget.controller.dailyTopicsInCategory(category).length;
                  final scenarioCount =
                      widget.controller.scenariosInCategory(category).length;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PressableCard(
                      onTap: () => _openCategory(category),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: category.color.withValues(
                                alpha: isDark ? 0.22 : 0.12,
                              ),
                              borderRadius:
                                  BorderRadius.circular(AppRadii.sm + 2),
                            ),
                            child: Icon(
                              category.icon,
                              size: 20,
                              color: category.color,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category.label,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$lessonCount lessons · $topicCount topics · $scenarioCount roleplays',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: colors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResultsList(
    BuildContext context, {
    required TalkoraSearchResults results,
    required int visibleCount,
    required bool showLessons,
    required bool showTopics,
    required bool showRoleplays,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      children: [
        Text(
          _query.isEmpty
              ? '$visibleCount ${visibleCount == 1 ? 'item' : 'items'} in ${_selectedCategory!.label}'
              : '$visibleCount ${visibleCount == 1 ? 'result' : 'results'} for "$_query"',
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        if (showLessons && results.lessons.isNotEmpty) ...[
          const SizedBox(height: 16),
          SectionHeader(
            title: 'Guided lessons',
            subtitle: '${results.lessons.length} found',
          ),
          const SizedBox(height: 10),
          ...results.lessons.map((lesson) {
            final completed = widget.controller.isLessonCompleted(lesson.id);
            final bookmarked = widget.controller.isLessonBookmarked(lesson.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PressableCard(
                onTap: () => _openLesson(lesson),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CategoryBadge(
                          category: lesson.category,
                          compact: true,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          Formatters.minutesLabel(lesson.durationMinutes),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        if (completed)
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: AppColors.success,
                          ),
                        IconButton(
                          onPressed: () =>
                              widget.controller.toggleLessonBookmark(lesson.id),
                          icon: Icon(
                            bookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 19,
                            color: bookmarked
                                ? colors.primary
                                : colors.onSurfaceVariant,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      lesson.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      lesson.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
        if (showTopics && results.dailyTopics.isNotEmpty) ...[
          const SizedBox(height: 18),
          SectionHeader(
            title: 'Conversation topics',
            subtitle: '${results.dailyTopics.length} found',
          ),
          const SizedBox(height: 10),
          ...results.dailyTopics.map((topic) {
            final isToday = widget.controller.todayDailyTopic.id == topic.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PressableCard(
                onTap: () => _openDailyTopic(topic),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CategoryBadge(
                          category: topic.category,
                          compact: true,
                        ),
                        const SizedBox(width: 8),
                        if (isToday)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colors.secondary.withValues(
                                alpha: isDark ? 0.22 : 0.12,
                              ),
                              borderRadius: AppRadii.pillRadius,
                            ),
                            child: Text(
                              'TODAY',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: colors.secondary,
                              ),
                            ),
                          ),
                        const Spacer(),
                        Text(
                          '+${topic.xpReward} XP',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isDark
                                ? AppColors.accentGoldLight
                                : AppColors.accentGold,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      topic.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '"${topic.question}"',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.36,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
        if (showRoleplays && results.scenarios.isNotEmpty) ...[
          const SizedBox(height: 18),
          SectionHeader(
            title: 'Roleplay scenarios',
            subtitle: '${results.scenarios.length} found',
          ),
          const SizedBox(height: 10),
          ...results.scenarios.map((scenario) {
            final attempts = widget.controller.progress.sessionHistory
                .where((s) => s.scenarioId == scenario.id)
                .toList();
            final bestScore = attempts.isEmpty
                ? null
                : attempts
                    .map((e) => e.overallScore)
                    .reduce((a, b) => a > b ? a : b);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PressableCard(
                onTap: () => _openScenario(scenario),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CategoryBadge(
                          category: scenario.category,
                          compact: true,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            scenario.setting,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (bestScore != null)
                          Text(
                            'Best $bestScore',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      scenario.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      scenario.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}
