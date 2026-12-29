import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Thin-stroke (`1.75px` in a 24×24 box) vector navigation icons:
///   0 = Tahanan (peaked-roof home with doorway)
///   1 = Galeri (image frame with sun & mountain)
///   2 = Pamilya (two-person family silhouette)
///   3 = Mga Salita (clean speech bubble)
///   4 = Pakikiramay (outlined flame)
class NavBarIcon extends StatelessWidget {
  final int index;
  final double size;
  final Color color;

  const NavBarIcon({
    super.key,
    required this.index,
    this.size = 23,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final painter = switch (index) {
      0 => _HomeNavPainter(color),
      1 => _GalleryNavPainter(color),
      2 => _UsersNavPainter(color),
      3 => _SpeechBubbleNavPainter(color),
      _ => _FlameNavPainter(color),
    };

    return CustomPaint(
      size: Size.square(size),
      painter: painter,
    );
  }
}

Paint _navStroke(Color color, double scale) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = 1.75 * scale
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..isAntiAlias = true;

/// Clean peaked-roof house outline with centered rounded-top doorway.
class _HomeNavPainter extends CustomPainter {
  final Color color;

  const _HomeNavPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = _navStroke(color, s);

    // Unified house silhouette: peaked roof meeting straight walls.
    final house = Path()
      ..moveTo(4.2 * s, 10.6 * s)
      ..lineTo(11.3 * s, 4.1 * s)
      ..quadraticBezierTo(12.0 * s, 3.5 * s, 12.7 * s, 4.1 * s)
      ..lineTo(19.8 * s, 10.6 * s)
      ..quadraticBezierTo(20.2 * s, 11.0 * s, 20.2 * s, 11.6 * s)
      ..lineTo(20.2 * s, 19.3 * s)
      ..arcToPoint(
        Offset(19.0 * s, 20.5 * s),
        radius: Radius.circular(1.2 * s),
        clockwise: true,
      )
      ..lineTo(5.0 * s, 20.5 * s)
      ..arcToPoint(
        Offset(3.8 * s, 19.3 * s),
        radius: Radius.circular(1.2 * s),
        clockwise: true,
      )
      ..lineTo(3.8 * s, 11.6 * s)
      ..quadraticBezierTo(3.8 * s, 11.0 * s, 4.2 * s, 10.6 * s)
      ..close();
    canvas.drawPath(house, paint);

    // Centered doorway with softly arched top.
    final door = Path()
      ..moveTo(9.7 * s, 20.5 * s)
      ..lineTo(9.7 * s, 14.8 * s)
      ..arcToPoint(
        Offset(11.0 * s, 13.5 * s),
        radius: Radius.circular(1.3 * s),
        clockwise: true,
      )
      ..lineTo(13.0 * s, 13.5 * s)
      ..arcToPoint(
        Offset(14.3 * s, 14.8 * s),
        radius: Radius.circular(1.3 * s),
        clockwise: true,
      )
      ..lineTo(14.3 * s, 20.5 * s);
    canvas.drawPath(door, paint);
  }

