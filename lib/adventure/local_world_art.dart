import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../content/curriculum.dart';
import 'world_explorer_art.dart';

enum LocalLandmark {
  observatory,
  garden,
  bridge,
  arch,
  crossing,
  oasis,
  orchard,
  library,
  scrolls,
}

class LocalWorldLandscape extends CustomPainter {
  const LocalWorldLandscape(this.world, this.trail);

  final WorldId world;
  final List<Offset> trail;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = _Ink(canvas);
    final (sky, haze, land, edge, path, light) = switch (world) {
      WorldId.iman => (
        0xFF85B8C6,
        0xFFF6ECC3,
        0xFF7EAF9E,
        0xFF537C72,
        0xFFE6D5A4,
        0xFFF5E7B6,
      ),
      WorldId.seerah => (
        0xFFE4A796,
        0xFFFFE6AA,
        0xFFDCAB73,
        0xFFAB7754,
        0xFFF1CD90,
        0xFFFFDF9D,
      ),
      WorldId.exemplars => (
        0xFFAB92AF,
        0xFFF9D6A8,
        0xFFADB078,
        0xFF7C7256,
        0xFFE6C78F,
        0xFFF3DAA0,
      ),
      WorldId.ibadah => throw StateError('Worship uses its existing landscape'),
    };
    final bounds = Offset.zero & size;
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, .34, .52, 1],
          colors: [Color(sky), Color(haze), Color(land), Color(land)],
        ).createShader(bounds),
    );
    final sun = Offset(w * .72, h * .13);
    ink.oval(sun.dx, sun.dy, 72, 72, 0x45FFF3CB);
    ink.oval(sun.dx, sun.dy, 54, 54, 0xFFFFE9B8);
    for (final (x, y, width) in [
      (.13, .12, 63.0),
      (.40, .065, 48.0),
      (.88, .09, 79.0),
    ]) {
      ink.oval(w * x, h * y, width, 8, 0xA2FFF4D7);
      ink.oval(w * x + 8, h * y - 5, width * .58, 9, 0xA2FFF4D7);
    }

    // Background terrain follows the frame. Props and trails use screen units.
    canvas.save();
    canvas.scale(w / 1000, h / 620);
    switch (world) {
      case WorldId.iman:
        _faith(ink);
      case WorldId.seerah:
        _seerah(ink);
      case WorldId.exemplars:
        _exemplars(ink);
      case WorldId.ibadah:
        break;
    }
    canvas.restore();

    final walk = Path()..moveTo(trail.first.dx, trail.first.dy);
    for (var i = 1; i < trail.length; i++) {
      final a = trail[i - 1];
      final b = trail[i];
      walk.cubicTo(
        a.dx + (b.dx - a.dx) * .55,
        a.dy,
        b.dx,
        b.dy + h * .105,
        b.dx,
        b.dy,
      );
    }
    ink.stroke(walk, edge, 17);
    ink.stroke(walk, path, 13);
    ink.stroke(walk.shift(const Offset(0, -2)), light, 6);
    final length = walk.computeMetrics().single;
    for (var d = 20.0; d < length.length - 8; d += 19) {
      final at = length.getTangentForOffset(d)!.position;
      ink.oval(at.dx, at.dy, 5, 2.8, 0x717A614B);
    }
    final start = trail.first;
    ink.oval(start.dx, start.dy + 3, 73, 25, 0x80554943);
    ink.oval(start.dx, start.dy, 70, 23, edge);
    ink.oval(start.dx, start.dy - 2, 63, 20, path);

    final trees = switch (world) {
      WorldId.iman => 0xFF4A8172,
      WorldId.seerah => 0xFF718451,
      _ => 0xFF636E4E,
    };
    for (final (x, y, scale) in [
      (.043, .42, .56),
      (.105, .39, .63),
      (.88, .40, .63),
      (.971, .47, .80),
      (.04, .65, .80),
      (.952, .65, .64),
      (.07, .93, 1.00),
      (.15, .963, .56),
      (.42, .98, .80),
      (.86, .961, .66),
      (.959, .93, .91),
    ]) {
      final px = w * x;
      final py = h * y;
      ink.oval(px + 3, py + 1, 25 * scale, 7 * scale, 0x43745943);
      if (world == WorldId.seerah) {
        _palm(ink, px, py, scale);
      } else {
        _tree(ink, px, py, scale, trees, world == WorldId.exemplars);
      }
    }
    for (final (x, y) in [
      (.052, .51),
      (.114, .60),
      (.22, .91),
      (.36, .90),
      (.50, .92),
      (.58, .46),
      (.64, .95),
      (.70, .82),
      (.89, .80),
      (.935, .53),
      (.94, .86),
    ]) {
      ink.oval(w * x, h * y, 9, 4, 0x68645A49);
      ink.oval(w * x - 2, h * y - 2, 7, 4, light);
      ink.oval(w * x + 5, h * y + 4, 4, 2.5, path);
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds.deflate(6), const Radius.circular(19)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0x8FFFF0C5),
    );
  }

  void _faith(_Ink ink) {
    ink.polygon([
      (0, 235),
      (0, 151),
      (117, 75),
      (212, 145),
      (321, 70),
      (371, 115),
      (480, 40),
      (607, 155),
      (695, 105),
      (790, 154),
      (913, 79),
      (1000, 128),
      (1000, 250),
    ], 0xFF8BA8B4);
    ink.polygon([
      (353, 128),
      (480, 40),
      (583, 134),
      (511, 101),
      (484, 113),
      (455, 95),
    ], 0xFFDFE5D7);
    ink.polygon([(478, 42), (511, 101), (583, 134)], 0xFFBCD0CD);
    ink.polygon([
      (836, 146),
      (913, 79),
      (978, 116),
      (931, 109),
      (915, 121),
      (894, 112),
    ], 0xFFC7D9D3);
    ink.fill(
      Path()
        ..moveTo(0, 189)
        ..cubicTo(170, 127, 321, 247, 494, 192)
        ..cubicTo(700, 139, 811, 226, 1000, 171)
        ..lineTo(1000, 620)
        ..lineTo(0, 620)
        ..close(),
      0xFF78AA9C,
    );
    ink.fill(
      Path()
        ..moveTo(0, 349)
        ..cubicTo(200, 245, 375, 360, 625, 271)
        ..quadraticBezierTo(861, 179, 1000, 267)
        ..lineTo(1000, 620)
        ..lineTo(0, 620)
        ..close(),
      0xFF9DBB9B,
    );
    final water = Path()
      ..moveTo(577, 159)
      ..cubicTo(493, 243, 694, 279, 563, 380)
      ..cubicTo(449, 468, 559, 512, 525, 630);
    ink.stroke(water, 0xFF678F83, 115);
    ink.stroke(water, 0xFFD1DAB0, 102);
    ink.stroke(water, 0xFF68AAAD, 87);
    ink.stroke(water.shift(const Offset(8, 0)), 0xFFA3CDC1, 49);
    for (final (x, y) in [
      (568.0, 248.0),
      (598.0, 315.0),
      (527.0, 416.0),
      (527.0, 550.0),
      (541.0, 590.0),
    ]) {
      ink.stroke(
        Path()
          ..moveTo(x - 11, y + 3)
          ..quadraticBezierTo(x, y - 5, x + 13, y),
        0xBDEAF1C9,
        2.5,
      );
    }
  }

  void _seerah(_Ink ink) {
    ink.polygon([
      (0, 226),
      (0, 147),
      (99, 139),
      (124, 87),
      (224, 86),
      (249, 137),
      (349, 140),
      (384, 199),
      (536, 184),
      (605, 110),
      (734, 108),
      (780, 151),
      (883, 155),
      (914, 113),
      (1000, 107),
      (1000, 290),
    ], 0xFFB78077);
    ink.polygon([
      (0, 238),
      (0, 180),
      (104, 170),
      (138, 117),
      (206, 113),
      (240, 164),
      (331, 168),
      (388, 244),
      (632, 242),
      (681, 169),
      (776, 166),
      (807, 203),
      (909, 203),
      (1000, 155),
      (1000, 282),
    ], 0xFFC98974);
    ink.fill(
      Path()
        ..moveTo(0, 244)
        ..cubicTo(240, 156, 319, 303, 585, 254)
        ..quadraticBezierTo(779, 210, 1000, 237)
        ..lineTo(1000, 620)
        ..lineTo(0, 620)
        ..close(),
      0xFFE1A674,
    );
    ink.fill(
      Path()
        ..moveTo(0, 368)
        ..cubicTo(212, 293, 376, 339, 590, 395)
        ..cubicTo(759, 435, 852, 300, 1000, 307)
        ..lineTo(1000, 620)
        ..lineTo(0, 620)
        ..close(),
      0xFFF0BC82,
    );
    ink.fill(
      Path()
        ..moveTo(0, 588)
        ..cubicTo(276, 421, 328, 567, 621, 524)
        ..quadraticBezierTo(908, 438, 1000, 484)
        ..lineTo(1000, 620)
        ..lineTo(0, 620)
        ..close(),
      0xFFDA9C6C,
    );
    for (final (x, y) in [
      (21.0, 421.0),
      (720.0, 358.0),
      (90.0, 528.0),
      (760.0, 557.0),
    ]) {
      ink.stroke(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 108, y - 22, x + 195, y - 4),
        0xA0FFDEA7,
        3.2,
      );
    }
  }

  void _exemplars(_Ink ink) {
    ink.fill(
      Path()
        ..moveTo(0, 191)
        ..cubicTo(210, 62, 274, 221, 492, 160)
        ..cubicTo(752, 84, 855, 185, 1000, 132)
        ..lineTo(1000, 620)
        ..lineTo(0, 620)
        ..close(),
      0xFF967D9F,
    );
    ink.fill(
      Path()
        ..moveTo(0, 254)
        ..cubicTo(170, 131, 306, 156, 493, 223)
        ..cubicTo(654, 276, 806, 147, 1000, 197)
        ..lineTo(1000, 620)
        ..lineTo(0, 620)
        ..close(),
      0xFFAE96A7,
    );
    ink.fill(
      Path()
        ..moveTo(0, 297)
        ..cubicTo(212, 161, 343, 298, 566, 283)
        ..quadraticBezierTo(861, 196, 1000, 245)
        ..lineTo(1000, 620)
        ..lineTo(0, 620)
        ..close(),
      0xFFA9AD7A,
    );
    ink.fill(
      Path()
        ..moveTo(0, 428)
        ..cubicTo(200, 354, 361, 408, 645, 350)
        ..quadraticBezierTo(819, 304, 1000, 337)
        ..lineTo(1000, 620)
        ..lineTo(0, 620)
        ..close(),
      0xFFBDC08A,
    );
    ink.fill(
      Path()
        ..moveTo(0, 528)
        ..cubicTo(191, 431, 419, 530, 611, 511)
        ..quadraticBezierTo(810, 456, 1000, 479)
        ..lineTo(1000, 620)
        ..lineTo(0, 620)
        ..close(),
      0xFFA3A973,
    );
    for (final (x, y) in [
      (28.0, 330.0),
      (712.0, 310.0),
      (50.0, 503.0),
      (746.0, 460.0),
    ]) {
      for (var row = 0; row < 2; row++) {
        final offset = row * 17.0;
        ink.stroke(
          Path()
            ..moveTo(x, y + offset)
            ..quadraticBezierTo(x + 100, y + offset - 26, x + 227, y + offset),
          0x80838762,
          2.5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(LocalWorldLandscape oldDelegate) =>
      world != oldDelegate.world || !listEquals(trail, oldDelegate.trail);
}

class LocalLandmarkArt extends CustomPainter {
  const LocalLandmarkArt(this.landmark);

  final LocalLandmark landmark;

  @override
  void paint(Canvas canvas, Size size) {
    final fromExplorer = switch (landmark) {
      LocalLandmark.observatory => WorldId.iman,
      LocalLandmark.arch => WorldId.seerah,
      LocalLandmark.orchard => WorldId.exemplars,
      _ => null,
    };
    if (fromExplorer != null) {
      ExplorerLandmarkArt(fromExplorer).paint(canvas, size);
      return;
    }
    canvas.save();
    canvas.scale(size.width / 180, size.height / 128);
    final ink = _Ink(canvas);
    ink.oval(90, 110, 164, 27, 0x4A5E5946);
    switch (landmark) {
      case LocalLandmark.garden:
        _garden(ink);
      case LocalLandmark.bridge:
        _bridge(ink);
      case LocalLandmark.crossing:
        _crossing(ink);
      case LocalLandmark.oasis:
        _oasis(ink);
      case LocalLandmark.library:
        _library(ink);
      case LocalLandmark.scrolls:
        _scrolls(ink);
      case LocalLandmark.observatory:
      case LocalLandmark.arch:
      case LocalLandmark.orchard:
        break;
    }
    canvas.restore();
  }

  void _garden(_Ink ink) {
    ink.oval(91, 105, 160, 35, 0xFF5F8F80);
    ink.oval(91, 99, 152, 32, 0xFFB5CB9C);
    _tree(ink, 42, 95, 1.12, 0xFF528B77, false);
    _tree(ink, 137, 94, 1.25, 0xFF669E80, false);
    ink.oval(91, 96, 75, 22, 0xFF487F81);
    ink.oval(91, 94, 73, 21, 0xFFEBDEAB);
    ink.oval(91, 94, 60, 15, 0xFF74B8BC);
    ink.stroke(
      Path()
        ..moveTo(76, 95)
        ..quadraticBezierTo(89, 91, 102, 94),
      0xFFDAF4DC,
      2,
    );
    for (final (x, y) in [
      (47.0, 101.0),
      (56.0, 105.0),
      (114.0, 112.0),
      (136.0, 102.0),
    ]) {
      ink.oval(x, y, 8, 4, 0xFF768B6F);
      ink.oval(x - 2, y - 3, 5, 5, 0xFFF7C78E);
    }
  }

  void _bridge(_Ink ink) {
    ink.oval(90, 103, 158, 29, 0xFF7CAFAB);
    ink.oval(92, 99, 149, 21, 0xFFA0C6B2);
    ink.fill(
      Path()
        ..moveTo(19, 93)
        ..quadraticBezierTo(89, 30, 160, 93)
        ..lineTo(160, 108)
        ..lineTo(139, 108)
        ..quadraticBezierTo(89, 53, 41, 108)
        ..lineTo(19, 108)
        ..close(),
      0xFF68898B,
    );
    ink.stroke(
      Path()
        ..moveTo(19, 92)
        ..quadraticBezierTo(89, 30, 160, 92),
      0xFFEEE1B7,
      8,
    );
    ink.stroke(
      Path()
        ..moveTo(22, 73)
        ..quadraticBezierTo(90, 11, 158, 73),
      0xFFB1B9A3,
      4.5,
    );
    for (final (x, y) in [
      (24.0, 75.0),
      (56.0, 54.0),
      (90.0, 43.0),
      (124.0, 54.0),
      (156.0, 75.0),
    ]) {
      ink.box(x - 2, y - 4, 5, 21, 1.8, 0xFFF1DEAD);
    }
    ink.stroke(
      Path()
        ..moveTo(66, 107)
        ..quadraticBezierTo(90, 99, 116, 104),
      0xFFE8E9BD,
      2,
    );
  }

  void _crossing(_Ink ink) {
    ink.oval(90, 104, 158, 29, 0xFFBD865E);
    ink.oval(90, 98, 151, 24, 0xFFF4D099);
    ink.polygon([
      (49, 107),
      (59, 74),
      (72, 64),
      (103, 63),
      (119, 79),
      (124, 105),
    ], 0xFFAF765A);
    ink.polygon([
      (60, 86),
      (66, 59),
      (84, 40),
      (110, 43),
      (123, 60),
      (116, 86),
    ], 0xFFD29870);
    ink.polygon([
      (71, 62),
      (81, 41),
      (92, 23),
      (111, 37),
      (113, 63),
    ], 0xFFE7B083);
    ink.stroke(
      Path()
        ..moveTo(70, 66)
        ..lineTo(104, 64),
      0xFF99674F,
      2,
    );
    ink.stroke(
      Path()
        ..moveTo(60, 87)
        ..lineTo(109, 86),
      0xFFF4C08E,
      2,
    );
    ink.oval(35, 99, 15, 6, 0xFF9C785C);
    ink.oval(142, 105, 14, 6, 0xFFB2805E);
  }

  void _oasis(_Ink ink) {
    ink.oval(90, 105, 161, 37, 0xFFC99A69);
    ink.oval(90, 100, 155, 35, 0xFFEFD1A1);
    ink.oval(92, 95, 94, 26, 0xFF568D81);
    ink.oval(91, 93, 84, 21, 0xFF82B6A1);
    ink.stroke(
      Path()
        ..moveTo(65, 92)
        ..quadraticBezierTo(80, 88, 94, 90),
      0xFFDAEBC6,
      2,
    );
    _palm(ink, 49, 97, 1.65);
    _palm(ink, 132, 93, 1.28);
    ink.oval(114, 104, 13, 7, 0xFFAC8B66);
    ink.oval(125, 108, 7, 4, 0xFFF6DEAE);
  }

  void _library(_Ink ink) {
    ink.oval(90, 107, 165, 27, 0xFF857C63);
    ink.oval(90, 102, 152, 24, 0xFFC7AD8B);
    ink.box(34, 54, 112, 49, 4, 0xFFE1B986);
    ink.box(41, 55, 7, 45, 2, 0xFFF5D8A0);
    ink.box(119, 55, 24, 45, 2, 0xFFCCA776);
    ink.polygon([(22, 57), (71, 28), (106, 24), (155, 57)], 0xFF785C85);
    ink.polygon([
      (27, 52),
      (72, 27),
      (107, 23),
      (99, 31),
      (71, 35),
    ], 0xFFAF8FA3);
    ink.fill(
      Path()
        ..moveTo(75, 101)
        ..lineTo(75, 75)
        ..quadraticBezierTo(90, 51, 106, 75)
        ..lineTo(106, 101)
        ..close(),
      0xFF664F72,
    );
    ink.box(82, 80, 17, 20, 2, 0xFF927192);
    for (final x in [52.0, 121.0]) {
      ink.box(x, 69, 11, 16, 3, 0xFF9B7584);
      ink.box(x + 3, 72, 4, 9, 1, 0xFFFFE3A4);
    }
    ink.box(67, 100, 47, 5, 2, 0xFFFEE0A2);
    ink.box(61, 105, 59, 5, 2, 0xFFAA886F);
  }

  void _scrolls(_Ink ink) {
    ink.oval(90, 107, 158, 28, 0xFF9B8272);
    ink.oval(90, 101, 153, 24, 0xFFC3AB8F);
    _tree(ink, 37, 95, .95, 0xFF778356, true);
    ink.box(53, 68, 8, 35, 2, 0xFF8B6050);
    ink.box(120, 63, 8, 39, 2, 0xFF8B6050);
    ink.polygon([(37, 72), (63, 48), (145, 48), (130, 73)], 0xFFE1AD7A);
    ink.box(38, 72, 93, 9, 2, 0xFF795564);
    ink.polygon([(55, 69), (72, 53), (110, 53), (96, 70)], 0xFFF2D59B);
    ink.box(55, 65, 42, 5, 2.2, 0xFFFBE4B1);
    ink.stroke(
      Path()
        ..moveTo(77, 55)
        ..lineTo(67, 63),
      0xFFBE9B75,
      1.5,
    );
    ink.box(109, 49, 27, 9, 4.4, 0xFFFFDC9F);
    ink.box(119, 49, 4, 9, 1, 0xFF8A6080);
    ink.oval(135, 53.5, 6, 8, 0xFFD5A774);
  }

  @override
  bool shouldRepaint(LocalLandmarkArt oldDelegate) =>
      landmark != oldDelegate.landmark;
}

void _tree(_Ink ink, double x, double y, double scale, int color, bool fruit) {
  ink.box(
    x - 1.8 * scale,
    y - 18 * scale,
    4 * scale,
    18 * scale,
    1,
    0xFF8B7154,
  );
  ink.oval(x - 7 * scale, y - 21 * scale, 24 * scale, 21 * scale, color);
  ink.oval(x + 6 * scale, y - 22 * scale, 23 * scale, 24 * scale, color);
  ink.oval(
    x,
    y - 28 * scale,
    22 * scale,
    24 * scale,
    fruit ? 0xFFA4A96F : 0xFF92B89A,
  );
  if (fruit) {
    ink.oval(
      x - 9 * scale,
      y - 24 * scale,
      4.5 * scale,
      5.4 * scale,
      0xFFF8CE8D,
    );
    ink.oval(
      x + 7 * scale,
      y - 18 * scale,
      4.3 * scale,
      5.1 * scale,
      0xFFF5BC88,
    );
  }
}

void _palm(_Ink ink, double x, double y, double scale) {
  final top = Offset(x + scale * 6, y - scale * 32);
  ink.stroke(
    Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(x + scale * 2, y - scale * 19, top.dx, top.dy),
    0xFF906345,
    scale * 4,
  );
  for (final (dx, dy, color) in [
    (-19.0, -3.0, 0xFF63805B),
    (-13.0, -10.0, 0xFF7A935F),
    (0.0, -13.0, 0xFF889B66),
    (15.0, -9.0, 0xFF779061),
    (18.0, 2.0, 0xFF557654),
  ]) {
    ink.fill(
      Path()
        ..moveTo(top.dx, top.dy)
        ..quadraticBezierTo(
          top.dx + dx * scale / 2,
          top.dy + (dy - 7) * scale,
          top.dx + dx * scale,
          top.dy + dy * scale,
        )
        ..quadraticBezierTo(
          top.dx + dx * scale * .65,
          top.dy + (dy + 6) * scale,
          top.dx,
          top.dy,
        )
        ..close(),
      color,
    );
  }
}

class _Ink {
  _Ink(this.canvas);

  final Canvas canvas;
  final Paint _paint = Paint()
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void fill(Path path, int color) {
    canvas.drawPath(
      path,
      _paint
        ..color = Color(color)
        ..style = PaintingStyle.fill,
    );
  }

  void stroke(Path path, int color, double width) {
    canvas.drawPath(
      path,
      _paint
        ..color = Color(color)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  void polygon(List<(double, double)> vertices, int color) => fill(
    Path()..addPolygon([for (final (x, y) in vertices) Offset(x, y)], true),
    color,
  );

  void oval(double x, double y, double w, double h, int color) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: w, height: h),
      _paint
        ..color = Color(color)
        ..style = PaintingStyle.fill,
    );
  }

  void box(double x, double y, double w, double h, double radius, int color) {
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
}
