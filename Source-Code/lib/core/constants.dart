abstract final class AppConstants {
  static const String appName = 'Talkora';
  static const String appTagline = 'Learn. Speak. Connect.';

  static const String storageProgressKey = 'talkora_progress_v1';
  static const String storageAuthSessionKey = 'talkora_auth_session_v1';
  static const String storageAuthAccountsKey = 'talkora_auth_accounts_v1';

  static const int xpPerLesson = 50;
  static const int xpPerRoleplay = 60;
  static const int xpPerDrill = 15;
  static const int xpPerDailyTopic = 25;
  static const int xpPerGuidedPractice = 45;
  static const int xpPerQaAnswer = 20;
  static const int xpPerAiPartnerSession = 50;
  static const int xpPerLevel = 200;

  static const List<int> dailyGoalOptions = [1, 2, 3, 5];
  static const int defaultDailyGoal = 2;
}
