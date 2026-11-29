import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'w05_content.dart';
import 'wudu_courtyard.dart';
import 'wudu_discovery.dart';
import 'wudu_discovery_art.dart';

class W05ArcadeArt extends CustomPainter {
  const W05ArcadeArt();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final unit = math.min(w, h);
    CourtyardPainter(
      Offset(w * .14, h * .44),
      Offset(w * .83, h * .74),
      unit * .19,
    ).paint(canvas, size);

    final paint = Paint()..color = const Color(0xB06E4536);
    for (final x in [w * .17, w * .50, w * .83]) {
      final radius = w * .12;
      final crown = h * .065;
      final shoulder = h * .21;
      final arch = Path()
        ..moveTo(x - radius, h * .58)
        ..lineTo(x - radius, shoulder)
        ..quadraticBezierTo(x - radius, crown, x, crown)
        ..quadraticBezierTo(x + radius, crown, x + radius, shoulder)
        ..lineTo(x + radius, h * .58);
      canvas.drawPath(
        arch,
        paint
          ..color = const Color(0x986A4839)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12,
      );
      canvas.drawPath(
        arch.shift(const Offset(0, -2)),
        paint
          ..color = const Color(0xBBFFF0B9)
          ..strokeWidth = 5,
      );
      final lamp = Offset(x, crown + 25);
      canvas.drawLine(
        Offset(x, crown),
        lamp,
        paint
          ..color = const Color(0xFF704C36)
          ..strokeWidth = 2,
      );
      canvas.drawCircle(
        lamp.translate(0, 7),
        16,
        paint
          ..style = PaintingStyle.fill
          ..color = const Color(0x70FFF6B6),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: lamp.translate(0, 6), width: 13, height: 16),
          const Radius.circular(4),
        ),
        paint..color = const Color(0xFFFAD481),
      );
    }
    final ground = Path()
      ..moveTo(0, h * .75)
      ..quadraticBezierTo(w * .48, h * .68, w, h * .75)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(ground, paint..color = const Color(0xDE44746A));
    for (var i = 1; i <= 10; i++) {
      final x = w * i / 11;
      for (final y in [h * .81, h * .93]) {
        canvas.drawCircle(
          Offset(x, y),
          3,
          paint..color = const Color(0x70F4D38B),
        );
      }
    }
  }

  @override
  bool shouldRepaint(W05ArcadeArt oldDelegate) => false;
}

class W05PartArt extends CustomPainter {
  const W05PartArt(this.part, {required this.done});

  final W05Part part;
  final bool done;

  @override
  void paint(Canvas canvas, Size size) {
    final object = switch (part) {
      W05Part.face => WuduObject.face,
      W05Part.arms => WuduObject.rightArm,
      W05Part.head => WuduObject.head,
      W05Part.feet => WuduObject.rightFoot,
    };
    final side = size.shortestSide;
    final square = Size.square(side);
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    DiscoveryObjectPainter(
      object: object,
      done: done,
      highlighted: false,
      phase: 0,
    ).paint(canvas, square);
    final marker = switch (part) {
      W05Part.arms => const Offset(.34, .65),
      W05Part.feet => const Offset(.47, .46),
      _ => null,
    };
    if (done && marker != null) {
      final point = marker * side;
      canvas.drawCircle(point, 5, Paint()..color = const Color(0xFF184843));
      canvas.drawCircle(point, 3, Paint()..color = const Color(0xFFFFE6A7));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(W05PartArt oldDelegate) =>
      part != oldDelegate.part || done != oldDelegate.done;
}
