import 'package:flutter/material.dart';

enum StoryObject {
  path('لوح الدرب'),
  doorway('الباب المفتوح'),
  links('حلقتا الوصل');

  const StoryObject(this.label);
  final String label;
}

class StoryObjectArt extends CustomPainter {
  const StoryObjectArt(this.object, {required this.found});
  final StoryObject object;
  final bool found;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 112, size.height / 95);
    final paint = Paint()..strokeCap = StrokeCap.round;
    void oval(double x, double y, double w, double h, Color color) =>
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          paint
            ..color = color
            ..style = PaintingStyle.fill,
        );
    void line(Path path, Color color, double width) => canvas.drawPath(
      path,
      paint
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );

    oval(56, 83, 105, 15, const Color(0x54604739));
    oval(56, 77, 105, 20, const Color(0xFF9E684C));
    oval(56, 74, 103, 18, const Color(0xFFEAB783));
    oval(
      56,
      45,
      71,
      71,
      found ? const Color(0xFFFFE7A9) : const Color(0xFFF6D2A3),
    );
    switch (object) {
      case StoryObject.path:
        final track = Path()
          ..moveTo(36, 65)
          ..cubicTo(28, 43, 79, 48, 77, 25);
        line(track, const Color(0xFF805541), 12);
        line(track, const Color(0xFFF1BE7A), 8);
        oval(33, 30, 10, 7, const Color(0xFFB57B61));
        oval(82, 60, 9, 5, const Color(0xFFB57B61));
      case StoryObject.doorway:
        final arch = Path()
          ..moveTo(32, 70)
          ..lineTo(32, 43)
          ..quadraticBezierTo(32, 22, 56, 19)
          ..quadraticBezierTo(80, 22, 80, 43)
          ..lineTo(80, 70)
          ..close();
        canvas.drawPath(
          arch,
          paint
            ..color = const Color(0xFF8D5945)
            ..style = PaintingStyle.fill,
        );
        final opening = Path()
          ..moveTo(43, 67)
          ..lineTo(43, 43)
          ..quadraticBezierTo(43, 32, 56, 30)
          ..quadraticBezierTo(69, 32, 69, 43)
          ..lineTo(69, 67)
          ..close();
        canvas.drawPath(opening, paint..color = const Color(0xFFFFD47E));
        canvas.drawPath(
          Path()
            ..moveTo(43, 67)
            ..lineTo(27, 74)
            ..lineTo(27, 45)
            ..lineTo(43, 37)
            ..close(),
          paint..color = const Color(0xFF568777),
        );
        oval(35, 57, 4, 4, const Color(0xFFFFE1A4));
      case StoryObject.links:
        for (final (x, y, color) in [
          (44.0, 39.0, const Color(0xFFA55F4A)),
          (65.0, 52.0, const Color(0xFF437967)),
        ]) {
          final ring = Rect.fromCenter(
            center: Offset(x, y),
            width: 38,
            height: 25,
          );
          canvas.drawOval(
            ring,
            paint
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = 8,
          );
        }
    }
    if (found) {
      oval(89, 24, 21, 21, const Color(0xFF346B58));
      line(
        Path()
          ..moveTo(84, 24)
          ..lineTo(88, 28)
          ..lineTo(94, 20),
        const Color(0xFFFFE9B5),
        2.5,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(StoryObjectArt oldDelegate) =>
      object != oldDelegate.object || found != oldDelegate.found;
}
