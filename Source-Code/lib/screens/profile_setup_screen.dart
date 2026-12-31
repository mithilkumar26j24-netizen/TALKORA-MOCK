import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/motion.dart';

class _GoalOption {
  const _GoalOption(this.label, this.subtitle, this.icon);

  final String label;
  final String subtitle;
  final IconData icon;
}

class _LevelOption {
  const _LevelOption(this.level, this.subtitle, this.icon);

  final LessonDifficulty level;
  final String subtitle;
  final IconData icon;
}

const List<_LevelOption> _kLevelOptions = [
  _LevelOption(
    LessonDifficulty.beginner,
    'Building comfort with everyday openings & flow',
    Icons.spa_outlined,
  ),
  _LevelOption(
    LessonDifficulty.intermediate,
    'Sharpening clarity, feedback & calm disagreements',
    Icons.trending_up_rounded,
  ),
  _LevelOption(
    LessonDifficulty.advanced,
    'Mastering storytelling, persuasion & executive presence',
    Icons.auto_awesome_outlined,
  ),
];

const List<String> _kInterestOptions = [
  'Small Talk',
  'Career & Interviews',
  'Leadership',
  'Public Speaking',
  'Teamwork',
  'Networking',
  'Active Listening',
  'Conflict & Empathy',
  'Storytelling',
  'Everyday Confidence',
];

