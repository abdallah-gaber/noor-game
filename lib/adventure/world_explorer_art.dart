import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../content/curriculum.dart';
import 'worship_map_art.dart';

class ExplorerLandscape extends CustomPainter {
  const ExplorerLandscape(this.landmarks, this.crossroads);

  // The trail ends at the foot of each illustrated landmark.
  final Map<WorldId, Offset> landmarks;
  final Offset crossroads;

  @override
  void paint(Canvas canvas, Size size) {
    final art = _Ink(canvas);
    final w = size.width;
    final h = size.height;
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, .31, .58, 1],
          colors: [
            Color(0xFFF1BF92),
            Color(0xFFFFE5AA),
            Color(0xFFE6BD7C),
            Color(0xFFB18E58),
          ],
        ).createShader(bounds),
    );
    art.oval(w * .51, h * .094, 72, 72, 0x49FFF4C7);
    art.oval(w * .51, h * .094, 54, 54, 0xFFFFE9B1);
    for (final (x, y, scale) in [
      (.11, .095, .80),
      (.31, .06, .52),
      (.73, .105, .72),
      (.94, .06, .55),
    ]) {
      art.oval(w * x, h * y, 89 * scale, 9 * scale, 0x90FFF4D3);
      art.oval(w * x + 13 * scale, h * y - 5, 61 * scale, 10, 0x90FFF4D3);
    }
    for (final (y, fill) in [
      (.10, 0xFFC89591),
      (.16, 0xFFBC897B),
      (.22, 0xFFAA856C),
    ]) {
      art.fill(
        Path()
          ..moveTo(0, h * (y + .05))
          ..cubicTo(
            w * .14,
            h * (y - .09),
            w * .20,
            h * y,
            w * .32,
            h * (y + .09),
          )
          ..cubicTo(
            w * .45,
            h * (y + .19),
            w * .50,
            h * (y + .14),
            w * .61,
            h * (y + .09),
          )
          ..cubicTo(
            w * .78,
            h * (y - .05),
            w * .80,
            h * (y + .04),
            w,
            h * (y - .01),
          )
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        fill,
      );
    }
    final land = Path()
      ..moveTo(0, h * .32)
      ..cubicTo(w * .21, h * .22, w * .37, h * .35, w * .49, h * .32)
      ..cubicTo(w * .66, h * .28, w * .82, h * .33, w, h * .26)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.save();
    canvas.clipPath(land);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFBCB788), Color(0xFFDEBC83), Color(0xFFA9AE75)],
        ).createShader(bounds),
    );
    for (final (world, far, near) in [
      (WorldId.iman, 0xFFACAAA9, 0xFFB5ABAC),
      (WorldId.exemplars, 0xFF889C67, 0xFFA2AE73),
      (WorldId.seerah, 0xFFD69570, 0xFFE9B17B),
      (WorldId.ibadah, 0xFF80A586, 0xFF9CB78A),
    ]) {
      final home = landmarks[world]!;
      final rx = w * .32;
      final ry = h * .24;
      final patch = Path()
        ..moveTo(home.dx - rx, home.dy)
        ..cubicTo(
          home.dx - rx,
          home.dy - ry * 1.65,
          home.dx + rx,
          home.dy - ry,
          home.dx + rx,
          home.dy,
        )
        ..cubicTo(
          home.dx + rx,
          home.dy + ry,
          home.dx - rx,
          home.dy + ry,
          home.dx - rx,
          home.dy,
        )
        ..close();
      art.fill(patch, far);
      art.oval(home.dx, home.dy + h * .015, rx * 1.74, ry * 1.04, near);
      for (final (dx, dy, length) in [
        (-.74, -.13, .24),
        (-.63, .47, .27),
        (.53, .34, .25),
        (.55, -.41, .20),
      ]) {
        final x = home.dx + rx * dx;
        final y = home.dy + ry * dy;
        art.line(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + rx * length / 2, y - 8, x + rx * length, y),
          0x55FFF0BA,
          1.5,
        );
      }
    }

    final creek = Path()
      ..moveTo(w * .55, h * .23)
      ..cubicTo(w * .40, h * .38, w * .63, h * .49, w * .54, h * .63)
      ..cubicTo(w * .47, h * .78, w * .56, h * .87, w * .47, h * 1.04);
    final creekWidth = (w * .040).clamp(13.0, 36.0);
    art.line(creek, 0xFF687F6C, creekWidth + 8);
    art.line(creek, 0xFFDFCC8F, creekWidth + 4);
    art.line(creek, 0xFF6EA9A0, creekWidth);
    art.line(creek.shift(const Offset(-2, 1)), 0xFF99C3A7, creekWidth * .52);
    final water = creek.computeMetrics().single;
    for (final fraction in [.26, .37, .59, .76, .90, .96]) {
      final p = water.getTangentForOffset(water.length * fraction)!.position;
      art.line(
        Path()
          ..moveTo(p.dx - 4, p.dy)
          ..lineTo(p.dx + 3, p.dy - 3),
        0xB3F0F1BF,
        1.5,
      );
    }

    for (final world in [
      WorldId.iman,
      WorldId.exemplars,
      WorldId.seerah,
      WorldId.ibadah,
    ]) {
      final end = landmarks[world]!;
      final start = crossroads;
      final trail = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(
          start.dx + (end.dx - start.dx) * .44,
          start.dy,
          end.dx - (end.dx - start.dx) * .34,
          end.dy + h * .14,
          end.dx,
          end.dy,
        );
      final hero = world == WorldId.ibadah;
      art.line(trail, hero ? 0xFF866740 : 0x80836D4C, hero ? 15 : 11);
      art.line(trail, hero ? 0xFFF9D48F : 0xFFE4CA91, hero ? 11 : 8);
      final walk = trail.computeMetrics().single;
      for (var d = 14.0; d < walk.length - 12; d += hero ? 18 : 24) {
        final p = walk.getTangentForOffset(d)!.position;
        art.oval(p.dx, p.dy, hero ? 6 : 4, 2.7, 0x807F684B);
      }
    }
    art.oval(crossroads.dx, crossroads.dy + 2, 74, 27, 0x95645638);
    art.oval(crossroads.dx, crossroads.dy, 71, 24, 0xFFE2BA78);
    art.oval(crossroads.dx, crossroads.dy - 2, 58, 17, 0xFFF1D49A);

    for (final (x, y, scale) in [
      (.034, .42, .78),
      (.095, .39, .55),
      (.38, .40, .48),
      (.64, .36, .60),
      (.89, .36, .72),
      (.96, .42, .94),
      (.037, .65, .75),
      (.37, .69, .51),
      (.69, .61, .50),
      (.97, .67, .85),
      (.024, .95, 1.12),
      (.14, .92, .67),
      (.31, .96, .76),
      (.59, .95, .89),
      (.84, .96, .66),
      (.965, .93, 1.17),
    ]) {
      _cypress(art, w * x, h * y, scale);
    }

    for (final (x, y) in [
      (.055, .49),
      (.092, .75),
      (.19, .87),
      (.29, .87),
      (.40, .83),
      (.62, .77),
      (.74, .88),
      (.91, .82),
      (.93, .52),
      (.66, .48),
      (.34, .51),
      (.48, .96),
      (.54, .55),
      (.08, .969),
      (.91, .97),
    ]) {
      art.oval(w * x, h * y, 11, 4, 0x6988674E);
      art.oval(w * x - 2, h * y - 2, 7, 4, 0xA5F3D5A0);
      art.oval(w * x + 7, h * y + 4, 4, 2, 0x807E6C50);
    }
    canvas.restore();
    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds.deflate(6), const Radius.circular(20)),
      Paint()
        ..color = const Color(0x90FFF0C4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(ExplorerLandscape oldDelegate) =>
      oldDelegate.crossroads != crossroads ||
      !WorldId.values.every(
        (world) => oldDelegate.landmarks[world] == landmarks[world],
      );
}

