import 'package:flutter/material.dart';

/// PashuSetu Official Emblem Widget
/// Faithful vector recreation of the protective shield, livestock silhouette,
/// medical cross, and connected IoT telemetry nodes.
class PashuSetuEmblem extends StatelessWidget {
  final double size;

  const PashuSetuEmblem({
    super.key,
    this.size = 36.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PashuSetuEmblemPainter(),
      ),
    );
  }
}

class _PashuSetuEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 200.0;
    canvas.save();
    canvas.scale(scale);

    // 1. Protective Shield Background with Linear Gradient
    final shieldPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF16A34A), Color(0xFF15803D)],
      ).createShader(const Rect.fromLTWH(0, 0, 200, 200))
      ..style = PaintingStyle.fill;

    final shieldPath = Path()
      ..moveTo(100, 22)
      ..cubicTo(138, 22, 172, 36, 172, 70)
      ..cubicTo(172, 125, 130, 162, 100, 178)
      ..cubicTo(70, 162, 28, 125, 28, 70)
      ..cubicTo(28, 36, 62, 22, 100, 22)
      ..close();

    canvas.drawPath(shieldPath, shieldPaint);

    // 2. Inner Shield Highlight Stroke
    final innerHighlightPaint = Paint()
      ..color = const Color(0xFF86EFAC).withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final innerPath = Path()
      ..moveTo(100, 32)
      ..cubicTo(132, 32, 160, 44, 160, 74)
      ..cubicTo(160, 120, 124, 152, 100, 166)
      ..cubicTo(76, 152, 40, 120, 40, 74)
      ..cubicTo(40, 44, 68, 32, 100, 32)
      ..close();

    canvas.drawPath(innerPath, innerHighlightPaint);

    // 3. Stylized Bovine Head & Horns (White silhouette)
    final cowWhitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Left horn
    final leftHorn = Path()
      ..moveTo(72, 65)
      ..cubicTo(68, 55, 58, 50, 48, 52)
      ..cubicTo(54, 62, 62, 68, 70, 70)
      ..close();
    canvas.drawPath(leftHorn, cowWhitePaint);

    // Right horn
    final rightHorn = Path()
      ..moveTo(128, 65)
      ..cubicTo(132, 55, 142, 50, 152, 52)
      ..cubicTo(146, 62, 138, 68, 130, 70)
      ..close();
    canvas.drawPath(rightHorn, cowWhitePaint);

    // Head
    final headPath = Path()
      ..moveTo(72, 72)
      ..cubicTo(72, 65, 80, 60, 100, 60)
      ..cubicTo(120, 60, 128, 65, 128, 72)
      ..cubicTo(128, 85, 124, 100, 120, 115)
      ..cubicTo(116, 128, 108, 134, 100, 134)
      ..cubicTo(92, 134, 84, 128, 80, 115)
      ..cubicTo(76, 100, 72, 85, 72, 72)
      ..close();
    canvas.drawPath(headPath, cowWhitePaint);

    // 4. Muzzle & Nostrils
    final greenPaint = Paint()
      ..color = const Color(0xFF15803D)
      ..style = PaintingStyle.fill;

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 122), width: 28, height: 16),
      greenPaint,
    );

    final whiteSmallPaint = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(95, 122), 2.0, whiteSmallPaint);
    canvas.drawCircle(const Offset(105, 122), 2.0, whiteSmallPaint);

    // 5. Eyes
    canvas.drawCircle(const Offset(86, 85), 3.5, greenPaint);
    canvas.drawCircle(const Offset(114, 85), 3.5, greenPaint);

    // 6. Medical Cross on Forehead
    canvas.drawRect(const Rect.fromLTWH(97, 72, 6, 12), greenPaint);
    canvas.drawRect(const Rect.fromLTWH(94, 75, 12, 6), greenPaint);

    // 7. Tech Network Nodes & Lines
    final yellowPaint = Paint()..color = const Color(0xFFFEF08A);
    final lightGreenPaint = Paint()..color = const Color(0xFFBBF7D0);

    final networkLinePaint = Paint()
      ..color = const Color(0xFFFEF08A).withValues(alpha: 0.8)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    canvas.drawLine(const Offset(100, 46), const Offset(62, 100), networkLinePaint);
    canvas.drawLine(const Offset(100, 46), const Offset(138, 100), networkLinePaint);
    canvas.drawLine(const Offset(62, 100), const Offset(100, 154), networkLinePaint);
    canvas.drawLine(const Offset(138, 100), const Offset(100, 154), networkLinePaint);

    canvas.drawCircle(const Offset(100, 46), 5.0, yellowPaint);
    canvas.drawCircle(const Offset(62, 100), 4.5, lightGreenPaint);
    canvas.drawCircle(const Offset(138, 100), 4.5, lightGreenPaint);
    canvas.drawCircle(const Offset(100, 154), 5.0, yellowPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
