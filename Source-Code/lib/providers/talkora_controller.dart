import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../data/ai_partner_topics_data.dart';
import '../data/challenges_data.dart';
import '../data/daily_topics_data.dart';
import '../data/example_conversations_data.dart';
import '../data/guided_practice_data.dart';
import '../data/lessons_data.dart';
import '../data/qa_activities_data.dart';
import '../data/scenarios_data.dart';
import '../models/achievement.dart';
import '../models/ai_partner.dart';
import '../models/auth_user.dart';
import '../models/challenge.dart';
import '../models/daily_topic.dart';
import '../models/guided_practice.dart';
import '../models/learning_history.dart';
import '../models/lesson.dart';
import '../models/progress.dart';
import '../models/qa_activity.dart';
import '../models/reminder.dart';
import '../models/scenario.dart';
import '../models/search_result.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../utils/formatters.dart';

class TalkoraController extends ChangeNotifier {
  TalkoraController({
    StorageService? storageService,
    AuthService? authService,
  })  : _storage = storageService ?? StorageService(),
        _auth = authService ?? AuthService();

  final StorageService _storage;
  final AuthService _auth;

  TalkoraProgress _progress = const TalkoraProgress();
  AuthUser? _currentUser;
  bool _loaded = false;

  TalkoraProgress get progress => _progress;
  AuthUser? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;
  bool get isLoaded => _loaded;
  List<Lesson> get lessons => kLessons;
  List<RoleplayScenario> get scenarios => kScenarios;
  List<DrillItem> get drills => kDrills;
  List<GuidedConversation> get guidedConversations => kGuidedConversations;
  List<QaQuestion> get qaQuestions => kQaQuestions;
  List<AiPartnerTopic> get aiPartnerTopics => kAiPartnerTopics;
  List<SpeakingChallenge> get dailyChallenges => kDailyChallenges;
  List<SpeakingChallenge> get weeklyChallenges => kWeeklyChallenges;
  SpeakingChallenge get todayChallenge =>
      getDailyChallengeForDate(DateTime.now());
  List<DailyConversationTopic> get dailyTopics => kDailyTopics;

  ExampleConversation? exampleConversationForLesson(String lessonId) =>
      kExampleConversations[lessonId];

  DailyConversationTopic dailyTopicForDate(DateTime date) =>
      getDailyTopicForDate(date);

  DailyConversationTopic get todayDailyTopic =>
      getDailyTopicForDate(DateTime.now());

  DailyTopicCompletion? dailyTopicCompletionForDate(DateTime date) {
    final key = Formatters.dateKey(date);
    for (final entry in _progress.dailyTopicHistory) {
      if (entry.dateKey == key) return entry;
    }
    return null;
  }

  bool isDailyTopicCompletedForDate(DateTime date) =>
      dailyTopicCompletionForDate(date) != null;

  bool get isTodayDailyTopicCompleted =>
      isDailyTopicCompletedForDate(DateTime.now());

  int get completedDailyTopicsCount => _progress.dailyTopicHistory.length;

  List<({DateTime date, DailyConversationTopic topic, DailyTopicCompletion? completion})>
      recentDailyTopics({int days = 6, DateTime? referenceDate}) {
    final base = referenceDate ?? DateTime.now();
    final today = DateTime(base.year, base.month, base.day);
    return List.generate(days, (index) {
      final date = DateTime(today.year, today.month, today.day - (index + 1));
      return (
        date: date,
        topic: getDailyTopicForDate(date),
        completion: dailyTopicCompletionForDate(date),
      );
    });
  }

  int get dailyActivitiesToday {
    final todayKey = Formatters.dateKey(DateTime.now());
    if (_progress.dailyActivityDateKey != todayKey) return 0;
    return _progress.dailyActivitiesCompleted;
  }

  double get dailyGoalRatio {
    if (_progress.dailyGoal <= 0) return 0;
    return (dailyActivitiesToday / _progress.dailyGoal).clamp(0.0, 1.0);
  }

  int get completedLessonsCount => _progress.completedLessonIds.length;
  int get completedDrillsCount => _progress.completedDrillIds.length;
  int get completedGuidedCount => _progress.completedGuidedIds.length;
  int get completedQaCount => _progress.qaHistory.length;
  int get completedChallengesTotalCount =>
      _progress.challengeRecords.where((record) => record.isCompleted).length;
  int get completedActivitiesCount =>
      completedDrillsCount +
      completedGuidedCount +
      completedQaCount +
      completedDailyTopicsCount +
      completedChallengesTotalCount;
  int get practiceSessionsCount => _progress.sessionHistory.length;

