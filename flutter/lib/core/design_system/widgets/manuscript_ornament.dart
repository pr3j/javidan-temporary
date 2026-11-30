import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';

/// Restrained manuscript-inspired ornament components (§24, §55).
///
/// These are COMPONENTS placed deliberately — a divider between sections,
/// a corner mark on a chapter heading — never a background pattern behind
/// every card. If you find yourself tiling one of these, stop.

/// A thin gold rule, optionally with a small diamond mark at the center.
class ManuscriptDivider extends StatelessWidget {
  const ManuscriptDivider({super.key, this.withMark = false});

  final bool withMark;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? AppColors.nightGold : AppColors.burnishedGold;

    if (!withMark) {
      return ExcludeSemantics(child: Container(height: 1, color: color.withValues(alpha: 0.35)));
    }

    return ExcludeSemantics(
      child: Row(
      children: [
        Expanded(child: Container(height: 1, color: color.withValues(alpha: 0.35))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Transform.rotate(
            angle: 0.785398, // 45deg
            child: Container(width: 6, height: 6, color: color.withValues(alpha: 0.6)),
          ),
        ),
        Expanded(child: Container(height: 1, color: color.withValues(alpha: 0.35))),
      ],
      ),
    );
  }
}

/// A tiny illuminated corner motif, meant for the corner of a section
/// heading or the top of a reading surface — not for tiling.
class IlluminatedCorner extends StatelessWidget {
  const IlluminatedCorner({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? AppColors.nightGold : AppColors.burnishedGold;
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _CornerPainter(color: color)),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  _CornerPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final path = Path()
      ..moveTo(0, size.height * 0.55)
      ..quadraticBezierTo(0, 0, size.width * 0.55, 0);
    canvas.drawPath(path, paint);

    canvas.drawCircle(Offset(size.width * 0.18, size.height * 0.18), 1.6, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant _CornerPainter oldDelegate) => oldDelegate.color != color;
}
