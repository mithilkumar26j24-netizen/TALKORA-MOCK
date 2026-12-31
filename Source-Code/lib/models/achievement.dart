import 'package:material_ui/material_ui.dart';

class LearningAchievement {
  const LearningAchievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.current,
    required this.target,
  });

  final String id;
  final String title;
  final String description;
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