  List<LearningAchievement> get learningAchievements => [
        // Lessons
        LearningAchievement(
          id: 'first_lesson',
          title: 'First Lesson',
          description: 'Complete 1 structured lesson',
          category: AchievementCategory.lessons,
          tier: AchievementTier.bronze,
          icon: Icons.menu_book_outlined,
          color: LessonCategory.dailyLife.color,
          current: completedLessonsCount,
          target: 1,
        ),
        LearningAchievement(
          id: 'quick_learner',
          title: 'Quick Learner',
          description: 'Complete 5 lessons',
          category: AchievementCategory.lessons,
          tier: AchievementTier.silver,
          icon: Icons.school_outlined,
          color: LessonCategory.education.color,
          current: completedLessonsCount,
          target: 5,
        ),
        LearningAchievement(
          id: 'dedicated_student',
          title: 'Dedicated Student',
          description: 'Complete 12 lessons',
          category: AchievementCategory.lessons,
          tier: AchievementTier.silver,
          icon: Icons.auto_stories_outlined,
          color: LessonCategory.workplace.color,
          current: completedLessonsCount,
          target: 12,
        ),
        LearningAchievement(
          id: 'curriculum_master',
          title: 'Curriculum Master',
          description: 'Complete all ${kLessons.length} lessons',
          category: AchievementCategory.lessons,
          tier: AchievementTier.gold,
          icon: Icons.workspace_premium_outlined,
          color: AchievementTier.gold.color,
          current: completedLessonsCount,
          target: kLessons.length,
        ),

        // Streaks
        LearningAchievement(
          id: 'streak_3',
          title: 'Streak Starter',
          description: 'Maintain a 3-day learning streak',
          category: AchievementCategory.streaks,
          tier: AchievementTier.bronze,
          icon: Icons.local_fire_department_outlined,
          color: LessonCategory.speaking.color,
          current: _progress.streakDays,
          target: 3,
        ),
        LearningAchievement(
          id: 'streak_7',
          title: 'Weekly Rhythm',
          description: 'Maintain a 7-day learning streak',
          category: AchievementCategory.streaks,
          tier: AchievementTier.silver,
          icon: Icons.whatshot_outlined,
          color: LessonCategory.social.color,
          current: _progress.streakDays,
          target: 7,
        ),
        LearningAchievement(
          id: 'streak_14',
          title: 'Two-Week Habit',
          description: 'Maintain a 14-day learning streak',
          category: AchievementCategory.streaks,
          tier: AchievementTier.gold,
          icon: Icons.emoji_events_outlined,
          color: AchievementTier.gold.color,
          current: _progress.streakDays,
          target: 14,
        ),

        // Challenges
        LearningAchievement(
          id: 'challenge_taker',
          title: 'Challenge Taker',
          description: 'Finish 1 conversation challenge',
          category: AchievementCategory.challenges,
          tier: AchievementTier.bronze,
          icon: Icons.flag_outlined,
          color: LessonCategory.social.color,
          current: completedChallengesTotalCount,
          target: 1,
        ),
        LearningAchievement(
          id: 'challenge_builder',
          title: 'Challenge Builder',
          description: 'Finish 3 conversation challenges',
          category: AchievementCategory.challenges,
          tier: AchievementTier.silver,
          icon: Icons.military_tech_outlined,
          color: LessonCategory.interviews.color,
          current: completedChallengesTotalCount,
          target: 3,
        ),
        LearningAchievement(
          id: 'challenge_champion',
          title: 'Challenge Champion',
          description: 'Finish 7 conversation challenges',
          category: AchievementCategory.challenges,
          tier: AchievementTier.gold,
          icon: Icons.stars_rounded,
          color: AchievementTier.gold.color,
          current: completedChallengesTotalCount,
          target: 7,
        ),

        // Practice & Fluency
        LearningAchievement(
          id: 'first_session',
          title: 'First Practice',
          description: 'Finish 1 roleplay or AI session',
          category: AchievementCategory.practice,
          tier: AchievementTier.bronze,
          icon: Icons.forum_outlined,
          color: LessonCategory.workplace.color,
          current: practiceSessionsCount,
          target: 1,
        ),
        LearningAchievement(
          id: 'conversation_pro',
          title: 'Conversation Pro',
          description: 'Finish 5 roleplay or AI sessions',
          category: AchievementCategory.practice,
          tier: AchievementTier.gold,
          icon: Icons.record_voice_over_outlined,
          color: AchievementTier.gold.color,
          current: practiceSessionsCount,
          target: 5,
        ),
        LearningAchievement(
          id: 'activity_explorer',
          title: 'Activity Explorer',
          description: 'Finish 5 activities or topics',
          category: AchievementCategory.practice,
          tier: AchievementTier.silver,
          icon: Icons.bolt_outlined,
          color: LessonCategory.interviews.color,
          current: completedActivitiesCount,
          target: 5,
        ),
        LearningAchievement(
          id: 'phrase_collector',
          title: 'Phrase Collector',
          description: 'Save 5 useful phrases',
          category: AchievementCategory.practice,
          tier: AchievementTier.bronze,
          icon: Icons.bookmark_border_rounded,
          color: LessonCategory.social.color,
          current: _progress.savedPhrases.length,
          target: 5,
        ),
      ];

  List<LearningAchievement> achievementsInCategory(
    AchievementCategory category,
  ) =>
      learningAchievements
          .where((item) => item.category == category)
          .toList();

  int get unlockedAchievementsCount =>
      learningAchievements.where((item) => item.isUnlocked).length;

  bool isGuidedCompleted(String id) =>
      _progress.completedGuidedIds.contains(id);

  QaAttemptRecord? qaAttemptForQuestion(String questionId) {
    for (final entry in _progress.qaHistory) {
      if (entry.questionId == questionId) return entry;
    }
    return null;
  }

  bool isQaCompleted(String questionId) =>
      qaAttemptForQuestion(questionId) != null;

  double get averageQaScore {
    if (_progress.qaHistory.isEmpty) return 0;
    final total = _progress.qaHistory.fold<int>(
      0,
      (sum, entry) => sum + entry.overallScore,
    );
    return total / _progress.qaHistory.length;
  }

  String _periodKeyForChallenge(SpeakingChallenge challenge, DateTime date) {
    return challenge.cadence == ChallengeCadence.daily
        ? dailyChallengePeriodKey(date)
        : weeklyChallengePeriodKey(date);
  }

  ChallengeProgressRecord? challengeRecordFor(
    SpeakingChallenge challenge, {
    DateTime? now,
  }) {
    final key = _periodKeyForChallenge(challenge, now ?? DateTime.now());
    for (final entry in _progress.challengeRecords) {
      if (entry.challengeId == challenge.id && entry.periodKey == key) {
        return entry;
      }
    }
    return null;
  }

