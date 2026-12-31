import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/daily_topic.dart';
import '../models/scenario.dart';
import '../providers/talkora_controller.dart';
import '../services/feedback_analyzer.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/motion.dart';
import '../widgets/phrase_card.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';

class DailyTopicScreen extends StatefulWidget {
  const DailyTopicScreen({
    super.key,
    required this.controller,
    required this.topic,
    required this.topicDate,
    this.isToday = true,
  });

  final TalkoraController controller;
  final DailyConversationTopic topic;
  final DateTime topicDate;
  final bool isToday;

  @override
  State<DailyTopicScreen> createState() => _DailyTopicScreenState();
}

class _DailyTopicScreenState extends State<DailyTopicScreen> {
  final TextEditingController _responseController = TextEditingController();
  CommunicationFeedback? _feedback;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing =
        widget.controller.dailyTopicCompletionForDate(widget.topicDate);
    if (existing != null && existing.userResponse.isNotEmpty) {
      _responseController.text = existing.userResponse;
      _feedback = FeedbackAnalyzer.analyzeReply(existing.userResponse);
    }
  }

  @override
  void dispose() {
    _responseController.dispose();
    super.dispose();
  }

  int get _wordCount {
    final trimmed = _responseController.text.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .length;
  }

  Future<void> _copyPhrase(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied phrase to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _analyzeAndComplete() async {
    final text = _responseController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Write a short reply first, or tap "Mark practiced".'),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    final result = FeedbackAnalyzer.analyzeReply(text);
    setState(() {
      _feedback = result;
      _saving = true;
    });

    final firstTime = await widget.controller.completeDailyTopic(
      topic: widget.topic,
      userResponse: text,
      overallScore: result.overall,
      date: widget.topicDate,
    );

    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          firstTime
              ? 'Daily conversation completed! +${widget.topic.xpReward} XP'
              : 'Updated your response · +5 XP bonus',
        ),
      ),
    );
  }

  Future<void> _markPracticedAloud() async {
    setState(() => _saving = true);
    final existing =
        widget.controller.dailyTopicCompletionForDate(widget.topicDate);
    final firstTime = await widget.controller.completeDailyTopic(
      topic: widget.topic,
      userResponse: _responseController.text.trim().isNotEmpty
          ? _responseController.text.trim()
          : (existing?.userResponse ?? ''),
      overallScore: _feedback?.overall ?? existing?.overallScore,
      date: widget.topicDate,
    );

    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          firstTime
              ? 'Marked practiced aloud! +${widget.topic.xpReward} XP'
              : 'Practice logged · +5 XP bonus',
        ),
      ),
    );
  }

  void _openTopicForDate(DateTime date, DailyConversationTopic topic) {
    final now = DateTime.now();
    final isToday = Formatters.dateKey(date) == Formatters.dateKey(now);
    Navigator.of(context).pushReplacement(
      buildSmoothRoute<void>(
        DailyTopicScreen(
          controller: widget.controller,
          topic: topic,
          topicDate: date,
          isToday: isToday,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final topic = widget.topic;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final completion =
            widget.controller.dailyTopicCompletionForDate(widget.topicDate);
        final isCompleted = completion != null;
        final recentTopics = widget.controller.recentDailyTopics(days: 6);
        final dateLabel = widget.isToday
            ? 'Today · ${Formatters.shortDate(widget.topicDate)}'
            : Formatters.relativeDate(widget.topicDate);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.isToday ? 'Daily Conversation' : 'Past Daily Topic',
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: (isCompleted
                              ? AppColors.success
                              : (isDark
                                  ? AppColors.accentGoldLight
                                  : AppColors.accentGold))
                          .withValues(alpha: isDark ? 0.2 : 0.12),
                      borderRadius: AppRadii.pillRadius,
                    ),
                    child: Text(
                      isCompleted ? 'Completed' : '+${topic.xpReward} XP',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isCompleted
                            ? AppColors.success
                            : (isDark
                                ? AppColors.accentGoldLight
                                : AppColors.accentGold),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
            children: [
              // Hero Prompt Card
              FadeSlideIn(
                child: Container(
                  padding: const EdgeInsets.all(22),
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: AppRadii.pillRadius,
                            ),
                            child: Text(
                              widget.isToday
                                  ? 'TOPIC OF THE DAY'
                                  : dateLabel.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          Text(
                            '${topic.difficulty.label} · ${Formatters.minutesLabel(topic.durationMinutes)}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        topic.title,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '"${topic.question}"',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          height: 1.28,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              Formatters.weekdayMonthDay(widget.topicDate),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (widget.isToday)
                            Text(
                              'Next in ${Formatters.timeUntilTomorrow()}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Context & Coaching Tip
              FadeSlideIn(
                delay: const Duration(milliseconds: 50),
                child: PressableCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CategoryBadge(
                            category: topic.category,
                            compact: true,
                          ),
                          const Spacer(),
                          Icon(
                            Icons.auto_awesome_outlined,
                            size: 16,
                            color: colors.primary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        topic.context,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurface,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(
                            alpha: isDark ? 0.14 : 0.07,
                          ),
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 18,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Coach tip',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    topic.coachingTip,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurface,
                                      height: 1.42,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Practice Your Response
              FadeSlideIn(
                delay: const Duration(milliseconds: 90),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      title: 'Practice your answer',
                      subtitle:
                          'Draft a reply for instant feedback or practice it aloud',
                    ),
                    const SizedBox(height: 12),
                    PressableCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _responseController,
                            minLines: 3,
                            maxLines: 6,
                            textCapitalization: TextCapitalization.sentences,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText:
                                  'Type how you would answer today\'s topic — end with an open question to keep the conversation going...',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                '$_wordCount ${_wordCount == 1 ? 'word' : 'words'}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              if (_responseController.text.isNotEmpty)
                                TextButton(
                                  onPressed: () {
                                    _responseController.clear();
                                    setState(() => _feedback = null);
                                  },
                                  child: const Text('Clear'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              FilledButton.icon(
                                onPressed:
                                    _saving ? null : _analyzeAndComplete,
                                icon: const Icon(
                                  Icons.analytics_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  isCompleted
                                      ? 'Update & analyze'
                                      : 'Analyze & complete',
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed:
                                    _saving ? null : _markPracticedAloud,
                                icon: Icon(
                                  isCompleted
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.record_voice_over_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  isCompleted
                                      ? 'Practiced again'
                                      : 'Mark practiced',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              if (_feedback != null) ...[
                const SizedBox(height: 14),
                FadeSlideIn(
                  child: _FeedbackResultCard(feedback: _feedback!),
                ),
              ],
              const SizedBox(height: 24),

              // Follow-up Questions
              FadeSlideIn(
                delay: const Duration(milliseconds: 130),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      title: 'Keep it going',
                      subtitle: 'Follow-up questions to deepen the conversation',
                    ),
                    const SizedBox(height: 12),
                    PressableCard(
                      child: Column(
                        children: List.generate(
                          topic.followUpPrompts.length,
                          (index) {
                            final prompt = topic.followUpPrompts[index];
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom:
                                    index == topic.followUpPrompts.length - 1
                                        ? 0
                                        : 12,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: colors.primary.withValues(
                                        alpha: isDark ? 0.2 : 0.1,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${index + 1}',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      prompt,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        height: 1.45,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Useful Phrases
              FadeSlideIn(
                delay: const Duration(milliseconds: 170),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      title: 'Useful phrases',
                      subtitle: 'Tap copy or bookmark straight to your phrasebook',
                    ),
                    const SizedBox(height: 12),
                    ...topic.usefulPhrases.map(
                      (phrase) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: PhraseCard(
                          phrase: phrase,
                          subtitle: topic.title,
                          saved: widget.controller.isPhraseSaved(phrase),
                          onCopy: () => _copyPhrase(phrase),
                          onToggleSave: () =>
                              widget.controller.toggleSavedPhrase(
                            phrase: phrase,
                            context: 'Daily topic: ${topic.title}',
                            category: topic.category.label,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Past Topics Strip
              FadeSlideIn(
                delay: const Duration(milliseconds: 210),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      title: 'Recent daily topics',
                      subtitle: 'Catch up on a previous day\'s conversation starter',
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 122,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: recentTopics.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final entry = recentTopics[index];
                          final done = entry.completion != null;
                          final selected = Formatters.dateKey(entry.date) ==
                              Formatters.dateKey(widget.topicDate);

                          return SizedBox(
                            width: 188,
                            child: PressableCard(
                              onTap: selected
                                  ? null
                                  : () => _openTopicForDate(
                                        entry.date,
                                        entry.topic,
                                      ),
                              padding: const EdgeInsets.all(13),
                              borderColor: selected
                                  ? colors.primary
                                  : (done
                                      ? AppColors.success.withValues(alpha: 0.35)
                                      : null),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        Formatters.relativeDate(entry.date),
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: selected
                                              ? colors.primary
                                              : colors.onSurfaceVariant,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const Spacer(),
                                      Icon(
                                        done
                                            ? Icons.check_circle_rounded
                                            : entry.topic.category.icon,
                                        size: 15,
                                        color: done
                                            ? AppColors.success
                                            : entry.topic.category.color,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    entry.topic.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      height: 1.28,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    done
                                        ? (entry.completion?.overallScore !=
                                                null
                                            ? 'Score ${entry.completion!.overallScore}'
                                            : 'Completed')
                                        : entry.topic.category.label,
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      color: done
                                          ? AppColors.success
                                          : colors.onSurfaceVariant,
                                    ),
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
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FeedbackResultCard extends StatelessWidget {
  const _FeedbackResultCard({required this.feedback});

  final CommunicationFeedback feedback;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final overall = feedback.overall;
    final scoreColor = overall >= 80
        ? AppColors.success
        : overall >= 65
            ? colors.primary
            : AppColors.warning;

    return PressableCard(
      borderColor: scoreColor.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProgressRing(
                progress: overall / 100,
                label: '$overall',
                sublabel: 'score',
                color: scoreColor,
                size: 68,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Formatters.scoreLabel(overall),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scoreColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      feedback.summary,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurface,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ScoreMiniBar(
                  label: 'Clarity',
                  score: feedback.clarity,
                  color: isDark ? AppColors.primaryLight : AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ScoreMiniBar(
                  label: 'Empathy',
                  score: feedback.empathy,
                  color:
                      isDark ? AppColors.secondaryLight : AppColors.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ScoreMiniBar(
                  label: 'Confidence',
                  score: feedback.confidence,
                  color: isDark
                      ? AppColors.accentGoldLight
                      : AppColors.accentGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...feedback.strengths.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurface,
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ...feedback.improvements.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.tips_and_updates_outlined,
                    size: 16,
                    color: isDark
                        ? AppColors.accentGoldLight
                        : AppColors.accentGold,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreMiniBar extends StatelessWidget {
  const _ScoreMiniBar({
    required this.label,
    required this.score,
    required this.color,
  });

  final String label;
  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              '$score',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        SmoothProgressBar(
          value: score / 100,
          color: color,
          height: 5,
        ),
      ],
    );
  }
}
