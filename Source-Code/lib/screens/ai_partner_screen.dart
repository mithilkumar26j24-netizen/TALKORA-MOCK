import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../data/ai_partner_topics_data.dart';
import '../models/ai_partner.dart';
import '../models/lesson.dart';
import '../providers/talkora_controller.dart';
import '../services/ai_partner_engine.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/motion.dart';
import '../widgets/progress_ring.dart';

class AiPartnerScreen extends StatefulWidget {
  const AiPartnerScreen({
    super.key,
    required this.controller,
    this.initialTopic,
  });

  final TalkoraController controller;
  final AiPartnerTopic? initialTopic;

  @override
  State<AiPartnerScreen> createState() => _AiPartnerScreenState();
}

class _AiPartnerScreenState extends State<AiPartnerScreen> {
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _customTopicController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  AiPartnerTopic? _activeTopic;
  PartnerStyle _style = PartnerStyle.supportive;
  LessonCategory _customCategory = LessonCategory.dailyLife;
  final List<AiChatMessage> _messages = [];
  final Set<String> _expandedTips = {};
  bool _showSummary = false;
  bool _sessionSaved = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialTopic != null) {
      _startConversation(widget.initialTopic!, notify: false);
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _customTopicController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  int get _userTurnCount => _messages.where((m) => m.isUser).length;

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: AppDurations.smooth,
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _startConversation(AiPartnerTopic topic, {bool notify = true}) {
    void update() {
      _activeTopic = topic;
      _showSummary = false;
      _sessionSaved = false;
      _expandedTips.clear();
      _messageController.clear();
      _messages
        ..clear()
        ..add(
          AiChatMessage(
            id: 'partner_open_${DateTime.now().microsecondsSinceEpoch}',
            isUser: false,
            text: topic.openingLine,
            timestamp: DateTime.now(),
          ),
        );
    }

    if (notify) {
      setState(update);
    } else {
      update();
    }
  }

  void _startCustomTopic() {
    final text = _customTopicController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a conversation topic first, or choose one below.'),
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    _startConversation(
      createCustomAiTopic(text, category: _customCategory),
    );
    _customTopicController.clear();
  }

  void _sendMessage([String? overrideText]) {
    final topic = _activeTopic;
    if (topic == null) return;
    final text = (overrideText ?? _messageController.text).trim();
    if (text.isEmpty) return;

    final turnIndex = _userTurnCount;
    final evaluation = AiPartnerEngine.evaluateUserMessage(
      userText: text,
      topic: topic,
      style: _style,
    );
    final reply = AiPartnerEngine.generatePartnerReply(
      userText: text,
      topic: topic,
      style: _style,
      turnIndex: turnIndex,
    );

    final stamp = DateTime.now().microsecondsSinceEpoch;
    final userMsgId = 'user_$stamp';

    setState(() {
      _messages.add(
        AiChatMessage(
          id: userMsgId,
          isUser: true,
          text: text,
          timestamp: DateTime.now(),
          evaluation: evaluation,
        ),
      );
      _expandedTips.add(userMsgId);
      _messages.add(
        AiChatMessage(
          id: 'ai_${stamp + 1}',
          isUser: false,
          text: reply,
          timestamp: DateTime.now(),
        ),
      );
      _messageController.clear();
    });
    _scrollToBottom();
  }

  Future<void> _copyText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied suggestion to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  int _avgDimension(int Function(AiTurnEvaluation eval) selector) {
    final evals = _messages
        .where((m) => m.isUser && m.evaluation != null)
        .map((m) => m.evaluation!)
        .toList();
    if (evals.isEmpty) return 0;
    final sum = evals.fold<int>(0, (acc, e) => acc + selector(e));
    return (sum / evals.length).round();
  }

  Future<void> _finishSession() async {
    final topic = _activeTopic;
    if (topic == null) return;
    if (_userTurnCount == 0) {
      setState(() => _activeTopic = null);
      return;
    }

    if (!_sessionSaved) {
      _sessionSaved = true;
      await widget.controller.recordAiPartnerSession(
        topic: topic,
        turnsCompleted: _userTurnCount,
        clarityScore: _avgDimension((e) => e.feedback.clarity),
        empathyScore: _avgDimension((e) => e.feedback.empathy),
        confidenceScore: _avgDimension((e) => e.feedback.confidence),
      );
    }
    if (!mounted) return;
    setState(() => _showSummary = true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final topic = _activeTopic;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        if (topic == null) {
          return _buildTopicPicker(context);
        }
        if (_showSummary) {
          return _buildSummaryView(context, topic);
        }

        final suggestions = AiPartnerEngine.replySuggestions(
          topic: topic,
          turnIndex: _userTurnCount,
        );

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Talkora AI · ${_style.label.split(' ').first}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${topic.title} · $_userTurnCount ${_userTurnCount == 1 ? 'turn' : 'turns'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => setState(() => _activeTopic = null),
                child: const Text('Topics'),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilledButton(
                  onPressed: _userTurnCount > 0 ? _finishSession : null,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Finish'),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    return message.isUser
                        ? _buildUserMessage(context, topic, message)
                        : _buildPartnerMessage(context, message);
                  },
                ),
              ),
              // Live Idea Prompts Strip
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  itemCount: suggestions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final idea = suggestions[index];
                    return ActionChip(
                      avatar: Icon(
                        Icons.auto_awesome_outlined,
                        size: 14,
                        color: colors.primary,
                      ),
                      label: Text(
                        idea.length > 40 ? '${idea.substring(0, 40)}...' : idea,
                      ),
                      onPressed: () {
                        _messageController.text = idea;
                        _messageController.selection = TextSelection.fromPosition(
                          TextPosition(offset: idea.length),
                        );
                        setState(() {});
                      },
                    );
                  },
                ),
              ),
              // Message Composer
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 8, 12, 12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(
                      top: BorderSide(color: colors.outlineVariant),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          minLines: 1,
                          maxLines: 3,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          decoration: const InputDecoration(
                            hintText: 'Type your reply to practice...',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () => _sendMessage(),
                        tooltip: 'Send message',
                        icon: const Icon(Icons.send_rounded, size: 19),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopicPicker(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final topics = widget.controller.aiPartnerTopics;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Conversation Partner'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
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
                boxShadow: AppShadows.hero(AppColors.primary, theme.brightness),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: AppRadii.pillRadius,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_outlined,
                          size: 13,
                          color: Colors.white,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'OFFLINE SMART COACH',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Practice freely on any topic',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Chat back and forth, get instant response scores, and see sharper phrasing suggestions after every turn.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.86),
                      height: 1.42,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Partner Style Selector
          Text(
            'Partner style',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: PartnerStyle.values.map((style) {
              return ChoiceChip(
                label: Text(style.label),
                selected: _style == style,
                onSelected: (_) => setState(() => _style = style),
              );
            }).toList(),
          ),
          const SizedBox(height: 6),
          Text(
            _style.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),

          // Custom Topic Input
          Text(
            'Practice a custom topic',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          PressableCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _customTopicController,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _startCustomTopic(),
                  decoration: const InputDecoration(
                    hintText: 'e.g. Negotiating a deadline, hosting a club...',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<LessonCategory>(
                        initialValue: _customCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          isDense: true,
                        ),
                        items: LessonCategory.values
                            .map(
                              (cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat.label),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _customCategory = value);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: _startCustomTopic,
                      child: const Text('Start'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Curated Topics List
          Text(
            'Choose a topic',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...topics.map(
            (topic) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PressableCard(
                onTap: () => _startConversation(topic),
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CategoryBadge(category: topic.category, compact: true),
                        const Spacer(),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 17,
                          color: colors.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Text(
                      topic.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      topic.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartnerMessage(BuildContext context, AiChatMessage message) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14, right: 32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: colors.primary.withValues(
              alpha: isDark ? 0.24 : 0.14,
            ),
            child: Icon(
              Icons.auto_awesome_outlined,
              size: 16,
              color: colors.primary,
            ),
          ),
          const SizedBox(width: 9),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(AppRadii.lg),
                  bottomLeft: Radius.circular(AppRadii.lg),
                  bottomRight: Radius.circular(AppRadii.lg),
                ),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Text(
                message.text,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserMessage(
    BuildContext context,
    AiPartnerTopic topic,
    AiChatMessage message,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final eval = message.evaluation;
    final expanded = _expandedTips.contains(message.id);
    final savedRewrite = eval != null &&
        widget.controller.isPhraseSaved(eval.suggestedRewrite);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadii.lg),
                topRight: Radius.circular(4),
                bottomLeft: Radius.circular(AppRadii.lg),
                bottomRight: Radius.circular(AppRadii.lg),
              ),
            ),
            child: Text(
              message.text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onPrimary,
                height: 1.45,
              ),
            ),
          ),
          if (eval != null) ...[
            const SizedBox(height: 6),
            InkWell(
              onTap: () => setState(() {
                if (expanded) {
                  _expandedTips.remove(message.id);
                } else {
                  _expandedTips.add(message.id);
                }
              }),
              borderRadius: AppRadii.pillRadius,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (eval.feedback.overall >= 80
                          ? AppColors.success
                          : colors.primary)
                      .withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: AppRadii.pillRadius,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Score ${eval.feedback.overall} · ${expanded ? 'Hide tips' : 'View tips'}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: eval.feedback.overall >= 80
                            ? AppColors.success
                            : colors.primary,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: eval.feedback.overall >= 80
                          ? AppColors.success
                          : colors.primary,
                    ),
                  ],
                ),
              ),
            ),
            if (expanded) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.26),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Clarity ${eval.feedback.clarity} · Empathy ${eval.feedback.empathy} · Confidence ${eval.feedback.confidence}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      eval.quickTip,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurface,
                        height: 1.4,
                      ),
                    ),
                    if (eval.feedback.detectedFillers.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: eval.feedback.detectedFillers.map((filler) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(
                                alpha: isDark ? 0.2 : 0.12,
                              ),
                              borderRadius: AppRadii.pillRadius,
                            ),
                            child: Text(
                              'Filler: "$filler"',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.warning,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(
                          alpha: isDark ? 0.14 : 0.06,
                        ),
                        borderRadius: BorderRadius.circular(AppRadii.sm + 2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Try saying instead',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: () =>
                                    _copyText(eval.suggestedRewrite),
                                icon: Icon(
                                  Icons.copy_outlined,
                                  size: 16,
                                  color: colors.onSurfaceVariant,
                                ),
                                visualDensity: VisualDensity.compact,
                                tooltip: 'Copy suggestion',
                              ),
                              IconButton(
                                onPressed: () =>
                                    widget.controller.toggleSavedPhrase(
                                  phrase: eval.suggestedRewrite,
                                  context: 'AI Partner: ${topic.title}',
                                  category: topic.category.label,
                                ),
                                icon: Icon(
                                  savedRewrite
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  size: 17,
                                  color: savedRewrite
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                ),
                                visualDensity: VisualDensity.compact,
                                tooltip: savedRewrite
                                    ? 'Remove from phrasebook'
                                    : 'Save to phrasebook',
                              ),
                            ],
                          ),
                          Text(
                            '"${eval.suggestedRewrite}"',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryView(BuildContext context, AiPartnerTopic topic) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final clarity = _avgDimension((e) => e.feedback.clarity);
    final empathy = _avgDimension((e) => e.feedback.empathy);
    final confidence = _avgDimension((e) => e.feedback.confidence);
    final overall = ((clarity + empathy + confidence) / 3).round();
    final gold = isDark ? AppColors.accentGoldLight : AppColors.accentGold;

    return Scaffold(
      appBar: AppBar(title: const Text('Session Summary')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Center(
            child: ProgressRing(
              progress: overall / 100,
              label: '$overall',
              sublabel: 'avg score',
              color: overall >= 80 ? AppColors.success : colors.primary,
              size: 102,
              strokeWidth: 8,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            Formatters.scoreLabel(overall),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'You practiced $_userTurnCount ${_userTurnCount == 1 ? 'turn' : 'turns'} on "${topic.title}".',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: isDark ? 0.18 : 0.12),
                borderRadius: AppRadii.pillRadius,
                border: Border.all(color: gold.withValues(alpha: 0.28)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt_outlined, color: gold, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    '+${AppConstants.xpPerAiPartnerSession} XP earned',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: gold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          PressableCard(
            child: Row(
              children: [
                Expanded(
                  child: _SummaryStat(
                    label: 'Clarity',
                    value: '$clarity',
                    color: isDark ? AppColors.primaryLight : AppColors.primary,
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: 'Empathy',
                    value: '$empathy',
                    color: isDark
                        ? AppColors.secondaryLight
                        : AppColors.secondary,
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: 'Confidence',
                    value: '$confidence',
                    color: gold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(
            children: [
              OutlinedButton(
                onPressed: () => setState(() => _activeTopic = null),
                child: const Text('New topic'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Practice'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
