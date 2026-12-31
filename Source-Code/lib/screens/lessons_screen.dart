import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import '../widgets/section_header.dart';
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
  int _viewMode = 0;
  LearningTrack? _selectedTrack;
  LessonCategory? _selectedCategory;
  LessonDifficulty? _selectedDifficulty;
  bool _savedOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Lesson> get _filteredLessons {
    final query = _searchController.text.trim().toLowerCase();
    return widget.controller.lessons.where((lesson) {
      if (_selectedTrack != null && lesson.track != _selectedTrack) {
        return false;
      }
      if (_selectedCategory != null && lesson.category != _selectedCategory) {
        return false;
      }
      if (_selectedDifficulty != null &&
          lesson.difficulty != _selectedDifficulty) {
        return false;
      }
      if (_savedOnly && !widget.controller.isLessonBookmarked(lesson.id)) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack =
            '${lesson.title} ${lesson.subtitle} ${lesson.summary} ${lesson.category.label} ${lesson.track.label}'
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
    final total = widget.controller.lessons.length;
    final done = widget.controller.completedLessonsCount;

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
                      onSelected: (value) => setState(() {
                        _savedOnly = value;
                        if (value) _viewMode = 1;
                      }),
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
                  '$done of $total lessons completed · 3 structured learning tracks',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(
                        value: 0,
                        icon: Icon(Icons.layers_outlined, size: 17),
                        label: Text('Learning Tracks'),
                      ),
                      ButtonSegment(
                        value: 1,
                        icon: Icon(Icons.list_alt_rounded, size: 17),
                        label: Text('Browse All'),
                      ),
                    ],
                    selected: {_viewMode},
                    onSelectionChanged: (selection) =>
                        setState(() => _viewMode = selection.first),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: AppDurations.normal,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _viewMode == 0
                  ? _buildTracksView(context)
                  : _buildBrowseView(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyBanner(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final todayTopic = widget.controller.todayDailyTopic;
    final dailyDone = widget.controller.isTodayDailyTopicCompleted;

    return PressableCard(
      onTap: _openTodayDailyTopic,
      padding: const EdgeInsets.all(15),
      color: dailyDone
          ? AppColors.success.withValues(alpha: isDark ? 0.14 : 0.06)
          : colors.primary.withValues(alpha: isDark ? 0.14 : 0.06),
      borderColor: (dailyDone ? AppColors.success : colors.primary)
          .withValues(alpha: 0.28),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: (dailyDone ? AppColors.success : colors.primary)
                  .withValues(alpha: isDark ? 0.24 : 0.14),
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(
              dailyDone
                  ? Icons.check_circle_outline_rounded
                  : Icons.today_rounded,
              size: 20,
              color: dailyDone ? AppColors.success : colors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dailyDone
                      ? 'DAILY CONVERSATION · DONE'
                      : 'TODAY\'S DAILY CONVERSATION',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: dailyDone ? AppColors.success : colors.primary,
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
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  todayTopic.question,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            Icons.chevron_right_rounded,
            color: dailyDone ? AppColors.success : colors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildTracksView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final total = widget.controller.lessons.length;
    final done = widget.controller.completedLessonsCount;
    final ratio = total == 0 ? 0.0 : done / total;

    return ListView(
      key: const ValueKey('tracks_view'),
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
      children: [
        FadeSlideIn(child: _buildDailyBanner(context)),
        const SizedBox(height: 14),
        // Curriculum Progress Summary
        FadeSlideIn(
          delay: const Duration(milliseconds: 30),
          child: PressableCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Structured curriculum',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${(ratio * 100).round()}%',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Progress step by step through communication skills, conversation techniques, and confident speaking.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                SmoothProgressBar(
                  value: ratio,
                  color: colors.primary,
                  height: 7,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Beginner Essentials Starter Section
        FadeSlideIn(
          delay: const Duration(milliseconds: 45),
          child: _buildBeginnerEssentials(context),
        ),
        const SizedBox(height: 22),

        // Intermediate Builders Section
        FadeSlideIn(
          delay: const Duration(milliseconds: 55),
          child: _buildIntermediateEssentials(context),
        ),
        const SizedBox(height: 22),

        // Advanced Mastery Section
        FadeSlideIn(
          delay: const Duration(milliseconds: 65),
          child: _buildAdvancedEssentials(context),
        ),
        const SizedBox(height: 22),

        // Track Sections
        ...List.generate(LearningTrack.values.length, (trackIndex) {
          final track = LearningTrack.values[trackIndex];
          final trackLessons = widget.controller.lessonsInTrack(track);
          final trackDone = widget.controller.completedLessonsInTrack(track);
          final trackRatio = widget.controller.trackProgress(track);
          final nextLesson = widget.controller.nextLessonInTrack(track);
          final allDone = trackLessons.isNotEmpty && trackDone == trackLessons.length;

          return Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: FadeSlideIn(
              delay: Duration(milliseconds: 60 + (trackIndex * 40)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: track.label,
                    subtitle: track.description,
                    actionLabel: 'See all',
                    onAction: () => setState(() {
                      _selectedTrack = track;
                      _selectedCategory = null;
                      _selectedDifficulty = null;
                      _savedOnly = false;
                      _viewMode = 1;
                    }),
                  ),
                  const SizedBox(height: 10),
                  // Track Card Container
                  PressableCard(
                    padding: const EdgeInsets.all(16),
                    borderColor: track.color.withValues(
                      alpha: isDark ? 0.32 : 0.22,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: track.color.withValues(
                                  alpha: isDark ? 0.24 : 0.12,
                                ),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                              ),
                              child: Icon(
                                track.icon,
                                size: 20,
                                color: track.color,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        '$trackDone of ${trackLessons.length} completed',
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '${(trackRatio * 100).round()}%',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: allDone
                                              ? AppColors.success
                                              : track.color,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  SmoothProgressBar(
                                    value: trackRatio,
                                    color: allDone
                                        ? AppColors.success
                                        : track.color,
                                    height: 6,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(),
                        const SizedBox(height: 10),
                        // Ordered Lessons inside this Track
                        ...List.generate(trackLessons.length, (i) {
                          final lesson = trackLessons[i];
                          final completed =
                              widget.controller.isLessonCompleted(lesson.id);
                          final isNext = !allDone &&
                              nextLesson != null &&
                              nextLesson.id == lesson.id;

                          return InkWell(
                            onTap: () => _openLesson(lesson),
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 9,
                                horizontal: 4,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 26,
                                    height: 26,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: completed
                                          ? AppColors.success.withValues(
                                              alpha: isDark ? 0.24 : 0.14,
                                            )
                                          : isNext
                                              ? track.color
                                              : track.color.withValues(
                                                  alpha: isDark ? 0.18 : 0.1,
                                                ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: completed
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 15,
                                            color: AppColors.success,
                                          )
                                        : Text(
                                            '${i + 1}',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: isNext
                                                  ? Colors.white
                                                  : track.color,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                lesson.title,
                                                style: theme
                                                    .textTheme.bodyMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            if (isNext)
                                              Container(
                                                margin: const EdgeInsets.only(
                                                  left: 6,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 7,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: track.color.withValues(
                                                    alpha: isDark ? 0.24 : 0.12,
                                                  ),
                                                  borderRadius:
                                                      AppRadii.pillRadius,
                                                ),
                                                child: Text(
                                                  'NEXT',
                                                  style: TextStyle(
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: track.color,
                                                    letterSpacing: 0.4,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${lesson.difficulty.label} · ${Formatters.minutesLabel(lesson.durationMinutes)} · +${lesson.xpReward} XP',
                                          style: theme.textTheme.labelSmall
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
                                    size: 18,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                        if (nextLesson != null) ...[
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: allDone
                                ? OutlinedButton.icon(
                                    onPressed: () => _openLesson(nextLesson),
                                    icon: const Icon(
                                      Icons.replay_rounded,
                                      size: 17,
                                    ),
                                    label: const Text('Review track'),
                                  )
                                : FilledButton.icon(
                                    onPressed: () => _openLesson(nextLesson),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: track.color,
                                      foregroundColor: Colors.white,
                                    ),
                                    icon: const Icon(
                                      Icons.play_arrow_rounded,
                                      size: 19,
                                    ),
                                    label: Text(
                                      trackDone == 0
                                          ? 'Start ${track.label}'
                                          : 'Continue next lesson',
                                    ),
                                  ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBeginnerEssentials(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final essentials = widget.controller.beginnerEssentials;
    final doneCount = essentials
        .where((lesson) => widget.controller.isLessonCompleted(lesson.id))
        .length;
    final allDone = essentials.isNotEmpty && doneCount == essentials.length;
    const starterLabels = [
      'Greetings',
      'Self-Intro',
      'Asking Questions',
      'Everyday Chat',
    ];
    const starterIcons = [
      Icons.waving_hand_outlined,
      Icons.badge_outlined,
      Icons.help_outline_rounded,
      Icons.coffee_outlined,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Beginner essentials',
          subtitle:
              '$doneCount of ${essentials.length} completed · Greetings, intros, questions & daily chats',
          actionLabel: 'All beginner',
          onAction: () => setState(() {
            _selectedDifficulty = LessonDifficulty.beginner;
            _selectedTrack = null;
            _selectedCategory = null;
            _savedOnly = false;
            _viewMode = 1;
          }),
        ),
        const SizedBox(height: 10),
        PressableCard(
          padding: const EdgeInsets.all(14),
          borderColor: (allDone ? AppColors.success : AppColors.accentSage)
              .withValues(alpha: isDark ? 0.34 : 0.24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (allDone
                              ? AppColors.success
                              : AppColors.accentSage)
                          .withValues(alpha: isDark ? 0.22 : 0.12),
                      borderRadius: AppRadii.pillRadius,
                    ),
                    child: Text(
                      allDone ? 'STARTER COMPLETE' : 'START HERE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: allDone
                            ? AppColors.success
                            : AppColors.accentSage,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${essentials.isEmpty ? 0 : ((doneCount / essentials.length) * 100).round()}%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: allDone
                          ? AppColors.success
                          : AppColors.accentSage,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SmoothProgressBar(
                value: essentials.isEmpty ? 0 : doneCount / essentials.length,
                color: allDone ? AppColors.success : AppColors.accentSage,
                height: 6,
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  const spacing = 10.0;
                  final tileWidth = (constraints.maxWidth - spacing) / 2;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: List.generate(essentials.length, (i) {
                      final lesson = essentials[i];
                      final completed =
                          widget.controller.isLessonCompleted(lesson.id);
                      final badgeLabel =
                          i < starterLabels.length ? starterLabels[i] : lesson.title;
                      final icon = i < starterIcons.length
                          ? starterIcons[i]
                          : Icons.menu_book_outlined;
                      return SizedBox(
                        width: tileWidth,
                        child: InkWell(
                          onTap: () => _openLesson(lesson),
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          child: Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: (completed
                                      ? AppColors.success
                                      : colors.surfaceContainerHighest)
                                  .withValues(
                                alpha: completed
                                    ? (isDark ? 0.16 : 0.08)
                                    : (isDark ? 0.5 : 0.6),
                              ),
                              borderRadius: BorderRadius.circular(AppRadii.md),
                              border: Border.all(
                                color: completed
                                    ? AppColors.success.withValues(alpha: 0.3)
                                    : colors.outlineVariant,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      completed
                                          ? Icons.check_circle_rounded
                                          : icon,
                                      size: 18,
                                      color: completed
                                          ? AppColors.success
                                          : AppColors.accentSage,
                                    ),
                                    const Spacer(),
                                    Text(
                                      Formatters.minutesLabel(
                                        lesson.durationMinutes,
                                      ),
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  badgeLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  lesson.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIntermediateEssentials(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final essentials = widget.controller.intermediateEssentials;
    final doneCount = essentials
        .where((lesson) => widget.controller.isLessonCompleted(lesson.id))
        .length;
    final allDone = essentials.isNotEmpty && doneCount == essentials.length;
    const labels = [
      'Opinions',
      'Flow',
      'Storytelling',
      'Topic Range',
    ];
    const icons = [
      Icons.record_voice_over_outlined,
      Icons.sync_alt_rounded,
      Icons.auto_stories_outlined,
      Icons.public_outlined,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Intermediate builders',
          subtitle:
              '$doneCount of ${essentials.length} completed · Opinions, flow, storytelling & topic range',
          actionLabel: 'All intermediate',
          onAction: () => setState(() {
            _selectedDifficulty = LessonDifficulty.intermediate;
            _selectedTrack = null;
            _selectedCategory = null;
            _savedOnly = false;
            _viewMode = 1;
          }),
        ),
        const SizedBox(height: 10),
        PressableCard(
          padding: const EdgeInsets.all(14),
          borderColor: (allDone ? AppColors.success : AppColors.accentBlue)
              .withValues(alpha: isDark ? 0.34 : 0.24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (allDone
                              ? AppColors.success
                              : AppColors.accentBlue)
                          .withValues(alpha: isDark ? 0.22 : 0.12),
                      borderRadius: AppRadii.pillRadius,
                    ),
                    child: Text(
                      allDone ? 'LEVEL COMPLETE' : 'LEVEL UP',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: allDone
                            ? AppColors.success
                            : AppColors.accentBlue,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${essentials.isEmpty ? 0 : ((doneCount / essentials.length) * 100).round()}%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: allDone
                          ? AppColors.success
                          : AppColors.accentBlue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SmoothProgressBar(
                value: essentials.isEmpty ? 0 : doneCount / essentials.length,
                color: allDone ? AppColors.success : AppColors.accentBlue,
                height: 6,
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  const spacing = 10.0;
                  final tileWidth = (constraints.maxWidth - spacing) / 2;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: List.generate(essentials.length, (i) {
                      final lesson = essentials[i];
                      final completed =
                          widget.controller.isLessonCompleted(lesson.id);
                      final badgeLabel =
                          i < labels.length ? labels[i] : lesson.title;
                      final icon = i < icons.length
                          ? icons[i]
                          : Icons.menu_book_outlined;
                      return SizedBox(
                        width: tileWidth,
                        child: InkWell(
                          onTap: () => _openLesson(lesson),
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          child: Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: (completed
                                      ? AppColors.success
                                      : colors.surfaceContainerHighest)
                                  .withValues(
                                alpha: completed
                                    ? (isDark ? 0.16 : 0.08)
                                    : (isDark ? 0.5 : 0.6),
                              ),
                              borderRadius: BorderRadius.circular(AppRadii.md),
                              border: Border.all(
                                color: completed
                                    ? AppColors.success.withValues(alpha: 0.3)
                                    : colors.outlineVariant,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      completed
                                          ? Icons.check_circle_rounded
                                          : icon,
                                      size: 18,
                                      color: completed
                                          ? AppColors.success
                                          : AppColors.accentBlue,
                                    ),
                                    const Spacer(),
                                    Text(
                                      Formatters.minutesLabel(
                                        lesson.durationMinutes,
                                      ),
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  badgeLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  lesson.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAdvancedEssentials(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final essentials = widget.controller.advancedEssentials;
    final doneCount = essentials
        .where((lesson) => widget.controller.isLessonCompleted(lesson.id))
        .length;
    final allDone = essentials.isNotEmpty && doneCount == essentials.length;
    const labels = [
      'Professional',
      'Presentations',
      'Debates',
      'Group Talks',
    ];
    const icons = [
      Icons.work_outline,
      Icons.present_to_all_outlined,
      Icons.balance_outlined,
      Icons.groups_outlined,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Advanced mastery',
          subtitle:
              '$doneCount of ${essentials.length} completed · Professional, presentations, debates & groups',
          actionLabel: 'All advanced',
          onAction: () => setState(() {
            _selectedDifficulty = LessonDifficulty.advanced;
            _selectedTrack = null;
            _selectedCategory = null;
            _savedOnly = false;
            _viewMode = 1;
          }),
        ),
        const SizedBox(height: 10),
        PressableCard(
          padding: const EdgeInsets.all(14),
          borderColor: (allDone ? AppColors.success : AppColors.accentPlum)
              .withValues(alpha: isDark ? 0.34 : 0.24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (allDone
                              ? AppColors.success
                              : AppColors.accentPlum)
                          .withValues(alpha: isDark ? 0.22 : 0.12),
                      borderRadius: AppRadii.pillRadius,
                    ),
                    child: Text(
                      allDone ? 'MASTERY COMPLETE' : 'HIGH IMPACT',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: allDone
                            ? AppColors.success
                            : AppColors.accentPlum,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${essentials.isEmpty ? 0 : ((doneCount / essentials.length) * 100).round()}%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: allDone
                          ? AppColors.success
                          : AppColors.accentPlum,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SmoothProgressBar(
                value: essentials.isEmpty ? 0 : doneCount / essentials.length,
                color: allDone ? AppColors.success : AppColors.accentPlum,
                height: 6,
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  const spacing = 10.0;
                  final tileWidth = (constraints.maxWidth - spacing) / 2;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: List.generate(essentials.length, (i) {
                      final lesson = essentials[i];
                      final completed =
                          widget.controller.isLessonCompleted(lesson.id);
                      final badgeLabel =
                          i < labels.length ? labels[i] : lesson.title;
                      final icon = i < icons.length
                          ? icons[i]
                          : Icons.menu_book_outlined;
                      return SizedBox(
                        width: tileWidth,
                        child: InkWell(
                          onTap: () => _openLesson(lesson),
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          child: Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: (completed
                                      ? AppColors.success
                                      : colors.surfaceContainerHighest)
                                  .withValues(
                                alpha: completed
                                    ? (isDark ? 0.16 : 0.08)
                                    : (isDark ? 0.5 : 0.6),
                              ),
                              borderRadius: BorderRadius.circular(AppRadii.md),
                              border: Border.all(
                                color: completed
                                    ? AppColors.success.withValues(alpha: 0.3)
                                    : colors.outlineVariant,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      completed
                                          ? Icons.check_circle_rounded
                                          : icon,
                                      size: 18,
                                      color: completed
                                          ? AppColors.success
                                          : AppColors.accentPlum,
                                    ),
                                    const Spacer(),
                                    Text(
                                      Formatters.minutesLabel(
                                        lesson.durationMinutes,
                                      ),
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  badgeLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  lesson.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBrowseView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final lessons = _filteredLessons;

    return Column(
      key: const ValueKey('browse_view'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Filter lessons by keyword...',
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
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ChoiceChip(
                      label: const Text('All tracks'),
                      selected: _selectedTrack == null,
                      onSelected: (_) => setState(() => _selectedTrack = null),
                    ),
                    const SizedBox(width: 8),
                    ...LearningTrack.values.map(
                      (track) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(track.label),
                          selected: _selectedTrack == track,
                          onSelected: (_) => setState(() {
                            _selectedTrack =
                                _selectedTrack == track ? null : track;
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ChoiceChip(
                      label: const Text('All levels'),
                      selected: _selectedDifficulty == null,
                      onSelected: (_) =>
                          setState(() => _selectedDifficulty = null),
                    ),
                    const SizedBox(width: 8),
                    ...LessonDifficulty.values.map(
                      (level) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(level.label),
                          selected: _selectedDifficulty == level,
                          onSelected: (_) => setState(() {
                            _selectedDifficulty =
                                _selectedDifficulty == level ? null : level;
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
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
                          : 'Try clearing your search or choosing a different track or category.',
                      actionLabel: 'Reset filters',
                      onAction: () {
                        _searchController.clear();
                        setState(() {
                          _selectedTrack = null;
                          _selectedCategory = null;
                          _selectedDifficulty = null;
                          _savedOnly = false;
                        });
                      },
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                  itemCount: lessons.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final lesson = lessons[index];
                    final completed =
                        widget.controller.isLessonCompleted(lesson.id);
                    final bookmarked =
                        widget.controller.isLessonBookmarked(lesson.id);

                    return FadeSlideIn(
                      delay: Duration(milliseconds: (index * 30).clamp(0, 180)),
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
                                Expanded(
                                  child: Text(
                                    lesson.track.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: lesson.track.color,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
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
    );
  }
}