  @override
  bool shouldRepaint(covariant _HomeNavPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Single rounded photo frame with sun circle and mountain peak.
class _GalleryNavPainter extends CustomPainter {
  final Color color;

  const _GalleryNavPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = _navStroke(color, s);

    // Outer rounded square frame.
    canvas.drawRRect(
      RRect.fromLTRBR(
        3.0 * s,
        3.0 * s,
        21.0 * s,
        21.0 * s,
        Radius.circular(2.8 * s),
      ),
      paint,
    );

    // Upper-left sun/moon circle.
    canvas.drawCircle(Offset(8.5 * s, 8.5 * s), 1.6 * s, paint);

    // Mountain ridge rising from bottom-left to a right-of-center peak.
    final mountain = Path()
      ..moveTo(5.5 * s, 20.6 * s)
      ..lineTo(13.6 * s, 12.1 * s)
      ..quadraticBezierTo(14.4 * s, 11.2 * s, 15.3 * s, 12.0 * s)
      ..lineTo(20.8 * s, 16.8 * s);
    canvas.drawPath(mountain, paint);
  }

  @override
  bool shouldRepaint(covariant _GalleryNavPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Two-person family silhouette outline (front figure + second figure behind).
class _UsersNavPainter extends CustomPainter {
  final Color color;

  const _UsersNavPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = _navStroke(color, s);

    // Front person head + shoulders.
    canvas.drawCircle(Offset(9.5 * s, 7.5 * s), 3.2 * s, paint);
    final frontShoulders = Path()
      ..moveTo(3.0 * s, 20.5 * s)
      ..cubicTo(3.0 * s, 16.4 * s, 5.8 * s, 14.2 * s, 9.5 * s, 14.2 * s)
      ..cubicTo(13.2 * s, 14.2 * s, 16.0 * s, 16.4 * s, 16.0 * s, 20.5 * s);
    canvas.drawPath(frontShoulders, paint);

    // Second person partial head arc + right shoulder.
    canvas.drawArc(
      Rect.fromCircle(center: Offset(15.0 * s, 7.5 * s), radius: 3.1 * s),
      -math.pi * 0.42,
      math.pi * 0.84,
      false,
      paint,
    );
    final backShoulder = Path()
      ..moveTo(16.2 * s, 14.5 * s)
      ..cubicTo(19.0 * s, 15.0 * s, 21.0 * s, 17.2 * s, 21.0 * s, 20.5 * s);
    canvas.drawPath(backShoulder, paint);
  }

  @override
  bool shouldRepaint(covariant _UsersNavPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Clean rounded speech bubble with bottom-left tail and quote marks inside.
class _SpeechBubbleNavPainter extends CustomPainter {
  final Color color;

  const _SpeechBubbleNavPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = _navStroke(color, s);

    final ovalRect = Rect.fromCircle(
      center: Offset(12.3 * s, 11.5 * s),
      radius: 8.2 * s,
    );
    const startAngle = 152 * math.pi / 180;
    const sweepAngle = 316 * math.pi / 180;

    final bubble = Path()
      ..moveTo(4.0 * s, 20.0 * s)
      ..arcTo(ovalRect, startAngle, sweepAngle, false)
      ..close();
    canvas.drawPath(bubble, paint);

    // Subtle double quotation marks centered inside the bubble.
    final dotFill = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final tailStroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45 * s
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (final cx in [10.3 * s, 14.2 * s]) {
      canvas.drawCircle(Offset(cx, 10.6 * s), 1.1 * s, dotFill);
      final tail = Path()
        ..moveTo(cx + 0.7 * s, 10.8 * s)
        ..quadraticBezierTo(cx + 0.8 * s, 13.0 * s, cx - 0.6 * s, 13.7 * s);
      canvas.drawPath(tail, tailStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _SpeechBubbleNavPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Outlined memorial candle with teardrop flame for Pakikiramay.
class _FlameNavPainter extends CustomPainter {
  final Color color;

  const _FlameNavPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = _navStroke(color, s);

    // Teardrop flame resting above the candle.
    final flame = Path()
      ..moveTo(12.0 * s, 2.8 * s)
      ..cubicTo(14.5 * s, 5.4 * s, 15.2 * s, 7.2 * s, 15.2 * s, 8.7 * s)
      ..cubicTo(15.2 * s, 10.5 * s, 13.8 * s, 11.7 * s, 12.0 * s, 11.7 * s)
      ..cubicTo(10.2 * s, 11.7 * s, 8.8 * s, 10.5 * s, 8.8 * s, 8.7 * s)
      ..cubicTo(8.8 * s, 7.2 * s, 9.5 * s, 5.4 * s, 12.0 * s, 2.8 * s)
      ..close();
    canvas.drawPath(flame, paint);

    // Rounded rectangular candle body below the flame.
    canvas.drawRRect(
      RRect.fromLTRBR(
        7.3 * s,
        12.4 * s,
        16.7 * s,
        21.0 * s,
        Radius.circular(1.6 * s),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _FlameNavPainter oldDelegate) =>
      oldDelegate.color != color;
}
