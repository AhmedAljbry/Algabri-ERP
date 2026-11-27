import 'package:flutter/material.dart';
import '../theme/app_branding.dart';
import '../theme/app_colors.dart';

/// Geometric Algabri brand mark: stylized letter "A" combined with an
/// upward financial growth arrow/bar motif.
class AlgabriLogoMark extends StatelessWidget {
  final double size;
  final bool darkBackground;

  const AlgabriLogoMark({
    super.key,
    this.size = 48,
    this.darkBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: darkBackground ? const Color(0xFF1E293B) : AppColors.primaryNavy,
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(
          color: darkBackground
              ? AppColors.darkAccent.withValues(alpha: 0.35)
              : AppColors.royalBlue.withValues(alpha: 0.3),
          width: 1.2,
        ),
      ),
      child: CustomPaint(
        size: Size(size, size),
        painter: _AlgabriMarkPainter(),
      ),
    );
  }
}

class _AlgabriMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Geometric "A" legs in crisp white
    final aPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final aPath = Path()
      ..moveTo(w * 0.25, h * 0.76)
      ..lineTo(w * 0.50, h * 0.22)
      ..lineTo(w * 0.75, h * 0.76);
    canvas.drawPath(aPath, aPaint);

    // Emerald upward financial growth crossbar / trend line
    final growthPaint = Paint()
      ..color = AppColors.accentEmerald
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final growthPath = Path()
      ..moveTo(w * 0.32, h * 0.60)
      ..lineTo(w * 0.48, h * 0.52)
      ..lineTo(w * 0.62, h * 0.57)
      ..lineTo(w * 0.78, h * 0.36);
    canvas.drawPath(growthPath, growthPaint);

    // Royal blue apex accent dot
    final dotPaint = Paint()
      ..color = AppColors.darkPrimaryAction
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.78, h * 0.36), w * 0.055, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Full Algabri lockup with geometric mark and bilingual wordmarks.
class AlgabriBrandLockup extends StatelessWidget {
  final double markSize;
  final bool darkBackground;
  final bool showSlogan;
  final bool centered;

  const AlgabriBrandLockup({
    super.key,
    this.markSize = 56,
    this.darkBackground = false,
    this.showSlogan = true,
    this.centered = true,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor =
        darkBackground ? Colors.white : AppColors.textPrimaryOf(context);
    final subtitleColor = darkBackground
        ? AppColors.darkTextSecondary
        : AppColors.textSecondaryOf(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        AlgabriLogoMark(size: markSize, darkBackground: darkBackground),
        const SizedBox(height: 14),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppBranding.arabicBrandName,
              style: TextStyle(
                fontSize: markSize * 0.42,
                fontWeight: FontWeight.w700,
                color: titleColor,
                height: 1.2,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 1.5,
              height: markSize * 0.32,
              color: AppColors.accentEmerald,
            ),
            const SizedBox(width: 8),
            Text(
              AppBranding.englishBrandName.toUpperCase(),
              style: TextStyle(
                fontSize: markSize * 0.34,
                fontWeight: FontWeight.w700,
                color: darkBackground
                    ? AppColors.darkPrimaryAction
                    : AppColors.royalBlue,
                letterSpacing: 1.6,
                height: 1.2,
              ),
            ),
          ],
        ),
        if (showSlogan) ...[
          const SizedBox(height: 6),
          Text(
            AppBranding.slogan(context),
            textAlign: centered ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              fontSize: 13,
              color: subtitleColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