class ExplorerLandmarkArt extends CustomPainter {
  const ExplorerLandmarkArt(this.world);

  final WorldId world;

  @override
  void paint(Canvas canvas, Size size) {
    if (world == WorldId.ibadah) {
      const WorshipLandmarkPainter(
        WorshipLandmark.fountain,
        accent: true,
      ).paint(canvas, size);
      return;
    }
    canvas.save();
    canvas.scale(size.width / 190, size.height / 143);
    final art = _Ink(canvas);
    switch (world) {
      case WorldId.iman:
        _observatory(art);
      case WorldId.seerah:
        _canyon(art);
      case WorldId.exemplars:
        _orchard(art);
      case WorldId.ibadah:
        break;
    }
    canvas.restore();
  }

  // A fictional stargazing tower. The previews depict places without lessons.
  void _observatory(_Ink art) {
    art.oval(94, 122, 169, 30, 0x49625769);
    art.oval(94, 116, 160, 28, 0xFF817889);
    art.oval(94, 110, 155, 23, 0xFFC7B6AC);
    art.polygon([(13, 108), (36, 73), (53, 64), (59, 99)], 0xFF897F94);
    art.polygon([(22, 104), (38, 78), (53, 64), (44, 99)], 0xFFADA1A5);
    art.polygon([(123, 107), (142, 73), (159, 61), (177, 106)], 0xFF958299);
    art.polygon([(142, 101), (159, 61), (165, 96)], 0xFFC0A7AA);
    art.round(52, 97, 86, 14, 3, 0xFF827184);
    art.polygon([(63, 44), (123, 44), (119, 100), (66, 100)], 0xFFC2A5AC);
    art.polygon([(102, 45), (123, 44), (119, 100), (103, 100)], 0xFF967F98);
    art.round(60, 43, 65, 8, 3, 0xFFEED1B6);
    art.fill(
      Path()
        ..moveTo(62, 44)
        ..quadraticBezierTo(66, 20, 93, 13)
        ..quadraticBezierTo(121, 20, 123, 44)
        ..close(),
      0xFF615A80,
    );
    art.line(
      Path()
        ..moveTo(74, 39)
        ..quadraticBezierTo(80, 24, 93, 16),
      0xFFAD98A7,
      2.5,
    );
    art.fill(
      Path()
        ..moveTo(81, 101)
        ..lineTo(81, 86)
        ..quadraticBezierTo(81, 72, 93, 66)
        ..quadraticBezierTo(105, 73, 105, 86)
        ..lineTo(105, 101)
        ..close(),
      0xFF655575,
    );
    art.oval(93, 57, 7, 8, 0xFFFFE09F);
    art.round(74, 98, 42, 5, 2, 0xFFF1D0B6);
    art.round(69, 103, 52, 5, 2, 0xFFD5B4AD);
    art.star(93, 11, 8, 0xFFFFE4A9);
    art.star(43, 47, 7, 0xFFF9E0B1);
    art.star(145, 35, 9, 0xFFFFE8B6);
    art.star(158, 50, 4, 0xFFFFE3BD);
  }

