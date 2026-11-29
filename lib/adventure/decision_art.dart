import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../content/curriculum.dart';
import 'local_world_art.dart';

class DecisionArt extends CustomPainter {
  const DecisionArt(this.world, {required this.showBook, required this.move});
  final WorldId world;
  final bool showBook;
  final double move;

  @override
  void paint(Canvas canvas, Size size) {
    final garden = world == WorldId.iman;
    if (garden) {
      // The devotional decisions use the garden floor without celestial cues.
      final height = size.height * (showBook ? 1 : 1.45);
      canvas.save();
      canvas.clipRect(Offset.zero & size);
      canvas.translate(0, size.height - height);
      LocalWorldLandscape(world, [
        Offset(size.width * .08, height * .94),
        Offset(size.width * .80, height * .42),
      ]).paint(canvas, Size(size.width, height));
      canvas.restore();
    }
    canvas.save();
    canvas.scale(size.width / 360, size.height / 238);
    final paint = Paint();
    void box(
      double x,
      double y,
      double w,
      double h,
      Color color, [
      double r = 4,
    ]) => canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      paint..color = color,
    );
    void oval(double x, double y, double w, double h, Color color) =>
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          paint..color = color,
        );
    if (garden) {
      oval(219, 197, 181, 25, const Color(0x546B5845));
      box(156, 154, 15, 40, const Color(0xFF987252));
      box(265, 154, 15, 40, const Color(0xFF987252));
      box(144, 141, 148, 16, const Color(0xFF795443));
      box(140, 134, 156, 11, const Color(0xFFDBAE75));
      box(145, 135, 146, 3, const Color(0xFFF4D09B));
      for (final x in [155.0, 280.0]) {
        oval(x, 141, 4, 4, const Color(0xFF91694D));
      }
    } else {
      box(0, 0, 360, 238, const Color(0xFFD6A784), 0);
      box(0, 190, 360, 48, const Color(0xFFB28370), 0);
      box(0, 10, 360, 7, const Color(0xFFEFCAA0), 0);
      box(12, 24, 106, 128, const Color(0xFF9A7187), 22);
      box(20, 32, 90, 112, const Color(0xFFF3CA94), 17);
      box(26, 38, 78, 100, const Color(0xFFB0C4A2), 13);
      box(64, 37, 4, 104, const Color(0xFFE9BD8F));
      box(25, 85, 80, 4, const Color(0xFFE9BD8F));
      oval(65, 60, 32, 36, const Color(0xFFFFE3A5));
      box(139, 20, 174, 176, const Color(0xFF83596F), 9);
      box(150, 32, 151, 153, const Color(0xFF614A67));
      for (final y in [78.0, 135.0, 183.0]) {
        box(147, y, 160, 8, const Color(0xFFD2A675));
      }
      for (final (x, y, h, color) in [
        (161.0, 40.0, 37.0, const Color(0xFFDAB370)),
        (180.0, 46.0, 32.0, const Color(0xFF75A295)),
        (201.0, 41.0, 36.0, const Color(0xFFB2889E)),
        (257.0, 105.0, 30.0, const Color(0xFFDCB87A)),
        (274.0, 95.0, 40.0, const Color(0xFF98AC80)),
        (161.0, 149.0, 33.0, const Color(0xFFB78B84)),
      ]) {
        box(x, y, 14, h, color, 2);
        box(x + 2, y + 7, 10, 2, const Color(0xAAFFE8B8), 0);
      }
      oval(101, 201, 125, 23, const Color(0x546B4845));
      box(54, 180, 88, 12, const Color(0xFF9C6475));
      box(63, 191, 9, 19, const Color(0xFF815767));
      box(125, 191, 9, 19, const Color(0xFF815767));
    }
    if (showBook) {
      final x = lerpDouble(garden ? 62 : 77, garden ? 188 : 204, move)!;
      final y = lerpDouble(garden ? 175 : 161, garden ? 113 : 114, move)!;
      if (move > .04 && move < .96) {
        // A sleeve and hand carry a book. This scene depicts ordinary help.
        canvas.drawPath(
          Path()
            ..moveTo(x + 59, y + 28)
            ..lineTo(x + 39, y + 18)
            ..lineTo(x + 34, y + 26)
            ..lineTo(x + 61, y + 40)
            ..close(),
          paint..color = const Color(0xFF42786B),
        );
        oval(x + 34, y + 24, 17, 12, const Color(0xFFCD916C));
      }
      oval(x + 24, y + 25, 57, 9, const Color(0x49695143));
      box(x, y, 48, 25, const Color(0xFF874E56), 4);
      box(x + 4, y + 5, 39, 16, const Color(0xFFF9DFB3), 2);
      box(x + 1, y, 45, 8, const Color(0xFFAC6B70), 3);
      box(x + 9, y + 1, 4, 6, const Color(0xFFF1CA79), 1);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(DecisionArt oldDelegate) =>
      oldDelegate.world != world ||
      oldDelegate.showBook != showBook ||
      oldDelegate.move != move;
}
