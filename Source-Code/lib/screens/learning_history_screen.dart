import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/learning_history.dart';
import '../models/lesson.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';

class LearningHistoryScreen extends StatefulWidget {
  const LearningHistoryScreen({
    super.key,
    required this.controller,
    this.initialTab = 0,
  });

  final TalkoraController controller;
  final int initialTab;

  @override
  State<LearningHistoryScreen> createState() => _LearningHistoryScreenState();
}

class _LearningHistoryScreenState extends State<LearningHistoryScreen> {
  final TextEditingController _noteSearchController = TextEditingController();
  late int _tabIndex;
  HistoryEntryType? _typeFilter;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab;
  }

  @override
  void dispose() {
    _noteSearchController.dispose();
    super.dispose();
  }

  Future<void> _copyNote(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied note to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _showNoteEditor({ConversationNote? existing}) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final contentCtrl = TextEditingController(text: existing?.content ?? '');
    LessonCategory selectedCategory = LessonCategory.values.firstWhere(
      (cat) => cat.label == existing?.category,
      orElse: () => LessonCategory.dailyLife,
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              title: Text(
                existing == null
                    ? 'New conversation note'
                    : 'Edit conversation note',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'e.g. Interview reflection',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<LessonCategory>(
                      initialValue: selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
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
                          setState(() => selectedCategory = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: contentCtrl,
                      minLines: 3,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Notes & takeaways',
                        hintText:
                            'Write phrases that worked, feedback received, or reminders for next time...',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty &&
                        contentCtrl.text.trim().isEmpty) {
                      return;
                    }
                    if (existing == null) {
                      await widget.controller.addConversationNote(
                        title: titleCtrl.text,
                        content: contentCtrl.text,
                        category: selectedCategory.label,
                      );
                    } else {
                      await widget.controller.updateConversationNote(
                        id: existing.id,
                        title: titleCtrl.text,
                        content: contentCtrl.text,
                        category: selectedCategory.label,
                      );
                    }
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: Text(existing == null ? 'Save note' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    contentCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Learning History & Notes'),
          ),
          floatingActionButton: _tabIndex == 1
              ? FloatingActionButton.extended(
                  onPressed: () => _showNoteEditor(),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add note'),
                )
              : null,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    segments: [
                      ButtonSegment(
                        value: 0,
                        icon: const Icon(Icons.history_rounded, size: 17),
                        label: Text(
                          'History (${widget.controller.learningHistory.length})',
                        ),
                      ),
                      ButtonSegment(
                        value: 1,
                        icon: const Icon(Icons.sticky_note_2_outlined, size: 17),
                        label: Text(
                          'Notes (${widget.controller.sortedConversationNotes.length})',
                        ),
                      ),
                    ],
                    selected: {_tabIndex},
                    onSelectionChanged: (selection) =>
                        setState(() => _tabIndex = selection.first),
                  ),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppDurations.normal,
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: _tabIndex == 0
                      ? _buildHistoryTab(context, colors)
                      : _buildNotesTab(context, colors),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistoryTab(BuildContext context, ColorScheme colors) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final allHistory = widget.controller.learningHistory;
    final filtered = _typeFilter == null
        ? allHistory
        : allHistory.where((item) => item.type == _typeFilter).toList();

    return Column(
      key: const ValueKey('history_tab'),
      children: [
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 6),
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _typeFilter == null,
                onSelected: (_) => setState(() => _typeFilter = null),
              ),
              const SizedBox(width: 8),
              ...HistoryEntryType.values.map(
                (type) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type.label),
                    selected: _typeFilter == type,
                    onSelected: (_) => setState(() {
                      _typeFilter = _typeFilter == type ? null : type;
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: EmptyState(
                      icon: Icons.history_toggle_off_rounded,
                      title: allHistory.isEmpty
                          ? 'No learning history yet'
                          : 'No matching entries',
                      message: allHistory.isEmpty
                          ? 'Completed lessons, practice sessions, drills, and speaking challenges will automatically appear here.'
                          : 'Try clearing the filter to view all saved learning history.',
                      actionLabel:
                          _typeFilter != null ? 'Show all' : null,
                      onAction: _typeFilter != null
                          ? () => setState(() => _typeFilter = null)
                          : null,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    return FadeSlideIn(
                      delay: Duration(milliseconds: (index * 25).clamp(0, 150)),
                      child: PressableCard(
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
                                color: item.type.color.withValues(
                                  alpha: isDark ? 0.22 : 0.12,
                                ),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.sm + 2),
                              ),
                              child: Icon(
                                item.type.icon,
                                size: 19,
                                color: item.type.color,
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
                                        item.type.label.toUpperCase(),
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: item.type.color,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 9.5,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '· ${Formatters.relativeDate(item.completedAt)}',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    item.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '+${item.xpEarned} XP',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: isDark
                                        ? AppColors.accentGoldLight
                                        : AppColors.accentGold,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => widget.controller
                                      .removeHistoryItem(item.id),
                                  tooltip: 'Remove entry',
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  visualDensity: VisualDensity.compact,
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

  Widget _buildNotesTab(BuildContext context, ColorScheme colors) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final query = _noteSearchController.text.trim().toLowerCase();
    final allNotes = widget.controller.sortedConversationNotes;
    final notes = query.isEmpty
        ? allNotes
        : allNotes.where((note) {
            final haystack =
                '${note.title} ${note.content} ${note.category}'.toLowerCase();
            return haystack.contains(query);
          }).toList();

    return Column(
      key: const ValueKey('notes_tab'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
          child: TextField(
            controller: _noteSearchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search conversation notes...',
              isDense: true,
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
              suffixIcon: _noteSearchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _noteSearchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
            ),
          ),
        ),
        Expanded(
          child: notes.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: EmptyState(
                      icon: Icons.sticky_note_2_outlined,
                      title: allNotes.isEmpty
                          ? 'No conversation notes yet'
                          : 'No matching notes',
                      message: allNotes.isEmpty
                          ? 'Save reflections, memorable takeaways, and useful phrases from real conversations.'
                          : 'Try a different keyword to find your saved note.',
                      actionLabel: allNotes.isEmpty
                          ? 'Add your first note'
                          : 'Clear search',
                      onAction: allNotes.isEmpty
                          ? () => _showNoteEditor()
                          : () {
                              _noteSearchController.clear();
                              setState(() {});
                            },
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 96),
                  itemCount: notes.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return FadeSlideIn(
                      delay: Duration(milliseconds: (index * 30).clamp(0, 150)),
                      child: PressableCard(
                        onTap: () => _showNoteEditor(existing: note),
                        borderColor: note.isPinned
                            ? colors.primary.withValues(alpha: 0.4)
                            : null,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.primary.withValues(
                                      alpha: isDark ? 0.2 : 0.1,
                                    ),
                                    borderRadius: AppRadii.pillRadius,
                                  ),
                                  child: Text(
                                    note.category,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  Formatters.relativeDate(note.updatedAt),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  onPressed: () => widget.controller
                                      .togglePinConversationNote(note.id),
                                  tooltip: note.isPinned
                                      ? 'Unpin note'
                                      : 'Pin note',
                                  icon: Icon(
                                    note.isPinned
                                        ? Icons.push_pin_rounded
                                        : Icons.push_pin_outlined,
                                    size: 18,
                                    color: note.isPinned
                                        ? colors.primary
                                        : colors.onSurfaceVariant,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                                IconButton(
                                  onPressed: () => _copyNote(
                                    note.content.isEmpty
                                        ? note.title
                                        : '${note.title}\n${note.content}',
                                  ),
                                  tooltip: 'Copy note',
                                  icon: Icon(
                                    Icons.copy_outlined,
                                    size: 17,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                                IconButton(
                                  onPressed: () => widget.controller
                                      .removeConversationNote(note.id),
                                  tooltip: 'Delete note',
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              note.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (note.content.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                note.content,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.44,
                                ),
                              ),
                            ],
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
