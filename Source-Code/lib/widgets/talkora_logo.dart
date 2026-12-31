import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Custom geometric brand mark for Talkora: two harmonious interlocking speech
/// bubbles with a subtle coral accent dot representing meaningful connection.
class TalkoraLogo extends StatelessWidget {
  const TalkoraLogo({
    super.key,
    this.size = 76,
    this.showShadow = true,
  });

  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final radius = size * 0.28;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: brightness == Brightness.dark
              ? const [Color(0xFF1A7A7A), Color(0xFF0C3E40)]
              : const [Color(0xFF158484), AppColors.primaryDeep],
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: showShadow
            ? AppShadows.hero(AppColors.primary, brightness)
            : const [],
      ),
      child: CustomPaint(
        painter: _TalkoraMarkPainter(),
      ),
    );
  }
}

class _TalkoraMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Back speech bubble (soft translucent white)
    final backBubblePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.34)
      ..style = PaintingStyle.fill;

    final backRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.32, h * 0.22, w * 0.46, h * 0.36),
      topLeft: Radius.circular(w * 0.14),
      topRight: Radius.circular(w * 0.14),
      bottomLeft: Radius.circular(w * 0.14),
      bottomRight: Radius.circular(w * 0.04),
    );
    canvas.drawRRect(backRect, backBubblePaint);

    // Front primary speech bubble (crisp white)
    final frontBubblePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final frontRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.2, h * 0.38, w * 0.5, h * 0.38),
      topLeft: Radius.circular(w * 0.15),
      topRight: Radius.circular(w * 0.15),
      bottomRight: Radius.circular(w * 0.15),
      bottomLeft: Radius.circular(w * 0.04),
    );
    canvas.drawRRect(frontRect, frontBubblePaint);

    // Subtle speaking cadence dots inside front bubble
    final dotPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;
    final dotY = h * 0.57;
    final dotR = w * 0.036;
    canvas.drawCircle(Offset(w * 0.34, dotY), dotR, dotPaint);
    canvas.drawCircle(Offset(w * 0.45, dotY), dotR, dotPaint);

    // Warm coral spark dot representing connection
    final accentPaint = Paint()
      ..color = AppColors.secondaryLight
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.56, dotY), dotR * 1.15, accentPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
