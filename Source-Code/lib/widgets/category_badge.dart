import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../theme/app_theme.dart';

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    super.key,
    required this.category,
    this.compact = false,
  });

  final LessonCategory category;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = category.color.withValues(alpha: isDark ? 0.2 : 0.1);
    final border = category.color.withValues(alpha: isDark ? 0.34 : 0.2);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: AppRadii.pillRadius,
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            category.icon,
            size: compact ? 12.5 : 14,
            color: category.color,
          ),
          const SizedBox(width: 5),
          Text(
            category.label,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
              color: category.color,
            ),
          ),
        ],
      ),
    );
  }
}