  int challengeProgressCount(SpeakingChallenge challenge, {DateTime? now}) {
    final record = challengeRecordFor(challenge, now: now);
    return (record?.currentCount ?? 0).clamp(0, challenge.targetCount);
  }

  bool isChallengeCompleted(SpeakingChallenge challenge, {DateTime? now}) =>
      challengeRecordFor(challenge, now: now)?.isCompleted ?? false;

  int get completedChallengesThisWeekCount => kWeeklyChallenges
      .where((challenge) => isChallengeCompleted(challenge))
      .length;

  List<Lesson> get recommendedLessons {
    final interestTokens = _progress.interests
        .map((e) => e.toLowerCase())
        .toList();
    final goalTokens = _progress.communicationGoals
        .map((e) => e.toLowerCase())
        .toList();

    final scored = kLessons.map((lesson) {
      var score = 0;
      final completed = _progress.completedLessonIds.contains(lesson.id);
      if (!completed) score += 20;
      if (lesson.difficulty == _progress.learningLevel) score += 12;

      final haystack =
          '${lesson.title} ${lesson.subtitle} ${lesson.summary} ${lesson.category.label}'
              .toLowerCase();
      for (final token in interestTokens) {
        final key = token.split('&').first.trim();
        if (key.isNotEmpty && haystack.contains(key)) {
          score += 10;
        }
      }
      for (final goal in goalTokens) {
        if (goal.contains('feedback') && haystack.contains('feedback')) {
          score += 8;
        }
        if (goal.contains('disagree') && haystack.contains('disagree')) {
          score += 8;
        }
        if (goal.contains('listen') && haystack.contains('listen')) {
          score += 8;
        }
        if (goal.contains('clearly') && haystack.contains('clear')) {
          score += 8;
        }
        if (goal.contains('start') && haystack.contains('small talk')) {
          score += 8;
        }
        if (goal.contains('interview') &&
            (haystack.contains('stor') || haystack.contains('idea'))) {
          score += 8;
        }
      }
      return (lesson: lesson, score: score);
    }).toList();

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.take(4).map((entry) => entry.lesson).toList();
  }

  List<RoleplayScenario> get recommendedScenarios {
    final interestTokens = _progress.interests
        .map((e) => e.toLowerCase())
        .toList();

    final scored = kScenarios.map((scenario) {
      var score = 0;
      final attempted = _progress.sessionHistory
          .any((s) => s.scenarioId == scenario.id);
      if (!attempted) score += 15;
      if (scenario.difficulty == _progress.learningLevel) score += 10;

      final haystack =
          '${scenario.title} ${scenario.subtitle} ${scenario.category.label}'
              .toLowerCase();
      for (final token in interestTokens) {
        final key = token.split('&').first.trim();
        if (key.isNotEmpty && haystack.contains(key)) {
          score += 10;
        }
      }
      return (scenario: scenario, score: score);
    }).toList();

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.take(3).map((entry) => entry.scenario).toList();
  }

  double get overallLearningProgress {
    final totalUnits = kLessons.length +
        kDrills.length +
        kScenarios.length +
        kGuidedConversations.length +
        kQaQuestions.length;
    if (totalUnits == 0) return 0;
    final uniqueScenarioIds = _progress.sessionHistory
        .map((e) => e.scenarioId)
        .where((id) => kScenarios.any((s) => s.id == id))
        .toSet()
        .length;
    final doneUnits = _progress.completedLessonIds.length +
        _progress.completedDrillIds.length +
        uniqueScenarioIds +
        _progress.completedGuidedIds.length +
        _progress.qaHistory.length;
    return (doneUnits / totalUnits).clamp(0.0, 1.0);
  }

  Lesson? get nextRecommendedLesson {
    final ranked = recommendedLessons;
    for (final lesson in ranked) {
      if (!_progress.completedLessonIds.contains(lesson.id)) {
        return lesson;
      }
    }
    return ranked.isNotEmpty
        ? ranked.first
        : (kLessons.isNotEmpty ? kLessons.first : null);
  }

  bool isLessonCompleted(String lessonId) =>
      _progress.completedLessonIds.contains(lessonId);

  bool isLessonBookmarked(String lessonId) =>
      _progress.bookmarkedLessonIds.contains(lessonId);

  bool isDrillCompleted(String drillId) =>
      _progress.completedDrillIds.contains(drillId);

  bool isPhraseSaved(String phraseText) {
    final normalized = phraseText.trim().toLowerCase();
    return _progress.savedPhrases
        .any((p) => p.phrase.trim().toLowerCase() == normalized);
  }

  double categoryMastery(LessonCategory category) {
    final catLessons = lessonsInCategory(category);
    final catDrills = drillsInCategory(category);
    final total = catLessons.length + catDrills.length + 1;
    final doneLessons = catLessons
        .where((lesson) => _progress.completedLessonIds.contains(lesson.id))
        .length;
    final doneDrills = catDrills
        .where((drill) => _progress.completedDrillIds.contains(drill.id))
        .length;
    final catSessions = _progress.sessionHistory
        .where((s) => s.categoryLabel == category.label)
        .length;
    final raw = (doneLessons + doneDrills + (catSessions * 0.5)) / total;
    return raw.clamp(0.0, 1.0);
  }

  List<Lesson> lessonsInCategory(LessonCategory category) =>
      kLessons.where((lesson) => lesson.category == category).toList();

  List<RoleplayScenario> scenariosInCategory(LessonCategory category) =>
      kScenarios.where((scenario) => scenario.category == category).toList();