  void _canyon(_Ink art) {
    art.oval(94, 123, 174, 25, 0x4C8D6349);
    art.oval(94, 116, 169, 25, 0xFFD79A68);
    art.oval(93, 111, 161, 21, 0xFFF2C28B);
    art.polygon([
      (19, 103),
      (29, 54),
      (50, 37),
      (77, 38),
      (82, 55),
      (73, 112),
    ], 0xFFAD6151);
    art.polygon([
      (19, 103),
      (29, 54),
      (50, 37),
      (53, 58),
      (46, 108),
    ], 0xFFD88F68);
    art.polygon([
      (112, 110),
      (109, 67),
      (121, 48),
      (143, 44),
      (163, 55),
      (175, 106),
    ], 0xFFAB6251);
    art.polygon([
      (121, 108),
      (121, 68),
      (143, 44),
      (163, 55),
      (153, 106),
    ], 0xFFD48B63);
    art.fill(
      Path()
        ..moveTo(64, 88)
        ..lineTo(59, 46)
        ..lineTo(75, 28)
        ..lineTo(112, 27)
        ..lineTo(132, 48)
        ..lineTo(124, 91)
        ..lineTo(111, 91)
        ..cubicTo(112, 50, 81, 47, 79, 90)
        ..close(),
      0xFFB66953,
    );
    art.fill(
      Path()
        ..moveTo(63, 77)
        ..lineTo(59, 46)
        ..lineTo(75, 28)
        ..lineTo(112, 27)
        ..lineTo(132, 48)
        ..lineTo(119, 57)
        ..quadraticBezierTo(99, 37, 77, 53)
        ..close(),
      0xFFE9A577,
    );
    art.line(
      Path()
        ..moveTo(24, 82)
        ..lineTo(47, 73)
        ..lineTo(70, 77),
      0xFFE7A67E,
      2,
    );
    art.line(
      Path()
        ..moveTo(119, 74)
        ..lineTo(144, 66)
        ..lineTo(167, 78),
      0xFFE8A37B,
      2,
    );
    art.line(
      Path()
        ..moveTo(111, 119)
        ..cubicTo(126, 103, 85, 108, 94, 87),
      0xFFFFDF9F,
      5,
    );
    art.oval(34, 108, 12, 5, 0xFF9D7253);
    art.oval(154, 112, 17, 6, 0xFFB4805B);
  }

