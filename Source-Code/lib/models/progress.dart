import 'package:material_ui/material_ui.dart';

import 'lesson.dart';

class PracticeSessionRecord {
  const PracticeSessionRecord({
    required this.id,
    required this.scenarioId,
    required this.scenarioTitle,
    required this.categoryLabel,
    required this.overallScore,
    required this.clarityScore,
    required this.empathyScore,
    required this.confidenceScore,
    required this.turnsCompleted,
    required this.completedAt,
    required this.usedCustomReplies,
  });

  final String id;
  final String scenarioId;
  final String scenarioTitle;
  final String categoryLabel;
  final int overallScore;
  final int clarityScore;
  final int empathyScore;
  final int confidenceScore;
  final int turnsCompleted;
  final DateTime completedAt;
  final bool usedCustomReplies;

  Map<String, dynamic> toJson() => {
        'id': id,
        'scenarioId': scenarioId,
        'scenarioTitle': scenarioTitle,
        'categoryLabel': categoryLabel,
        'overallScore': overallScore,
        'clarityScore': clarityScore,
        'empathyScore': empathyScore,
        'confidenceScore': confidenceScore,
        'turnsCompleted': turnsCompleted,
        'completedAt': completedAt.toIso8601String(),
        'usedCustomReplies': usedCustomReplies,
      };

  factory PracticeSessionRecord.fromJson(Map<String, dynamic> json) =>
      PracticeSessionRecord(
        id: json['id'] as String,
        scenarioId: json['scenarioId'] as String,
        scenarioTitle: json['scenarioTitle'] as String,
        categoryLabel: json['categoryLabel'] as String? ?? 'Everyday',
        overallScore: json['overallScore'] as int? ?? 0,
        clarityScore: json['clarityScore'] as int? ?? 0,
        empathyScore: json['empathyScore'] as int? ?? 0,
        confidenceScore: json['confidenceScore'] as int? ?? 0,
        turnsCompleted: json['turnsCompleted'] as int? ?? 1,
        completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
            DateTime.now(),
        usedCustomReplies: json['usedCustomReplies'] as bool? ?? false,
      );
}

class TalkoraProgress {
  const TalkoraProgress({
    this.learnerName = 'Learner',
    this.xp = 0,
    this.streakDays = 0,
    this.lastActiveDateKey,
    this.dailyActivitiesCompleted = 0,
    this.dailyActivityDateKey,
    this.dailyGoal = 2,
    this.completedLessonIds = const [],
    this.bookmarkedLessonIds = const [],
    this.completedDrillIds = const [],
    this.savedPhrases = const [],
    this.sessionHistory = const [],
    this.themeMode = ThemeMode.system,
    this.hasSeenWelcome = false,
  });

  final String learnerName;
  final int xp;
  final int streakDays;
  final String? lastActiveDateKey;
  final int dailyActivitiesCompleted;
  final String? dailyActivityDateKey;
  final int dailyGoal;
  final List<String> completedLessonIds;
  final List<String> bookmarkedLessonIds;
  final List<String> completedDrillIds;
  final List<PhraseEntry> savedPhrases;
  final List<PracticeSessionRecord> sessionHistory;
  final ThemeMode themeMode;
  final bool hasSeenWelcome;

  int get level => (xp ~/ 200) + 1;
  int get xpInCurrentLevel => xp % 200;

  double get averageSessionScore {
    if (sessionHistory.isEmpty) return 0;
    final total = sessionHistory.fold<int>(
      0,
      (sum, item) => sum + item.overallScore,
    );
    return total / sessionHistory.length;
  }

  TalkoraProgress copyWith({
    String? learnerName,
    int? xp,
    int? streakDays,
    String? lastActiveDateKey,
    int? dailyActivitiesCompleted,
    String? dailyActivityDateKey,
    int? dailyGoal,
    List<String>? completedLessonIds,
    List<String>? bookmarkedLessonIds,
    List<String>? completedDrillIds,
    List<PhraseEntry>? savedPhrases,
    List<PracticeSessionRecord>? sessionHistory,
    ThemeMode? themeMode,
    bool? hasSeenWelcome,
  }) {
    return TalkoraProgress(
      learnerName: learnerName ?? this.learnerName,
      xp: xp ?? this.xp,
      streakDays: streakDays ?? this.streakDays,
      lastActiveDateKey: lastActiveDateKey ?? this.lastActiveDateKey,
      dailyActivitiesCompleted:
          dailyActivitiesCompleted ?? this.dailyActivitiesCompleted,
      dailyActivityDateKey: dailyActivityDateKey ?? this.dailyActivityDateKey,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      bookmarkedLessonIds: bookmarkedLessonIds ?? this.bookmarkedLessonIds,
      completedDrillIds: completedDrillIds ?? this.completedDrillIds,
      savedPhrases: savedPhrases ?? this.savedPhrases,
      sessionHistory: sessionHistory ?? this.sessionHistory,
      themeMode: themeMode ?? this.themeMode,
      hasSeenWelcome: hasSeenWelcome ?? this.hasSeenWelcome,
    );
  }

  Map<String, dynamic> toJson() => {
        'learnerName': learnerName,
        'xp': xp,
        'streakDays': streakDays,
        'lastActiveDateKey': lastActiveDateKey,
        'dailyActivitiesCompleted': dailyActivitiesCompleted,
        'dailyActivityDateKey': dailyActivityDateKey,
        'dailyGoal': dailyGoal,
        'completedLessonIds': completedLessonIds,
        'bookmarkedLessonIds': bookmarkedLessonIds,
        'completedDrillIds': completedDrillIds,
        'savedPhrases': savedPhrases.map((e) => e.toJson()).toList(),
        'sessionHistory': sessionHistory.map((e) => e.toJson()).toList(),
        'themeMode': themeMode.name,
        'hasSeenWelcome': hasSeenWelcome,
      };

  factory TalkoraProgress.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String?;
    final themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == modeName,
      orElse: () => ThemeMode.system,
    );

    final rawPhrases = json['savedPhrases'] as List<dynamic>? ?? const [];
    final rawHistory = json['sessionHistory'] as List<dynamic>? ?? const [];

    return TalkoraProgress(
      learnerName: json['learnerName'] as String? ?? 'Learner',
      xp: json['xp'] as int? ?? 0,
      streakDays: json['streakDays'] as int? ?? 0,
      lastActiveDateKey: json['lastActiveDateKey'] as String?,
      dailyActivitiesCompleted: json['dailyActivitiesCompleted'] as int? ?? 0,
      dailyActivityDateKey: json['dailyActivityDateKey'] as String?,
      dailyGoal: json['dailyGoal'] as int? ?? 2,
      completedLessonIds:
          (json['completedLessonIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
      bookmarkedLessonIds:
          (json['bookmarkedLessonIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
      completedDrillIds:
          (json['completedDrillIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
      savedPhrases: rawPhrases
          .whereType<Map<String, dynamic>>()
          .map(PhraseEntry.fromJson)
          .toList(),
      sessionHistory: rawHistory
          .whereType<Map<String, dynamic>>()
          .map(PracticeSessionRecord.fromJson)
          .toList(),
      themeMode: themeMode,
      hasSeenWelcome: json['hasSeenWelcome'] as bool? ?? false,
    );
  }
}