  List<DrillItem> drillsInCategory(LessonCategory category) =>
      kDrills.where((drill) => drill.category == category).toList();

  List<DailyConversationTopic> dailyTopicsInCategory(LessonCategory category) =>
      kDailyTopics.where((topic) => topic.category == category).toList();

  List<Lesson> lessonsInTrack(LearningTrack track) {
    final items = kLessons.where((lesson) => lesson.track == track).toList();
    items.sort(
      (a, b) => a.difficulty.index.compareTo(b.difficulty.index),
    );
    return items;
  }

  List<Lesson> get beginnerLessons => kLessons
      .where((lesson) => lesson.difficulty == LessonDifficulty.beginner)
      .toList();

  List<Lesson> get beginnerEssentials {
    const ids = [
      'beginner_greetings',
      'beginner_self_intro',
      'beginner_asking_questions',
      'beginner_everyday_conversation',
    ];
    final items = <Lesson>[];
    for (final id in ids) {
      for (final lesson in kLessons) {
        if (lesson.id == id) {
          items.add(lesson);
          break;
        }
      }
    }
    return items;
  }

  List<Lesson> get intermediateLessons => kLessons
      .where((lesson) => lesson.difficulty == LessonDifficulty.intermediate)
      .toList();

  List<Lesson> get intermediateEssentials {
    const ids = [
      'intermediate_expressing_opinions',
      'intermediate_maintaining_conversations',
      'intermediate_storytelling',
      'intermediate_discussing_topics',
    ];
    final items = <Lesson>[];
    for (final id in ids) {
      for (final lesson in kLessons) {
        if (lesson.id == id) {
          items.add(lesson);
          break;
        }
      }
    }
    return items;
  }

  List<Lesson> get advancedLessons => kLessons
      .where((lesson) => lesson.difficulty == LessonDifficulty.advanced)
      .toList();

  List<Lesson> get advancedEssentials {
    const ids = [
      'advanced_professional_communication',
      'advanced_presentations',
      'advanced_debates',
      'advanced_group_discussions',
    ];
    final items = <Lesson>[];
    for (final id in ids) {
      for (final lesson in kLessons) {
        if (lesson.id == id) {
          items.add(lesson);
          break;
        }
      }
    }
    return items;
  }

  int completedLessonsInTrack(LearningTrack track) => lessonsInTrack(track)
      .where((lesson) => _progress.completedLessonIds.contains(lesson.id))
      .length;

  double trackProgress(LearningTrack track) {
    final items = lessonsInTrack(track);
    if (items.isEmpty) return 0;
    return (completedLessonsInTrack(track) / items.length).clamp(0.0, 1.0);
  }

  Lesson? nextLessonInTrack(LearningTrack track) {
    final items = lessonsInTrack(track);
    for (final lesson in items) {
      if (!_progress.completedLessonIds.contains(lesson.id)) {
        return lesson;
      }
    }
    return items.isNotEmpty ? items.first : null;
  }

  DateTime dateForDailyTopic(
    DailyConversationTopic topic, {
    DateTime? referenceDate,
  }) {
    final base = referenceDate ?? DateTime.now();
    final today = DateTime(base.year, base.month, base.day);
    for (var offset = 0; offset < kDailyTopics.length; offset++) {
      final candidate = DateTime(today.year, today.month, today.day - offset);
      if (getDailyTopicForDate(candidate).id == topic.id) {
        return candidate;
      }
    }
    return today;
  }

  TalkoraSearchResults searchContent(
    String rawQuery, {
    LessonCategory? category,
  }) {
    final tokens = rawQuery
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();

    bool matchesAll(String haystack) {
      if (tokens.isEmpty) return true;
      return tokens.every(haystack.contains);
    }

    int scoreItem(String title, String haystack) {
      if (tokens.isEmpty) return 0;
      final lowerTitle = title.toLowerCase();
      var score = 0;
      for (final token in tokens) {
        if (lowerTitle.contains(token)) {
          score += 10;
        } else if (haystack.contains(token)) {
          score += 2;
        }
      }
      return score;
    }

    final matchedLessons = <({Lesson item, int score})>[];
    for (final lesson in kLessons) {
      if (category != null && lesson.category != category) continue;
      final stepText = lesson.steps
          .map((s) => '${s.title} ${s.takeaway} ${s.keyPhrases.join(' ')}')
          .join(' ');
      final haystack =
          '${lesson.title} ${lesson.subtitle} ${lesson.summary} ${lesson.category.label} ${lesson.track.label} ${lesson.difficulty.label} $stepText'
              .toLowerCase();
      if (matchesAll(haystack)) {
        matchedLessons.add((item: lesson, score: scoreItem(lesson.title, haystack)));
      }
    }
    matchedLessons.sort((a, b) => b.score.compareTo(a.score));

    final matchedTopics = <({DailyConversationTopic item, int score})>[];
    for (final topic in kDailyTopics) {
      if (category != null && topic.category != category) continue;
      final haystack =
          '${topic.title} ${topic.question} ${topic.context} ${topic.category.label} ${topic.difficulty.label} ${topic.coachingTip} ${topic.followUpPrompts.join(' ')} ${topic.usefulPhrases.join(' ')}'
              .toLowerCase();
      if (matchesAll(haystack)) {
        matchedTopics.add((item: topic, score: scoreItem(topic.title, haystack)));
      }
    }
    matchedTopics.sort((a, b) => b.score.compareTo(a.score));

    final matchedScenarios = <({RoleplayScenario item, int score})>[];
    for (final scenario in kScenarios) {
      if (category != null && scenario.category != category) continue;
      final haystack =
          '${scenario.title} ${scenario.subtitle} ${scenario.setting} ${scenario.objective} ${scenario.partnerName} ${scenario.partnerRole} ${scenario.category.label} ${scenario.difficulty.label}'
              .toLowerCase();
      if (matchesAll(haystack)) {
        matchedScenarios.add(
          (item: scenario, score: scoreItem(scenario.title, haystack)),
        );
      }
    }
    matchedScenarios.sort((a, b) => b.score.compareTo(a.score));

    return TalkoraSearchResults(
      lessons: matchedLessons.map((e) => e.item).toList(),
      dailyTopics: matchedTopics.map((e) => e.item).toList(),
      scenarios: matchedScenarios.map((e) => e.item).toList(),
    );
  }

