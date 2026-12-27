import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Thin-stroke (`1.65px` in a 24×24 box) vector icons for the top bar,
/// matching the sleek outline weight of the header design rather than
/// Material's heavier filled/thick glyphs.
class TopBarBookIcon extends StatelessWidget {
  final double size;
  final Color color;

  const TopBarBookIcon({
    super.key,
    this.size = 22,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _BookOpenPainter(color),
    );
  }
}

class TopBarGlobeIcon extends StatelessWidget {
  final double size;
  final Color color;

  const TopBarGlobeIcon({
    super.key,
    this.size = 22,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GlobePainter(color),
    );
  }
}

class TopBarMenuIcon extends StatelessWidget {
  final double size;
  final Color color;

  const TopBarMenuIcon({
    super.key,
    this.size = 22,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MenuPainter(color),
    );
  }
}

Paint _strokePaint(Color color, double scale) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = 1.65 * scale
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..isAntiAlias = true;

/// Crisp outline open-book icon (two empty rounded pages meeting at a spine).
class _BookOpenPainter extends CustomPainter {
  final Color color;

  const _BookOpenPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = _strokePaint(color, s);

    // Center spine (dead-centered vertically at y = 12.0 with the other icons).
    canvas.drawLine(Offset(12 * s, 6.5 * s), Offset(12 * s, 20.0 * s), paint);

    // Left page + right page outer outline (exact quarter-circle arcs at the
    // spine so every horizontal/vertical junction is C1-smooth).
    final path = Path()
      // Bottom-left outer corner.
      ..moveTo(3.7 * s, 17.5 * s)
      ..arcToPoint(
        Offset(2.5 * s, 16.3 * s),
        radius: Radius.circular(1.2 * s),
        clockwise: true,
      )
      ..lineTo(2.5 * s, 5.2 * s)
      ..arcToPoint(
        Offset(3.7 * s, 4.0 * s),
        radius: Radius.circular(1.2 * s),
        clockwise: true,
      )
      ..lineTo(9.5 * s, 4.0 * s)
      ..arcToPoint(
        Offset(12.0 * s, 6.5 * s),
        radius: Radius.circular(2.5 * s),
        clockwise: true,
      )
      // Right page top edge.
      ..arcToPoint(
        Offset(14.5 * s, 4.0 * s),
        radius: Radius.circular(2.5 * s),
        clockwise: true,
      )
      ..lineTo(20.3 * s, 4.0 * s)
      ..arcToPoint(
        Offset(21.5 * s, 5.2 * s),
        radius: Radius.circular(1.2 * s),
        clockwise: true,
      )
      ..lineTo(21.5 * s, 16.3 * s)
      ..arcToPoint(
        Offset(20.3 * s, 17.5 * s),
        radius: Radius.circular(1.2 * s),
        clockwise: true,
      )
      ..lineTo(14.5 * s, 17.5 * s)
      ..arcToPoint(
        Offset(12.0 * s, 20.0 * s),
        radius: Radius.circular(2.5 * s),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(9.5 * s, 17.5 * s),
        radius: Radius.circular(2.5 * s),
        clockwise: false,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BookOpenPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Thin-stroke wireframe globe: outer circle, inner meridian oval, and two
/// evenly spaced latitude lines.
class _GlobePainter extends CustomPainter {
  final Color color;

  const _GlobePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = _strokePaint(color, s);
    final center = Offset(12 * s, 12 * s);
    const r = 9.5;

    // Outer circle.
    canvas.drawCircle(center, r * s, paint);

    // Center meridian oval.
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 8.4 * s, height: (r * 2) * s),
      paint,
    );

    // Two horizontal latitude lines splitting the globe into three equal bands.
    const dy = 3.2;
    final dx = math.sqrt(r * r - dy * dy);
    canvas.drawLine(
      Offset((12 - dx) * s, (12 - dy) * s),
      Offset((12 + dx) * s, (12 - dy) * s),
      paint,
    );
    canvas.drawLine(
      Offset((12 - dx) * s, (12 + dy) * s),
      Offset((12 + dx) * s, (12 + dy) * s),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _GlobePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Three crisp, evenly spaced thin horizontal menu lines.
class _MenuPainter extends CustomPainter {
  final Color color;

  const _MenuPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = _strokePaint(color, s);

    for (final y in const [6.5, 12.0, 17.5]) {
      canvas.drawLine(Offset(3.5 * s, y * s), Offset(20.5 * s, y * s), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MenuPainter oldDelegate) =>
      oldDelegate.color != color;
}
