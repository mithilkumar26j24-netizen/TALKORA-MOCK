import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum AchievementCategory {
  lessons('Lessons', Icons.menu_book_outlined, AppColors.primary),
  streaks('Streaks', Icons.local_fire_department_outlined, AppColors.accentGold),
  challenges('Challenges', Icons.flag_outlined, AppColors.secondary),
  practice('Practice', Icons.forum_outlined, AppColors.accentBlue);

  const AchievementCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

enum AchievementTier {
  bronze('Bronze', Color(0xFFA97142)),
  silver('Silver', Color(0xFF7B8794)),
  gold('Gold', AppColors.accentGold);

  const AchievementTier(this.label, this.color);

  final String label;
  final Color color;
}

class LearningAchievement {
  const LearningAchievement({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.tier,
    required this.icon,
    required this.color,
    required this.current,
    required this.target,
  });

  final String id;
  final String title;
  final String description;
  final AchievementCategory category;
  final AchievementTier tier;
  final IconData icon;
  final Color color;
  final int current;
  final int target;

  bool get isUnlocked => current >= target;

  double get progressRatio {
    if (target <= 0) return 0;
    return (current / target).clamp(0.0, 1.0);
  }
}
