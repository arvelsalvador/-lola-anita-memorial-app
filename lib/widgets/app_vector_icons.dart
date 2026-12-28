import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Shared stroke helper matching the app's clean 24×24 vector icon language.
Paint _iconStroke(Color color, double scale, {double width = 1.8}) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width * scale
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..isAntiAlias = true;

/// Crisp download-to-tray icon (zero MaterialIcons font dependency).
class AppDownloadIcon extends StatelessWidget {
  final double size;
  final Color color;

  const AppDownloadIcon({super.key, this.size = 18, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _DownloadIconPainter(color),
    );
  }
}

class _DownloadIconPainter extends CustomPainter {
  final Color color;
  const _DownloadIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final p = _iconStroke(color, s, width: 2.0);

    // Downward shaft + arrowhead.
    canvas.drawLine(Offset(12 * s, 3.5 * s), Offset(12 * s, 14.5 * s), p);
    final arrow = Path()
      ..moveTo(7.5 * s, 10.5 * s)
      ..lineTo(12 * s, 15.0 * s)
      ..lineTo(16.5 * s, 10.5 * s);
    canvas.drawPath(arrow, p);

    // Bottom tray.
    final tray = Path()
      ..moveTo(4.5 * s, 16.5 * s)
      ..lineTo(4.5 * s, 19.0 * s)
      ..arcToPoint(
        Offset(6.0 * s, 20.5 * s),
        radius: Radius.circular(1.5 * s),
        clockwise: false,
      )
      ..lineTo(18.0 * s, 20.5 * s)
      ..arcToPoint(
        Offset(19.5 * s, 19.0 * s),
        radius: Radius.circular(1.5 * s),
        clockwise: false,
      )
      ..lineTo(19.5 * s, 16.5 * s);
    canvas.drawPath(tray, p);
  }

  @override
  bool shouldRepaint(covariant _DownloadIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Crisp three-person siblings ("Kapatid") group icon.
class AppKapatidIcon extends StatelessWidget {
  final double size;
  final Color color;

  const AppKapatidIcon({super.key, this.size = 18, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _KapatidIconPainter(color),
    );
  }
}

class _KapatidIconPainter extends CustomPainter {
  final Color color;
  const _KapatidIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final p = _iconStroke(color, s, width: 1.75);

    // Center person head + shoulders.
    canvas.drawCircle(Offset(12 * s, 8.2 * s), 2.8 * s, p);
    final centerArc = Path()
      ..moveTo(7.2 * s, 18.8 * s)
      ..cubicTo(7.2 * s, 15.0 * s, 9.2 * s, 13.6 * s, 12.0 * s, 13.6 * s)
      ..cubicTo(14.8 * s, 13.6 * s, 16.8 * s, 15.0 * s, 16.8 * s, 18.8 * s);
    canvas.drawPath(centerArc, p);

    // Left sibling head + shoulder.
    canvas.drawCircle(Offset(5.5 * s, 10.2 * s), 2.0 * s, p);
    final leftArc = Path()
      ..moveTo(2.4 * s, 18.2 * s)
      ..quadraticBezierTo(3.0 * s, 14.8 * s, 6.2 * s, 14.5 * s);
    canvas.drawPath(leftArc, p);

    // Right sibling head + shoulder.
    canvas.drawCircle(Offset(18.5 * s, 10.2 * s), 2.0 * s, p);
    final rightArc = Path()
      ..moveTo(21.6 * s, 18.2 * s)
      ..quadraticBezierTo(21.0 * s, 14.8 * s, 17.8 * s, 14.5 * s);
    canvas.drawPath(rightArc, p);
  }

  @override
  bool shouldRepaint(covariant _KapatidIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Crisp diagonal double-headed expand icon (↗ ↙) for memory card photo badges.
class AppExpandIcon extends StatelessWidget {
  final double size;
  final Color color;

  const AppExpandIcon({super.key, this.size = 15, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ExpandIconPainter(color),
    );
  }
}

class _ExpandIconPainter extends CustomPainter {
  final Color color;
  const _ExpandIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final p = _iconStroke(color, s, width: 2.2);

    // Diagonal stem.
    canvas.drawLine(Offset(5.5 * s, 18.5 * s), Offset(18.5 * s, 5.5 * s), p);

    // Top-right arrowhead.
    final topRight = Path()
      ..moveTo(12.5 * s, 5.5 * s)
      ..lineTo(18.5 * s, 5.5 * s)
      ..lineTo(18.5 * s, 11.5 * s);
    canvas.drawPath(topRight, p);

    // Bottom-left arrowhead.
    final bottomLeft = Path()
      ..moveTo(11.5 * s, 18.5 * s)
      ..lineTo(5.5 * s, 18.5 * s)
      ..lineTo(5.5 * s, 12.5 * s);
    canvas.drawPath(bottomLeft, p);
  }

  @override
  bool shouldRepaint(covariant _ExpandIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Crisp pointing/dragging hand vector illustration with a subtle touch ring
/// at the index fingertip — renders identically on web, Android, and iOS.
class AppPointingHandIcon extends StatelessWidget {
  final double size;
  final Color color;
  final Color fillColor;

  const AppPointingHandIcon({
    super.key,
    this.size = 44,
    required this.color,
    this.fillColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _PointingHandPainter(color: color, fillColor: fillColor),
    );
  }
}

class _PointingHandPainter extends CustomPainter {
  final Color color;
  final Color fillColor;

  const _PointingHandPainter({required this.color, required this.fillColor});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 32.0;

    // Soft touch ripple ring around the index fingertip.
    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * s;
    canvas.drawCircle(Offset(14.5 * s, 6.2 * s), 5.2 * s, ringPaint);
    canvas.drawCircle(
      Offset(14.5 * s, 6.2 * s),
      2.4 * s,
      Paint()..color = color.withValues(alpha: 0.20),
    );

    // Hand silhouette path (index finger extended, curled fingers + thumb).
    final hand = Path()
      // Start at left base of index finger
      ..moveTo(12.6 * s, 14.2 * s)
      ..lineTo(12.6 * s, 6.4 * s)
      ..arcToPoint(
        Offset(16.4 * s, 6.4 * s),
        radius: Radius.circular(1.9 * s),
        clockwise: true,
      )
      ..lineTo(16.4 * s, 13.0 * s)
      // Middle knuckle bump
      ..arcToPoint(
        Offset(19.6 * s, 13.6 * s),
        radius: Radius.circular(1.7 * s),
        clockwise: true,
      )
      // Ring knuckle bump
      ..arcToPoint(
        Offset(22.6 * s, 14.8 * s),
        radius: Radius.circular(1.6 * s),
        clockwise: true,
      )
      // Pinky knuckle bump
      ..arcToPoint(
        Offset(25.2 * s, 16.6 * s),
        radius: Radius.circular(1.5 * s),
        clockwise: true,
      )
      // Right palm down to wrist
      ..lineTo(25.2 * s, 21.4 * s)
      ..cubicTo(25.2 * s, 25.8 * s, 22.0 * s, 28.4 * s, 17.6 * s, 28.4 * s)
      ..lineTo(14.8 * s, 28.4 * s)
      ..cubicTo(11.4 * s, 28.4 * s, 9.2 * s, 26.2 * s, 7.6 * s, 22.8 * s)
      // Thumb reaching left-up
      ..lineTo(5.6 * s, 18.8 * s)
      ..arcToPoint(
        Offset(8.9 * s, 16.4 * s),
        radius: Radius.circular(1.9 * s),
        clockwise: true,
      )
      ..lineTo(12.6 * s, 18.8 * s)
      ..close();

    // Soft drop shadow for legibility on any backdrop.
    canvas.drawShadow(hand, Colors.black.withValues(alpha: 0.25), 3.0 * s, true);

    // Crisp warm-white fill + sage outline.
    canvas.drawPath(hand, Paint()..color = fillColor);
    canvas.drawPath(hand, _iconStroke(color, s, width: 2.0));
  }

  @override
  bool shouldRepaint(covariant _PointingHandPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.fillColor != fillColor;
}

/// Vector icon kinds for the interactive guide modal circles (zero font reliance).
enum AppGuideGlyph {
  pages,
  abuloy,
  search,
  filter,
  play,
  drag,
  tree,
  zoom,
  quote,
  mail,
  forum,
  heart,
  help,
}

class AppGuideVectorIcon extends StatelessWidget {
  final AppGuideGlyph glyph;
  final double size;
  final Color color;

  const AppGuideVectorIcon({
    super.key,
    required this.glyph,
    this.size = 19,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GuideGlyphPainter(glyph: glyph, color: color),
    );
  }
}

class _GuideGlyphPainter extends CustomPainter {
  final AppGuideGlyph glyph;
  final Color color;

  const _GuideGlyphPainter({required this.glyph, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final p = _iconStroke(color, s, width: 1.8);

    switch (glyph) {
      case AppGuideGlyph.pages:
        // Compass circle + diamond needle.
        canvas.drawCircle(Offset(12 * s, 12 * s), 9.0 * s, p);
        final needle = Path()
          ..moveTo(15.6 * s, 8.4 * s)
          ..lineTo(13.6 * s, 13.6 * s)
          ..lineTo(8.4 * s, 15.6 * s)
          ..lineTo(10.4 * s, 10.4 * s)
          ..close();
        canvas.drawPath(needle, p);

      case AppGuideGlyph.abuloy:
        // Gift / heart gesture.
        final heart = Path()
          ..moveTo(12 * s, 19.5 * s)
          ..cubicTo(5.5 * s, 14.8 * s, 3.5 * s, 11.2 * s, 3.5 * s, 8.4 * s)
          ..arcToPoint(
            Offset(12 * s, 7.6 * s),
            radius: Radius.circular(4.4 * s),
            clockwise: true,
          )
          ..arcToPoint(
            Offset(20.5 * s, 8.4 * s),
            radius: Radius.circular(4.4 * s),
            clockwise: true,
          )
          ..cubicTo(20.5 * s, 11.2 * s, 18.5 * s, 14.8 * s, 12 * s, 19.5 * s)
          ..close();
        canvas.drawPath(heart, p);

      case AppGuideGlyph.search:
        canvas.drawCircle(Offset(10.5 * s, 10.5 * s), 6.2 * s, p);
        canvas.drawLine(Offset(15.2 * s, 15.2 * s), Offset(20.0 * s, 20.0 * s), p);

      case AppGuideGlyph.filter:
        canvas.drawLine(Offset(4 * s, 7 * s), Offset(20 * s, 7 * s), p);
        canvas.drawLine(Offset(7 * s, 12 * s), Offset(17 * s, 12 * s), p);
        canvas.drawLine(Offset(10 * s, 17 * s), Offset(14 * s, 17 * s), p);

      case AppGuideGlyph.play:
        canvas.drawCircle(Offset(12 * s, 12 * s), 9.0 * s, p);
        final tri = Path()
          ..moveTo(10.0 * s, 8.5 * s)
          ..lineTo(16.2 * s, 12.0 * s)
          ..lineTo(10.0 * s, 15.5 * s)
          ..close();
        canvas.drawPath(tri, p);

      case AppGuideGlyph.drag:
        // 4-way pan arrows.
        canvas.drawLine(Offset(12 * s, 4 * s), Offset(12 * s, 20 * s), p);
        canvas.drawLine(Offset(4 * s, 12 * s), Offset(20 * s, 12 * s), p);
        for (final angle in [0.0, math.pi / 2, math.pi, -math.pi / 2]) {
          canvas.save();
          canvas.translate(12 * s, 12 * s);
          canvas.rotate(angle);
          final tip = Path()
            ..moveTo(-2.4 * s, -5.8 * s)
            ..lineTo(0, -8.2 * s)
            ..lineTo(2.4 * s, -5.8 * s);
          canvas.drawPath(tip, p);
          canvas.restore();
        }

      case AppGuideGlyph.tree:
        // Root node branching to two child nodes.
        canvas.drawCircle(Offset(12 * s, 5.5 * s), 2.4 * s, p);
        canvas.drawCircle(Offset(6.5 * s, 18.0 * s), 2.4 * s, p);
        canvas.drawCircle(Offset(17.5 * s, 18.0 * s), 2.4 * s, p);
        canvas.drawLine(Offset(12 * s, 8.0 * s), Offset(12 * s, 12.2 * s), p);
        canvas.drawLine(Offset(6.5 * s, 12.2 * s), Offset(17.5 * s, 12.2 * s), p);
        canvas.drawLine(Offset(6.5 * s, 12.2 * s), Offset(6.5 * s, 15.5 * s), p);
        canvas.drawLine(Offset(17.5 * s, 12.2 * s), Offset(17.5 * s, 15.5 * s), p);

      case AppGuideGlyph.zoom:
        canvas.drawCircle(Offset(10.5 * s, 10.5 * s), 6.2 * s, p);
        canvas.drawLine(Offset(15.2 * s, 15.2 * s), Offset(20.0 * s, 20.0 * s), p);
        canvas.drawLine(Offset(8.0 * s, 10.5 * s), Offset(13.0 * s, 10.5 * s), p);
        canvas.drawLine(Offset(10.5 * s, 8.0 * s), Offset(10.5 * s, 13.0 * s), p);

      case AppGuideGlyph.quote:
        // Two rounded quote marks.
        final q1 = RRect.fromRectAndRadius(
          Rect.fromLTWH(5.0 * s, 7.5 * s, 5.2 * s, 5.2 * s),
          Radius.circular(1.4 * s),
        );
        final q2 = RRect.fromRectAndRadius(
          Rect.fromLTWH(13.8 * s, 7.5 * s, 5.2 * s, 5.2 * s),
          Radius.circular(1.4 * s),
        );
        canvas.drawRRect(q1, p);
        canvas.drawRRect(q2, p);
        canvas.drawLine(Offset(10.2 * s, 12.7 * s), Offset(8.2 * s, 16.5 * s), p);
        canvas.drawLine(Offset(19.0 * s, 12.7 * s), Offset(17.0 * s, 16.5 * s), p);

      case AppGuideGlyph.mail:
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(3.5 * s, 6.0 * s, 17.0 * s, 12.0 * s),
          Radius.circular(2.0 * s),
        );
        canvas.drawRRect(rect, p);
        final flap = Path()
          ..moveTo(4.2 * s, 7.0 * s)
          ..lineTo(12.0 * s, 13.0 * s)
          ..lineTo(19.8 * s, 7.0 * s);
        canvas.drawPath(flap, p);

      case AppGuideGlyph.forum:
        final bubble = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(3.5 * s, 4.5 * s, 17.0 * s, 12.5 * s),
              Radius.circular(3.0 * s),
            ),
          );
        canvas.drawPath(bubble, p);
        canvas.drawLine(Offset(8.0 * s, 17.0 * s), Offset(6.0 * s, 20.2 * s), p);
        canvas.drawLine(Offset(7.5 * s, 9.5 * s), Offset(16.5 * s, 9.5 * s), p);
        canvas.drawLine(Offset(7.5 * s, 13.0 * s), Offset(13.5 * s, 13.0 * s), p);

      case AppGuideGlyph.heart:
        final h = Path()
          ..moveTo(12 * s, 19.2 * s)
          ..cubicTo(5.8 * s, 14.8 * s, 4.0 * s, 11.4 * s, 4.0 * s, 8.8 * s)
          ..arcToPoint(
            Offset(12 * s, 8.0 * s),
            radius: Radius.circular(4.2 * s),
            clockwise: true,
          )
          ..arcToPoint(
            Offset(20.0 * s, 8.8 * s),
            radius: Radius.circular(4.2 * s),
            clockwise: true,
          )
          ..cubicTo(20.0 * s, 11.4 * s, 18.2 * s, 14.8 * s, 12 * s, 19.2 * s)
          ..close();
        canvas.drawPath(h, p);

      case AppGuideGlyph.help:
        canvas.drawCircle(Offset(12 * s, 12 * s), 9.0 * s, p);
        final qMark = Path()
          ..moveTo(9.5 * s, 9.5 * s)
          ..arcToPoint(
            Offset(14.5 * s, 9.5 * s),
            radius: Radius.circular(2.5 * s),
            clockwise: true,
          )
          ..quadraticBezierTo(14.5 * s, 11.6 * s, 12.0 * s, 12.5 * s)
          ..lineTo(12.0 * s, 13.8 * s);
        canvas.drawPath(qMark, p);
        canvas.drawCircle(
          Offset(12.0 * s, 16.8 * s),
          0.9 * s,
          Paint()..color = color,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _GuideGlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}