const List<_GoalOption> _kGoalOptions = [
  _GoalOption(
    'Speak more clearly and concisely',
    'Get your point across without filler or rambling',
    Icons.record_voice_over_outlined,
  ),
  _GoalOption(
    'Start conversations with confidence',
    'Break the ice naturally in social & work settings',
    Icons.waving_hand_outlined,
  ),
  _GoalOption(
    'Give and receive calm feedback',
    'Share helpful input while keeping trust strong',
    Icons.rate_review_outlined,
  ),
  _GoalOption(
    'Listen actively and build rapport',
    'Help others feel genuinely heard and understood',
    Icons.hearing_outlined,
  ),
  _GoalOption(
    'Handle disagreements calmly',
    'Hold your view respectfully without friction',
    Icons.balance_outlined,
  ),
  _GoalOption(
    'Excel in interviews & pitches',
    'Structure sharp stories under pressure',
    Icons.present_to_all_outlined,
  ),
];

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({
    super.key,
    required this.controller,
    this.isEditing = false,
  });

  final TalkoraController controller;
  final bool isEditing;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late LessonDifficulty _selectedLevel;
  late final Set<String> _selectedInterests;
  late final Set<String> _selectedGoals;

  String? _validationError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final progress = widget.controller.progress;
    final initialName = progress.learnerName == 'Learner' && !widget.isEditing
        ? ''
        : progress.learnerName;
    _nameCtrl = TextEditingController(text: initialName);
    _selectedLevel = progress.learningLevel;
    _selectedInterests = Set<String>.from(progress.interests);
    _selectedGoals = Set<String>.from(progress.communicationGoals);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  String get _avatarInitial {
    final trimmed = _nameCtrl.text.trim();
    if (trimmed.isEmpty) return 'T';
    return trimmed[0].toUpperCase();
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    setState(() => _validationError = null);

    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_selectedInterests.isEmpty) {
      setState(() => _validationError = 'Choose at least one interest topic.');
      return;
    }
    if (_selectedGoals.isEmpty) {
      setState(
        () => _validationError = 'Choose at least one communication goal.',
      );
      return;
    }

    setState(() => _saving = true);
    await widget.controller.saveProfile(
      name: _nameCtrl.text,
      learningLevel: _selectedLevel,
      interests: _selectedInterests.toList(),
      communicationGoals: _selectedGoals.toList(),
    );
    if (!mounted) return;
    if (widget.isEditing) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated'),
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit profile' : 'Profile setup'),
        automaticallyImplyLeading: widget.isEditing,
        actions: [
          if (!widget.isEditing)
            TextButton(
              onPressed: () => widget.controller.skipProfileSetup(),
              child: const Text('Skip'),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              // Intro Header
              FadeSlideIn(
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? const [Color(0xFF1A7A7A), Color(0xFF0C3E40)]
                              : const [AppColors.primary, AppColors.primaryDeep],
                        ),
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                      ),
                      child: Text(
                        _avatarInitial,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isEditing
                                ? 'Update your focus'
                                : 'Personalize Talkora',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'We tailor recommended lessons and practice to match your pace.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Name Input
              FadeSlideIn(
                delay: const Duration(milliseconds: 50),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel(
                      number: '1',
                      title: 'What should we call you?',
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Your name',
                        hintText: 'e.g. Aarav or Maya',
                        prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                      ),
                      validator: (value) {
                        final cleaned = value?.trim() ?? '';
                        if (cleaned.isEmpty) {
                          return 'Please enter your name.';
                        }
                        if (cleaned.length < 2) {
                          return 'Name should be at least 2 characters.';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Learning Level
              FadeSlideIn(
                delay: const Duration(milliseconds: 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionLabel(
                      number: '2',
                      title: 'Choose your learning level',
                    ),
                    const SizedBox(height: 10),
                    ..._kLevelOptions.map((option) {
                      final selected = _selectedLevel == option.level;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          onTap: () =>
                              setState(() => _selectedLevel = option.level),
                          child: AnimatedContainer(
                            duration: AppDurations.fast,
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: selected
                                  ? colors.primary
                                      .withValues(alpha: isDark ? 0.16 : 0.08)
                                  : colors.surface,
                              borderRadius: BorderRadius.circular(AppRadii.lg),
                              border: Border.all(
                                color: selected
                                    ? colors.primary
                                    : colors.outlineVariant,
                                width: selected ? 1.5 : 1,
                              ),
                              boxShadow: selected
                                  ? const []
                                  : AppShadows.soft(theme.brightness),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? colors.primary
                                        : colors.surfaceContainerHighest,
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.sm + 2),
                                  ),
                                  child: Icon(
                                    option.icon,
                                    size: 20,
                                    color: selected
                                        ? colors.onPrimary
                                        : colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        option.level.label,
                                        style:
                                            theme.textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        option.subtitle,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  selected
                                      ? Icons.check_circle_rounded
                                      : Icons.circle_outlined,
                                  size: 21,
                                  color: selected
                                      ? colors.primary
                                      : colors.outline,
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
              const SizedBox(height: 16),

              // Interests
              FadeSlideIn(
                delay: const Duration(milliseconds: 150),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel(
                      number: '3',
                      title: 'Pick your interests',
                      helper: '${_selectedInterests.length} selected',
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _kInterestOptions.map((interest) {
                        final selected = _selectedInterests.contains(interest);
                        return FilterChip(
                          label: Text(interest),
                          selected: selected,
                          onSelected: (value) {
                            setState(() {
                              _validationError = null;
                              if (value) {
                                _selectedInterests.add(interest);
                              } else {
                                _selectedInterests.remove(interest);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Communication Goals
              FadeSlideIn(
                delay: const Duration(milliseconds: 200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel(
                      number: '4',
                      title: 'Set your communication goals',
                      helper: '${_selectedGoals.length} selected',
                    ),
                    const SizedBox(height: 10),
                    ..._kGoalOptions.map((goal) {
                      final selected = _selectedGoals.contains(goal.label);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          onTap: () {
                            setState(() {
                              _validationError = null;
                              if (selected) {
                                _selectedGoals.remove(goal.label);
                              } else {
                                _selectedGoals.add(goal.label);
                              }
                            });
                          },
                          child: AnimatedContainer(
                            duration: AppDurations.fast,
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? colors.primary
                                      .withValues(alpha: isDark ? 0.14 : 0.07)
                                  : colors.surface,
                              borderRadius: BorderRadius.circular(AppRadii.lg),
                              border: Border.all(
                                color: selected
                                    ? colors.primary
                                    : colors.outlineVariant,
                                width: selected ? 1.4 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  goal.icon,
                                  size: 20,
                                  color: selected
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        goal.label,
                                        style:
                                            theme.textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        goal.subtitle,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  selected
                                      ? Icons.check_box_rounded
                                      : Icons.check_box_outline_blank_rounded,
                                  size: 21,
                                  color: selected
                                      ? colors.primary
                                      : colors.outline,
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

              if (_validationError != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.danger
                        .withValues(alpha: isDark ? 0.16 : 0.08),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: AppColors.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _validationError!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: _saving ? null : _saveProfile,
              iconAlignment: IconAlignment.end,
              icon: _saving
                  ? const SizedBox.shrink()
                  : Icon(
                      widget.isEditing
                          ? Icons.check_rounded
                          : Icons.arrow_forward_rounded,
                      size: 19,
                    ),
              label: Text(
                widget.isEditing ? 'Save profile' : 'Continue to Talkora',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.number,
    required this.title,
    this.helper,
  });

  final String number;
  final String title;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: colors.primary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (helper != null)
          Text(
            helper!,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}
