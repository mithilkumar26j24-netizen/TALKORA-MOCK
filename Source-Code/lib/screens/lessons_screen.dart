import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import 'daily_topic_screen.dart';
import 'lesson_detail_screen.dart';
import 'search_screen.dart';

class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key, required this.controller});

  final TalkoraController controller;

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  final TextEditingController _searchController = TextEditingController();
  LessonCategory? _selectedCategory;
  bool _savedOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Lesson> get _filteredLessons {
    final query = _searchController.text.trim().toLowerCase();
    return widget.controller.lessons.where((lesson) {
      if (_selectedCategory != null && lesson.category != _selectedCategory) {
        return false;
      }
      if (_savedOnly && !widget.controller.isLessonBookmarked(lesson.id)) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack =
            '${lesson.title} ${lesson.subtitle} ${lesson.summary} ${lesson.category.label}'
                .toLowerCase();
        return haystack.contains(query);
      }
      return true;
    }).toList();
  }

  void _openLesson(Lesson lesson) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        LessonDetailScreen(
          controller: widget.controller,
          lesson: lesson,
        ),
      ),
    );
  }

  void _openTodayDailyTopic() {
    final today = DateTime.now();
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        DailyTopicScreen(
          controller: widget.controller,
          topic: widget.controller.todayDailyTopic,
          topicDate: today,
          isToday: true,
        ),
      ),
    );
  }

  void _openGlobalSearch() {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        SearchScreen(
          controller: widget.controller,
          initialQuery: _searchController.text.trim(),
          initialCategory: _selectedCategory,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final lessons = _filteredLessons;
    final total = widget.controller.lessons.length;
    final done = widget.controller.completedLessonsCount;
    final showDailyBanner = _searchController.text.trim().isEmpty &&
        _selectedCategory == null &&
        !_savedOnly;
    final todayTopic = widget.controller.todayDailyTopic;
    final dailyDone = widget.controller.isTodayDailyTopicCompleted;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Learn',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _openGlobalSearch,
                      tooltip: 'Search all topics and lessons',
                      icon: const Icon(Icons.manage_search_rounded, size: 22),
                    ),
                    const SizedBox(width: 4),
                    FilterChip(
                      selected: _savedOnly,
                      onSelected: (value) => setState(() => _savedOnly = value),
                      avatar: Icon(
                        _savedOnly
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 16,
                      ),
                      label: const Text('Saved'),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '$done of $total completed · Bite-sized frameworks & phrasing shifts',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search topics like feedback, small talk, calm...',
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
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _selectedCategory == null,
                        onSelected: (_) => setState(() => _selectedCategory = null),
                      ),
                      const SizedBox(width: 8),
                      ...LessonCategory.values.map(
                        (category) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category.label),
                            selected: _selectedCategory == category,
                            onSelected: (_) => setState(() {
                              _selectedCategory =
                                  _selectedCategory == category ? null : category;
                            }),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: lessons.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No matching lessons',
                        message: _savedOnly
                            ? 'Bookmark any lesson to keep it handy here for quick review.'
                            : 'Try clearing your search or choosing a different skill area.',
                        actionLabel: 'Reset filters',
                        onAction: () {
                          _searchController.clear();
                          setState(() {
                            _selectedCategory = null;
                            _savedOnly = false;
                          });
                        },
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                    itemCount: lessons.length + (showDailyBanner ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (showDailyBanner && index == 0) {
                        return FadeSlideIn(
                          child: PressableCard(
                            onTap: _openTodayDailyTopic,
                            padding: const EdgeInsets.all(15),
                            color: dailyDone
                                ? AppColors.success
                                    .withValues(alpha: isDark ? 0.14 : 0.06)
                                : colors.primary
                                    .withValues(alpha: isDark ? 0.14 : 0.06),
                            borderColor: (dailyDone
                                    ? AppColors.success
                                    : colors.primary)
                                .withValues(alpha: 0.28),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: (dailyDone
                                            ? AppColors.success
                                            : colors.primary)
                                        .withValues(
                                      alpha: isDark ? 0.24 : 0.14,
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.md),
                                  ),
                                  child: Icon(
                                    dailyDone
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.today_rounded,
                                    size: 20,
                                    color: dailyDone
                                        ? AppColors.success
                                        : colors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        dailyDone
                                            ? 'DAILY CONVERSATION · DONE'
                                            : 'TODAY\'S DAILY CONVERSATION',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: dailyDone
                                              ? AppColors.success
                                              : colors.primary,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.5,
                                          fontSize: 10,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        todayTopic.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        todayTopic.question,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: dailyDone
                                      ? AppColors.success
                                      : colors.primary,
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      final lessonIndex = showDailyBanner ? index - 1 : index;
                      final lesson = lessons[lessonIndex];
                      final completed =
                          widget.controller.isLessonCompleted(lesson.id);
                      final bookmarked =
                          widget.controller.isLessonBookmarked(lesson.id);

                      return FadeSlideIn(
                        delay: Duration(
                          milliseconds: (lessonIndex * 35).clamp(0, 210),
                        ),
                        child: PressableCard(
                          onTap: () => _openLesson(lesson),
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
                                    lesson.difficulty.label,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (completed)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.success
                                            .withValues(alpha: isDark ? 0.2 : 0.11),
                                        borderRadius: AppRadii.pillRadius,
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.check_circle_outline_rounded,
                                            size: 13,
                                            color: AppColors.success,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Done',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.success,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  IconButton(
                                    onPressed: () => widget.controller
                                        .toggleLessonBookmark(lesson.id),
                                    icon: Icon(
                                      bookmarked
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                      size: 20,
                                      color: bookmarked
                                          ? colors.primary
                                          : colors.onSurfaceVariant,
                                    ),
                                    tooltip: bookmarked
                                        ? 'Remove bookmark'
                                        : 'Bookmark lesson',
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                lesson.title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                lesson.subtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.42,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Icon(
                                    Icons.schedule_outlined,
                                    size: 14,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    Formatters.minutesLabel(
                                      lesson.durationMinutes,
                                    ),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Icon(
                                    Icons.layers_outlined,
                                    size: 14,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${lesson.steps.length} steps + check',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '+${lesson.xpReward} XP',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: isDark
                                          ? AppColors.accentGoldLight
                                          : AppColors.accentGold,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