  Future<void> load() async {
    _progress = await _storage.loadProgress();
    _currentUser = await _auth.loadSession();
    _loaded = true;
    notifyListeners();
  }

  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await _auth.signUp(
      name: name,
      email: email,
      password: password,
    );
    if (result.success && result.user != null) {
      _currentUser = result.user;
      _progress = _progress.copyWith(
        learnerName: result.user!.name,
        hasSeenWelcome: true,
      );
      notifyListeners();
      await _storage.saveProgress(_progress);
    }
    return result;
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final result = await _auth.signIn(email: email, password: password);
    if (result.success && result.user != null) {
      _currentUser = result.user;
      _progress = _progress.copyWith(
        learnerName: result.user!.name,
        hasSeenWelcome: true,
      );
      notifyListeners();
      await _storage.saveProgress(_progress);
    }
    return result;
  }

  Future<AuthResult> signInWithGoogle({
    required String name,
    required String email,
  }) async {
    final result = await _auth.signInWithGoogle(name: name, email: email);
    if (result.success && result.user != null) {
      _currentUser = result.user;
      _progress = _progress.copyWith(
        learnerName: result.user!.name,
        hasSeenWelcome: true,
      );
      notifyListeners();
      await _storage.saveProgress(_progress);
    }
    return result;
  }

  Future<void> continueAsGuest() async {
    _currentUser = await _auth.continueAsGuest();
    _progress = _progress.copyWith(hasSeenWelcome: true);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<AuthResult> sendPasswordReset(String email) =>
      _auth.sendPasswordReset(email);

  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  }) =>
      _auth.resetPassword(email: email, newPassword: newPassword);

  Future<void> signOut() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _progress = _progress.copyWith(themeMode: mode);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> completeWelcome() async {
    if (_progress.hasSeenWelcome) return;
    _progress = _progress.copyWith(hasSeenWelcome: true);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> saveProfile({
    required String name,
    required LessonDifficulty learningLevel,
    required List<String> interests,
    required List<String> communicationGoals,
  }) async {
    final cleanedName = name.trim();
    _progress = _progress.copyWith(
      learnerName: cleanedName.isEmpty ? _progress.learnerName : cleanedName,
      learningLevel: learningLevel,
      interests: List<String>.from(interests),
      communicationGoals: List<String>.from(communicationGoals),
      hasCompletedProfileSetup: true,
    );
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> skipProfileSetup() async {
    _progress = _progress.copyWith(hasCompletedProfileSetup: true);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> reopenWelcome() async {
    _progress = _progress.copyWith(hasSeenWelcome: false);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> setDailyGoal(int goal) async {
    _progress = _progress.copyWith(dailyGoal: goal);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> setLearnerName(String name) async {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return;
    _progress = _progress.copyWith(learnerName: cleaned);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> toggleLessonBookmark(String lessonId) async {
    final updated = List<String>.from(_progress.bookmarkedLessonIds);
    if (updated.contains(lessonId)) {
      updated.remove(lessonId);
    } else {
      updated.add(lessonId);
    }
    _progress = _progress.copyWith(bookmarkedLessonIds: updated);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  List<LearningHistoryItem> get learningHistory => _progress.learningHistory;

  List<ConversationNote> get sortedConversationNotes {
    final notes = List<ConversationNote>.from(_progress.conversationNotes);
    notes.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return notes;
  }

  TalkoraProgress _appendHistory(
    TalkoraProgress base, {
    required HistoryEntryType type,
    required String title,
    required String subtitle,
    required int xpEarned,
    DateTime? completedAt,
  }) {
    final item = LearningHistoryItem(
      id: 'hist_${DateTime.now().microsecondsSinceEpoch}_${base.learningHistory.length}',
      type: type,
      title: title,
      subtitle: subtitle,
      xpEarned: xpEarned,
      completedAt: completedAt ?? DateTime.now(),
    );
    final updated = [item, ...base.learningHistory].take(100).toList();
    return base.copyWith(learningHistory: updated);
  }

  Future<bool> completeLesson(Lesson lesson) async {
    final alreadyCompleted = _progress.completedLessonIds.contains(lesson.id);
    final updatedLessons = List<String>.from(_progress.completedLessonIds);
    if (!alreadyCompleted) {
      updatedLessons.add(lesson.id);
    }
    final xpGain = alreadyCompleted ? 10 : lesson.xpReward;
    final withHistory = _appendHistory(
      _progress.copyWith(
        completedLessonIds: updatedLessons,
        xp: _progress.xp + xpGain,
      ),
      type: HistoryEntryType.lesson,
      title: lesson.title,
      subtitle: '${lesson.category.label} · ${lesson.difficulty.label}',
      xpEarned: xpGain,
    );
    _progress = _applyActivity(withHistory);
    notifyListeners();
    await _storage.saveProgress(_progress);
    return !alreadyCompleted;
  }

  Future<bool> completeDrill(DrillItem drill, {required bool correct}) async {
    final alreadyDone = _progress.completedDrillIds.contains(drill.id);
    final updatedDrills = List<String>.from(_progress.completedDrillIds);
    if (correct && !alreadyDone) {
      updatedDrills.add(drill.id);
    }
    final xpGain = correct
        ? (alreadyDone ? 5 : AppConstants.xpPerDrill)
        : 3;
    var next = _progress.copyWith(
      completedDrillIds: updatedDrills,
      xp: _progress.xp + xpGain,
    );
    if (correct) {
      next = _appendHistory(
        next,
        type: HistoryEntryType.activity,
        title: drill.type.label,
        subtitle: '${drill.category.label} · Quick drill',
        xpEarned: xpGain,
      );
    }
    _progress = _applyActivity(next);
    notifyListeners();
    await _storage.saveProgress(_progress);
    return correct && !alreadyDone;
  }

  Future<bool> completeGuidedConversation(
    GuidedConversation conversation,
  ) async {
    final alreadyDone = _progress.completedGuidedIds.contains(conversation.id);
    final updated = List<String>.from(_progress.completedGuidedIds);
    if (!alreadyDone) {
      updated.add(conversation.id);
    }
    final xpGain = alreadyDone ? 10 : conversation.xpReward;
    final withHistory = _appendHistory(
      _progress.copyWith(
        completedGuidedIds: updated,
        xp: _progress.xp + xpGain,
      ),
      type: HistoryEntryType.practice,
      title: conversation.title,
      subtitle: '${conversation.category.label} · Guided Q&A',
      xpEarned: xpGain,
    );
    _progress = _applyActivity(withHistory);
    notifyListeners();
    await _storage.saveProgress(_progress);
    return !alreadyDone;
  }

  Future<bool> submitQaAnswer({
    required QaQuestion question,
    required String answer,
    required int overallScore,
  }) async {
    final updated = List<QaAttemptRecord>.from(_progress.qaHistory);
    final existingIndex =
        updated.indexWhere((entry) => entry.questionId == question.id);
    final isFirstTime = existingIndex < 0;

    final record = QaAttemptRecord(
      questionId: question.id,
      answer: answer.trim(),
      overallScore: overallScore,
      answeredAt: DateTime.now(),
    );

    if (existingIndex >= 0) {
      updated[existingIndex] = record;
    } else {
      updated.insert(0, record);
    }

    final xpGain = isFirstTime ? AppConstants.xpPerQaAnswer : 5;
    var nextProgress = _progress.copyWith(
      qaHistory: updated,
      xp: _progress.xp + xpGain,
    );
    if (isFirstTime) {
      nextProgress = _appendHistory(
        nextProgress,
        type: HistoryEntryType.activity,
        title: question.focusSkill,
        subtitle: '${question.category.label} · Q&A score $overallScore',
        xpEarned: xpGain,
      );
      _progress = _applyActivity(nextProgress);
    } else {
      _progress = nextProgress;
    }

    notifyListeners();
    await _storage.saveProgress(_progress);
    return isFirstTime;
  }

  Future<void> recordAiPartnerSession({
    required AiPartnerTopic topic,
    required int turnsCompleted,
    required int clarityScore,
    required int empathyScore,
    required int confidenceScore,
  }) async {
    final overall = ((clarityScore + empathyScore + confidenceScore) / 3).round();
    final record = PracticeSessionRecord(
      id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
      scenarioId: topic.id,
      scenarioTitle: 'AI Partner: ${topic.title}',
      categoryLabel: topic.category.label,
      overallScore: overall,
      clarityScore: clarityScore,
      empathyScore: empathyScore,
      confidenceScore: confidenceScore,
      turnsCompleted: turnsCompleted,
      completedAt: DateTime.now(),
      usedCustomReplies: true,
    );
    final updatedHistory = [record, ..._progress.sessionHistory];
    final capped = updatedHistory.take(40).toList();
    final withHistory = _appendHistory(
      _progress.copyWith(
        sessionHistory: capped,
        xp: _progress.xp + AppConstants.xpPerAiPartnerSession,
      ),
      type: HistoryEntryType.practice,
      title: 'AI Partner: ${topic.title}',
      subtitle: '${topic.category.label} · Score $overall',
      xpEarned: AppConstants.xpPerAiPartnerSession,
    );
    _progress = _applyActivity(withHistory);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<bool> logChallengeStep(
    SpeakingChallenge challenge, {
    DateTime? now,
  }) async {
    final reference = now ?? DateTime.now();
    final periodKey = _periodKeyForChallenge(challenge, reference);
    final updated = List<ChallengeProgressRecord>.from(
      _progress.challengeRecords,
    );
    final existingIndex = updated.indexWhere(
      (entry) =>
          entry.challengeId == challenge.id && entry.periodKey == periodKey,
    );

    final previousCount =
        existingIndex >= 0 ? updated[existingIndex].currentCount : 0;
    final alreadyDone =
        existingIndex >= 0 && updated[existingIndex].isCompleted;
    if (alreadyDone) return false;

    final nextCount = (previousCount + 1).clamp(0, challenge.targetCount);
    final completedNow = nextCount >= challenge.targetCount;

    final record = ChallengeProgressRecord(
      challengeId: challenge.id,
      periodKey: periodKey,
      currentCount: nextCount,
      completedAt: completedNow ? reference : null,
    );

    if (existingIndex >= 0) {
      updated[existingIndex] = record;
    } else {
      updated.insert(0, record);
    }

    final capped = updated.take(80).toList();
    final xpGain = completedNow ? challenge.xpReward : 10;

    var next = _progress.copyWith(
      challengeRecords: capped,
      xp: _progress.xp + xpGain,
    );
    if (completedNow) {
      next = _appendHistory(
        next,
        type: HistoryEntryType.challenge,
        title: challenge.title,
        subtitle: '${challenge.cadence.label} · ${challenge.category.label}',
        xpEarned: xpGain,
        completedAt: reference,
      );
    }

    _progress = _applyActivity(next);

    notifyListeners();
    await _storage.saveProgress(_progress);
    return completedNow;
  }

  Future<void> recordPracticeSession(PracticeSessionRecord record) async {
    final updatedHistory = [record, ..._progress.sessionHistory];
    final capped = updatedHistory.take(40).toList();
    final withHistory = _appendHistory(
      _progress.copyWith(
        sessionHistory: capped,
        xp: _progress.xp + AppConstants.xpPerRoleplay,
      ),
      type: HistoryEntryType.practice,
      title: record.scenarioTitle,
      subtitle: '${record.categoryLabel} · Score ${record.overallScore}',
      xpEarned: AppConstants.xpPerRoleplay,
      completedAt: record.completedAt,
    );
    _progress = _applyActivity(withHistory);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<bool> completeDailyTopic({
    required DailyConversationTopic topic,
    String userResponse = '',
    int? overallScore,
    DateTime? date,
  }) async {
    final targetDate = date ?? DateTime.now();
    final dateKey = Formatters.dateKey(targetDate);
    final updatedHistory = List<DailyTopicCompletion>.from(
      _progress.dailyTopicHistory,
    );
    final existingIndex =
        updatedHistory.indexWhere((entry) => entry.dateKey == dateKey);
    final isFirstCompletion = existingIndex < 0;

    final completion = DailyTopicCompletion(
      topicId: topic.id,
      dateKey: dateKey,
      completedAt: DateTime.now(),
      userResponse: userResponse.trim(),
      overallScore: overallScore,
    );

    if (existingIndex >= 0) {
      updatedHistory[existingIndex] = completion;
    } else {
      updatedHistory.insert(0, completion);
    }

    final capped = updatedHistory.take(60).toList();
    final xpGain = isFirstCompletion ? topic.xpReward : 5;

    var nextProgress = _progress.copyWith(
      dailyTopicHistory: capped,
      xp: _progress.xp + xpGain,
    );
    if (isFirstCompletion) {
      nextProgress = _appendHistory(
        nextProgress,
        type: HistoryEntryType.activity,
        title: topic.title,
        subtitle: overallScore != null
            ? 'Daily topic · Score $overallScore'
            : 'Daily topic · ${topic.category.label}',
        xpEarned: xpGain,
      );
      _progress = _applyActivity(nextProgress);
    } else {
      _progress = nextProgress;
    }

    notifyListeners();
    await _storage.saveProgress(_progress);
    return isFirstCompletion;
  }

  Future<void> removeHistoryItem(String id) async {
    final updated =
        _progress.learningHistory.where((item) => item.id != id).toList();
    _progress = _progress.copyWith(learningHistory: updated);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> addConversationNote({
    required String title,
    required String content,
    required String category,
  }) async {
    final cleanedTitle = title.trim();
    final cleanedContent = content.trim();
    if (cleanedTitle.isEmpty && cleanedContent.isEmpty) return;

    final now = DateTime.now();
    final note = ConversationNote(
      id: 'note_${now.microsecondsSinceEpoch}',
      title: cleanedTitle.isEmpty ? 'Conversation note' : cleanedTitle,
      content: cleanedContent,
      category: category,
      createdAt: now,
      updatedAt: now,
    );
    final updated = [note, ..._progress.conversationNotes];
    _progress = _progress.copyWith(conversationNotes: updated);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> updateConversationNote({
    required String id,
    required String title,
    required String content,
    required String category,
  }) async {
    final cleanedTitle = title.trim();
    final cleanedContent = content.trim();
    final updated = _progress.conversationNotes.map((note) {
      if (note.id != id) return note;
      return note.copyWith(
        title: cleanedTitle.isEmpty ? note.title : cleanedTitle,
        content: cleanedContent,
        category: category,
        updatedAt: DateTime.now(),
      );
    }).toList();
    _progress = _progress.copyWith(conversationNotes: updated);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> togglePinConversationNote(String id) async {
    final updated = _progress.conversationNotes.map((note) {
      if (note.id != id) return note;
      return note.copyWith(isPinned: !note.isPinned);
    }).toList();
    _progress = _progress.copyWith(conversationNotes: updated);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> removeConversationNote(String id) async {
    final updated =
        _progress.conversationNotes.where((note) => note.id != id).toList();
    _progress = _progress.copyWith(conversationNotes: updated);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> toggleSavedPhrase({
    required String phrase,
    required String context,
    required String category,
  }) async {
    final normalized = phrase.trim().toLowerCase();
    final updated = List<PhraseEntry>.from(_progress.savedPhrases);
    final existingIndex = updated
        .indexWhere((item) => item.phrase.trim().toLowerCase() == normalized);
    if (existingIndex >= 0) {
      updated.removeAt(existingIndex);
    } else {
      updated.insert(
        0,
        PhraseEntry(
          id: 'phrase_${DateTime.now().microsecondsSinceEpoch}',
          phrase: phrase.trim(),
          context: context,
          category: category,
        ),
      );
    }
    _progress = _progress.copyWith(savedPhrases: updated);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> addCustomPhrase({
    required String phrase,
    required String context,
    required String category,
  }) async {
    final cleaned = phrase.trim();
    if (cleaned.isEmpty) return;
    final entry = PhraseEntry(
      id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
      phrase: cleaned,
      context: context.trim().isEmpty ? 'Personal phrase' : context.trim(),
      category: category,
      isCustom: true,
    );
    final updated = [entry, ..._progress.savedPhrases];
    _progress = _progress.copyWith(savedPhrases: updated);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> removePhrase(String phraseId) async {
    final updated =
        _progress.savedPhrases.where((item) => item.id != phraseId).toList();
    _progress = _progress.copyWith(savedPhrases: updated);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  ReminderPreferences get reminderPreferences => _progress.reminderPreferences;

  List<AppReminder> get activeReminders {
    final now = DateTime.now();
    final todayKey = Formatters.dateKey(now);
    final prefs = _progress.reminderPreferences;
    final readIds = _progress.readReminderIds.toSet();
    final items = <AppReminder>[];

    // 1. Daily practice goal reminder
    if (prefs.dailyPracticeEnabled && dailyActivitiesToday < _progress.dailyGoal) {
      final remaining = _progress.dailyGoal - dailyActivitiesToday;
      final id = 'rem_daily_$todayKey';
      items.add(
        AppReminder(
          id: id,
          type: ReminderType.dailyPractice,
          title: 'Daily practice reminder',
          message:
              'Complete $remaining more ${remaining == 1 ? 'activity' : 'activities'} today to keep your ${_progress.streakDays}d streak growing · Scheduled ${prefs.formattedTime}.',
          actionLabel: 'Start practice',
          isRead: readIds.contains(id),
        ),
      );
    }

    // 2. New daily conversation topic reminder
    if (prefs.newTopicsEnabled && !isTodayDailyTopicCompleted) {
      final topic = todayDailyTopic;
      final id = 'rem_topic_${todayKey}_${topic.id}';
      items.add(
        AppReminder(
          id: id,
          type: ReminderType.newTopic,
          title: 'New conversation topic ready',
          message: '"${topic.title}" — ${topic.question}',
          actionLabel: 'Open topic',
          isRead: readIds.contains(id),
        ),
      );
    }

    // 3. Unfinished lesson reminder
    if (prefs.unfinishedLessonsEnabled) {
      final next = nextRecommendedLesson;
      if (next != null && !_progress.completedLessonIds.contains(next.id)) {
        final id = 'rem_lesson_${todayKey}_${next.id}';
        items.add(
          AppReminder(
            id: id,
            type: ReminderType.unfinishedLesson,
            title: 'Unfinished lesson',
            message:
                'Continue "${next.title}" (${Formatters.minutesLabel(next.durationMinutes)}) for +${next.xpReward} XP.',
            actionLabel: 'Open lesson',
            isRead: readIds.contains(id),
            lessonId: next.id,
          ),
        );
      }
    }

    // 4. Daily speaking challenge reminder (if daily practice reminders are on)
    if (prefs.dailyPracticeEnabled) {
      final challenge = todayChallenge;
      if (!isChallengeCompleted(challenge, now: now)) {
        final id = 'rem_challenge_${todayKey}_${challenge.id}';
        items.add(
          AppReminder(
            id: id,
            type: ReminderType.speakingChallenge,
            title: 'Daily speaking challenge',
            message:
                '"${challenge.title}" — ${challengeProgressCount(challenge, now: now)}/${challenge.targetCount} done (+${challenge.xpReward} XP).',
            actionLabel: 'View challenge',
            isRead: readIds.contains(id),
          ),
        );
      }
    }

    return items;
  }

  int get unreadRemindersCount =>
      activeReminders.where((reminder) => !reminder.isRead).length;

  Future<void> markReminderRead(String reminderId) async {
    if (_progress.readReminderIds.contains(reminderId)) return;
    final updated = [reminderId, ..._progress.readReminderIds].take(60).toList();
    _progress = _progress.copyWith(readReminderIds: updated);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> markAllRemindersRead() async {
    final ids = activeReminders.map((r) => r.id).toSet();
    final updated = {...ids, ..._progress.readReminderIds}.take(60).toList();
    _progress = _progress.copyWith(readReminderIds: updated);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> updateReminderPreferences(ReminderPreferences prefs) async {
    _progress = _progress.copyWith(reminderPreferences: prefs);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> resetProgress() async {
    _progress = TalkoraProgress(
      learnerName: _progress.learnerName,
      dailyGoal: _progress.dailyGoal,
      themeMode: _progress.themeMode,
      hasSeenWelcome: _progress.hasSeenWelcome,
      hasCompletedProfileSetup: _progress.hasCompletedProfileSetup,
      learningLevel: _progress.learningLevel,
      interests: List<String>.from(_progress.interests),
      communicationGoals: List<String>.from(_progress.communicationGoals),
      reminderPreferences: _progress.reminderPreferences,
    );
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  TalkoraProgress _applyActivity(TalkoraProgress base) {
    final now = DateTime.now();
    final todayKey = Formatters.dateKey(now);
    final yesterdayKey = Formatters.dateKey(now.subtract(const Duration(days: 1)));

    int streak = base.streakDays;
    if (base.lastActiveDateKey == todayKey) {
      streak = streak == 0 ? 1 : streak;
    } else if (base.lastActiveDateKey == yesterdayKey) {
      streak += 1;
    } else {
      streak = 1;
    }

    final dailyCount = base.dailyActivityDateKey == todayKey
        ? base.dailyActivitiesCompleted + 1
        : 1;

    return base.copyWith(
      streakDays: streak,
      lastActiveDateKey: todayKey,
      dailyActivitiesCompleted: dailyCount,
      dailyActivityDateKey: todayKey,
    );
  }
}