  void _orchard(_Ink art) {
    art.oval(95, 125, 172, 25, 0x4F50674D);
    art.oval(95, 117, 165, 25, 0xFF82926A);
    art.oval(95, 112, 160, 21, 0xFFBBC08B);
    _cypress(art, 35, 111, 1.42);
    _cypress(art, 151, 115, 1.64);
    art.fill(
      Path()
        ..moveTo(84, 116)
        ..quadraticBezierTo(90, 86, 73, 60)
        ..lineTo(84, 58)
        ..lineTo(95, 78)
        ..lineTo(109, 50)
        ..lineTo(120, 57)
        ..quadraticBezierTo(100, 80, 102, 115)
        ..close(),
      0xFF805E47,
    );
    art.line(
      Path()
        ..moveTo(89, 113)
        ..quadraticBezierTo(97, 89, 81, 63),
      0xFFB68860,
      4,
    );
    for (final (x, y, w, h, color) in [
      (53.0, 55.0, 61.0, 38.0, 0xFF536F53),
      (132.0, 55.0, 63.0, 41.0, 0xFF577552),
      (98.0, 66.0, 96.0, 32.0, 0xFF62805A),
      (89.0, 39.0, 81.0, 50.0, 0xFF708C60),
      (67.0, 37.0, 55.0, 26.0, 0xFF91A672),
      (119.0, 36.0, 57.0, 31.0, 0xFF859C6A),
      (90.0, 24.0, 43.0, 23.0, 0xFFA6B780),
    ]) {
      art.oval(x, y, w, h, color);
    }
    for (final (x, y) in [
      (49.0, 54.0),
      (69.0, 43.0),
      (93.0, 55.0),
      (111.0, 46.0),
      (133.0, 53.0),
    ]) {
      art.oval(x, y, 6, 8, 0xFFFFD091);
      art.oval(x - 1, y - 3, 3, 3, 0xFFFFE8AA);
    }
    art.round(62, 105, 63, 9, 3, 0xFFAD8866);
    art.round(64, 103, 59, 5, 2, 0xFFF1D1A2);
  }

  @override
  bool shouldRepaint(ExplorerLandmarkArt oldDelegate) =>
      oldDelegate.world != world;
}

void _cypress(_Ink art, double x, double y, double scale) {
  art.oval(x + 3, y, 25 * scale, 7 * scale, 0x45735641);
  art.round(
    x - 1.4 * scale,
    y - 14 * scale,
    3 * scale,
    14 * scale,
    1,
    0xFF806449,
  );
  art.fill(
    Path()
      ..moveTo(x, y - 43 * scale)
      ..cubicTo(
        x - 19 * scale,
        y - 18 * scale,
        x - 12 * scale,
        y - 7 * scale,
        x,
        y - 7 * scale,
      )
      ..cubicTo(
        x + 13 * scale,
        y - 7 * scale,
        x + 16 * scale,
        y - 19 * scale,
        x,
        y - 43 * scale,
      )
      ..close(),
    0xFF537655,
  );
  art.line(
    Path()
      ..moveTo(x - 4 * scale, y - 13 * scale)
      ..quadraticBezierTo(
        x - 11 * scale,
        y - 20 * scale,
        x - 2 * scale,
        y - 36 * scale,
      ),
    0xFF92A772,
    2 * scale,
  );
}

class _Ink {
  _Ink(this.canvas);

  final Canvas canvas;
  final Paint _paint = Paint()..strokeCap = StrokeCap.round;

  void fill(Path path, int color) {
    canvas.drawPath(
      path,
      _paint
        ..color = Color(color)
        ..style = PaintingStyle.fill,
    );
  }

  void line(Path path, int color, double width) {
    canvas.drawPath(
      path,
      _paint
        ..color = Color(color)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  void oval(double x, double y, double w, double h, int color) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: w, height: h),
      _paint
        ..color = Color(color)
        ..style = PaintingStyle.fill,
    );
  }

  void round(double x, double y, double w, double h, double radius, int color) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        Radius.circular(radius),
      ),
      _paint
        ..color = Color(color)
        ..style = PaintingStyle.fill,
    );
  }

  void polygon(List<(double, double)> points, int color) {
    fill(
      Path()..addPolygon([for (final (x, y) in points) Offset(x, y)], true),
      color,
    );
  }

  void star(double x, double y, double radius, int color) {
    polygon([
      for (var i = 0; i < 8; i++)
        (
          x + math.sin(i * math.pi / 4) * radius * (i.isEven ? .76 : .29),
          y + math.cos(i * math.pi / 4) * radius * (i.isEven ? 1 : .29),
        ),
    ], color);
  }
}
