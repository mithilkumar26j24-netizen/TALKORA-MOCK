import 'package:material_ui/material_ui.dart';

import '../models/guided_practice.dart';
import '../models/lesson.dart';
import '../models/scenario.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/motion.dart';
import 'ai_partner_screen.dart';
import 'guided_practice_screen.dart';
import 'qa_activity_screen.dart';
import 'quick_drill_screen.dart';
import 'roleplay_screen.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.controller});

  final TalkoraController controller;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  int _modeIndex = 0;
  LessonCategory? _selectedCategory;

  void _openScenario(RoleplayScenario scenario) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        RoleplayScreen(
          controller: widget.controller,
          scenario: scenario,
        ),
      ),
    );
  }

  void _openGuidedConversation(GuidedConversation conversation) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        GuidedPracticeScreen(
          controller: widget.controller,
          conversation: conversation,
        ),
      ),
    );
  }

  void _openDrillSet({DrillType? type}) {
    final items = type == null
        ? widget.controller.drills
        : widget.controller.drills.where((d) => d.type == type).toList();
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        QuickDrillScreen(
          controller: widget.controller,
          title: type?.label ?? 'Mixed Quick Drills',
          drills: items,
        ),
      ),
    );
  }

  void _openQaSet({LessonDifficulty? difficulty}) {
    final items = difficulty == null
        ? widget.controller.qaQuestions
        : widget.controller.qaQuestions
            .where((q) => q.difficulty == difficulty)
            .toList();
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        QaActivityScreen(
          controller: widget.controller,
          title: difficulty == null
              ? 'Q&A Activities'
              : '${difficulty.label} Q&A',
          questions: items,
        ),
      ),
    );
  }

  void _openAiPartner() {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        AiPartnerScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Interactive Practice',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Rehearse real moments or sharpen phrasing with instant feedback.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                PressableCard(
                  onTap: _openAiPartner,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  color: colors.primary.withValues(
                    alpha: theme.brightness == Brightness.dark ? 0.16 : 0.07,
                  ),
                  borderColor: colors.primary.withValues(alpha: 0.28),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(
                            alpha: theme.brightness == Brightness.dark
                                ? 0.28
                                : 0.14,
                          ),
                          borderRadius: BorderRadius.circular(AppRadii.sm + 2),
                        ),
                        child: Icon(
                          Icons.auto_awesome_outlined,
                          size: 19,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI Conversation Partner',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Chat on any topic & get instant phrasing suggestions',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(
                        value: 0,
                        icon: Icon(Icons.forum_outlined, size: 17),
                        label: Text('Roleplays'),
                      ),
                      ButtonSegment(
                        value: 1,
                        icon: Icon(Icons.question_answer_outlined, size: 17),
                        label: Text('Guided'),
                      ),
                      ButtonSegment(
                        value: 2,
                        icon: Icon(Icons.quiz_outlined, size: 17),
                        label: Text('Q&A'),
                      ),
                    ],
                    selected: {_modeIndex},
                    onSelectionChanged: (selection) =>
                        setState(() => _modeIndex = selection.first),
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
              child: _modeIndex == 0
                  ? _buildRoleplays(context)
                  : _modeIndex == 1
                      ? _buildGuided(context)
                      : _buildDrills(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleplays(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final allScenarios = widget.controller.scenarios;
    final scenarios = _selectedCategory == null
        ? allScenarios
        : allScenarios.where((s) => s.category == _selectedCategory).toList();

    return Column(
      key: const ValueKey('roleplays'),
      children: [
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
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
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            itemCount: scenarios.length + (_selectedCategory == null ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (_selectedCategory == null && index == 0) {
                final practicedCount = widget.controller.progress.sessionHistory
                    .map((s) => s.scenarioId)
                    .toSet()
                    .length;
                return FadeSlideIn(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? const [Color(0xFF284B68), Color(0xFF1A3145)]
                            : const [AppColors.accentBlue, Color(0xFF2B5270)],
                      ),
                      borderRadius: BorderRadius.circular(AppRadii.xxl - 4),
                      boxShadow: AppShadows.hero(
                        AppColors.accentBlue,
                        theme.brightness,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$practicedCount/${allScenarios.length} SCENARIOS PRACTICED',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Real-life roleplay scenarios',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Practice meeting someone new, talking with teachers, interviews, and collaborating with colleagues.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 13.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final scenarioIndex =
                  _selectedCategory == null ? index - 1 : index;
              final scenario = scenarios[scenarioIndex];
              final attempts = widget.controller.progress.sessionHistory
                  .where((s) => s.scenarioId == scenario.id)
                  .toList();
              final bestScore = attempts.isEmpty
                  ? null
                  : attempts
                      .map((e) => e.overallScore)
                      .reduce((a, b) => a > b ? a : b);

              return FadeSlideIn(
                delay: Duration(
                  milliseconds: (scenarioIndex * 35).clamp(0, 210),
                ),
                child: PressableCard(
                  onTap: () => _openScenario(scenario),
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
                          Text(
                            scenario.difficulty.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          if (bestScore != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.12),
                                borderRadius: AppRadii.pillRadius,
                              ),
                              child: Text(
                                'Best $bestScore',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        scenario.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        scenario.subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.42,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: scenario.category.color
                                .withValues(alpha: isDark ? 0.22 : 0.12),
                            child: Text(
                              scenario.partnerName[0],
                              style: TextStyle(
                                color: scenario.category.color,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              '${scenario.partnerName} · ${scenario.setting}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '+${scenario.xpReward} XP',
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

  Widget _buildGuided(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final allItems = widget.controller.guidedConversations;
    final items = _selectedCategory == null
        ? allItems
        : allItems.where((g) => g.category == _selectedCategory).toList();
    final doneCount = widget.controller.completedGuidedCount;

    return Column(
      key: const ValueKey('guided'),
      children: [
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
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
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              FadeSlideIn(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? const [Color(0xFF1A5B5B), Color(0xFF0E3436)]
                          : const [AppColors.primary, AppColors.primaryDeep],
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.xxl - 4),
                    boxShadow:
                        AppShadows.hero(AppColors.primary, theme.brightness),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$doneCount/${allItems.length} GUIDED PRACTICES DONE',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Guided Q&A Practice',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Follow step-by-step prompts, tap sentence starters, compare sample responses, and get instant feedback.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(items.length, (index) {
                final item = items[index];
                final completed = widget.controller.isGuidedCompleted(item.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FadeSlideIn(
                    delay: Duration(milliseconds: (index * 35).clamp(0, 210)),
                    child: PressableCard(
                      onTap: () => _openGuidedConversation(item),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CategoryBadge(
                                category: item.category,
                                compact: true,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                item.difficulty.label,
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
                                    color: AppColors.success.withValues(
                                      alpha: isDark ? 0.2 : 0.11,
                                    ),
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
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            item.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.42,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Icon(
                                Icons.question_answer_outlined,
                                size: 14,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${item.steps.length} guided turns · ${Formatters.minutesLabel(item.durationMinutes)}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '+${item.xpReward} XP',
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
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDrills(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final doneCount = widget.controller.completedDrillsCount;
    final totalCount = widget.controller.drills.length;
    final qaDone = widget.controller.completedQaCount;
    final qaTotal = widget.controller.qaQuestions.length;
    final qaAvg = widget.controller.averageQaScore.round();

    const icons = {
      DrillType.reframe: Icons.auto_fix_high_outlined,
      DrillType.fillerBuster: Icons.graphic_eq_rounded,
      DrillType.openQuestion: Icons.help_outline_rounded,
      DrillType.toneCheck: Icons.tune_rounded,
    };

    const accents = {
      DrillType.reframe: AppColors.primary,
      DrillType.fillerBuster: AppColors.secondary,
      DrillType.openQuestion: AppColors.accentBlue,
      DrillType.toneCheck: AppColors.accentPlum,
    };

    return ListView(
      key: const ValueKey('drills'),
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
      children: [
        FadeSlideIn(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [Color(0xFF3E3557), Color(0xFF28223A)]
                    : const [AppColors.accentPlum, Color(0xFF53436E)],
              ),
              borderRadius: BorderRadius.circular(AppRadii.xxl - 4),
              boxShadow: AppShadows.hero(
                AppColors.accentPlum,
                theme.brightness,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  qaDone == 0
                      ? '$qaTotal CONVERSATION QUESTIONS'
                      : '$qaDone/$qaTotal ANSWERED · AVG SCORE $qaAvg',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Answer & Get Feedback',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Answer real conversation questions in your own words for instant clarity, empathy, and confidence coaching.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _openQaSet(),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.accentPlum,
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      label: const Text('Start Q&A session'),
                    ),
                    ...LessonDifficulty.values.map(
                      (level) => OutlinedButton(
                        onPressed: () => _openQaSet(difficulty: level),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        child: Text(level.label),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Quick Choice Drills',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        FadeSlideIn(
          delay: const Duration(milliseconds: 40),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [Color(0xFF9C4D3B), Color(0xFF6B3227)]
                    : const [AppColors.secondary, AppColors.secondaryDeep],
              ),
              borderRadius: BorderRadius.circular(AppRadii.xxl - 4),
              boxShadow: AppShadows.hero(AppColors.secondary, theme.brightness),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$doneCount/$totalCount DRILLS MASTERED',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  '2-minute warm-up',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Practice phrasing, tone, and active listening reflexes in one quick set.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _openDrillSet(),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.secondaryDeep,
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 20),
                  label: const Text('Start mixed set'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(DrillType.values.length, (i) {
          final type = DrillType.values[i];
          final group =
              widget.controller.drills.where((d) => d.type == type).toList();
          final mastered = group
              .where((d) => widget.controller.isDrillCompleted(d.id))
              .length;
          final accent = accents[type] ?? AppColors.primary;
          final icon = icons[type] ?? Icons.bolt_outlined;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: FadeSlideIn(
              delay: Duration(milliseconds: 50 + (i * 40)),
              child: PressableCard(
                onTap: () => _openDrillSet(type: type),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: isDark ? 0.22 : 0.11),
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      child: Icon(icon, color: accent, size: 21),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            type.label,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            type.description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Row(
                            children: [
                              Expanded(
                                child: SmoothProgressBar(
                                  value: group.isEmpty
                                      ? 0
                                      : mastered / group.length,
                                  color: accent,
                                  height: 5,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '$mastered/${group.length}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 6),
        Text(
          'Tip: Say your chosen line aloud once to build natural rhythm (${Formatters.minutesLabel(1)} habit).',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}
