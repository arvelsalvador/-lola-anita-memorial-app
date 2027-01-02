import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';

/// Circular botanical memorial crest for Nanay Anita:
/// optional curved `• SA MAHAL NA ALAALA •` header arc, double thin olive &
/// champagne rings, delicate white lily on the left, olive branch on the right,
/// and an interlocking calligraphic `NA` monogram in the center.
///
/// Used full-size (with [arcText]) on the splash screen and in [compact] mode
/// (centered emblem without the outer arc text, with slightly boosted strokes)
/// as the app's main brand icon in the top bar and About card.
class MemorialCrest extends StatefulWidget {
  const MemorialCrest({
    super.key,
    required this.size,
    this.arcText,
    this.compact = false,
  });

  final double size;
  final String? arcText;
  final bool compact;

  @override
  State<MemorialCrest> createState() => _MemorialCrestState();
}

class _MemorialCrestState extends State<MemorialCrest> {
  List<TextPainter>? _chars;
  double _totalWidth = 0;
  double _glyphHeight = 0;
  String? _cachedText;

  void _layoutArcText() {
    final text = widget.compact ? null : widget.arcText;
    if (text == null || text.isEmpty) {
      _disposeChars();
      _cachedText = null;
      _totalWidth = 0;
      _glyphHeight = 0;
      return;
    }
    if (_chars != null && _cachedText == text) return;
    _disposeChars();

    const style = TextStyle(
      fontFamily: 'Inter',
      fontSize: 11.2,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.4,
      color: AppColors.sage,
      height: 1.0,
    );

    final chars = <TextPainter>[];
    var totalWidth = 0.0;
    var maxH = 0.0;
    for (final rune in text.runes) {
      final tp = TextPainter(
        text: TextSpan(text: String.fromCharCode(rune), style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      chars.add(tp);
      totalWidth += tp.width;
      if (tp.height > maxH) maxH = tp.height;
    }

    _chars = chars;
    _totalWidth = totalWidth;
    _glyphHeight = maxH;
    _cachedText = text;
  }

  void _disposeChars() {
    if (_chars != null) {
      for (final tp in _chars!) {
        tp.dispose();
      }
      _chars = null;
    }
  }

  @override
  void dispose() {
    _disposeChars();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _layoutArcText();
    final canvasSize = widget.compact
        ? const Size(186, 186)
        : const Size(240, 240);
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: FittedBox(
          fit: BoxFit.contain,
          child: CustomPaint(
            size: canvasSize,
            painter: _MemorialCrestPainter(
              chars: _chars ?? const [],
              totalWidth: _totalWidth,
              glyphHeight: _glyphHeight,
              compact: widget.compact,
            ),
          ),
        ),
      ),
    );
  }
}

class _MemorialCrestPainter extends CustomPainter {
  const _MemorialCrestPainter({
    required this.chars,
    required this.totalWidth,
    required this.glyphHeight,
    required this.compact,
  });

  final List<TextPainter> chars;
  final double totalWidth;
  final double glyphHeight;
  final bool compact;

  static const _olive = Color(0xFF4F5E49);
  static const _oliveLight = Color(0xFF8A9477);
  static const _berryFill = Color(0xFFA9A685);
  static const _champagne = Color(0xFFC4B89B);

  double get _strokeScale => compact ? 1.55 : 1.0;

  @override
  void paint(Canvas canvas, Size size) {
    const cx = 120.0;
    const cy = 132.0;

    if (compact) {
      canvas.save();
      // Center the wreath + lily + olive branch inside the 186×186 compact box.
      canvas.translate(-24.0, -38.5);
    } else if (chars.isNotEmpty) {
      _drawCurvedArcText(canvas, cx, cy);
    }

    _drawWreathRings(canvas, cx, cy);
    _drawLeftLily(canvas);
    _drawRightOliveBranch(canvas);
    _drawMonogramNA(canvas);

    if (compact) {
      canvas.restore();
    }
  }

  void _drawCurvedArcText(Canvas canvas, double cx, double cy) {
    const arcRadius = 96.0;
    const dotGap = 10.0;
    const dotRadius = 2.1;

    final dotAngle = totalWidth / arcRadius / 2 + dotGap / arcRadius;
    final dotPaint = Paint()..color = _olive;

    for (final sign in const [-1.0, 1.0]) {
      canvas.drawCircle(
        Offset(
          cx + arcRadius * math.sin(sign * dotAngle),
          cy - arcRadius * math.cos(dotAngle),
        ),
        dotRadius,
        dotPaint,
      );
    }

    var offset = -totalWidth / 2;
    for (final tp in chars) {
      final w = tp.width;
      final angle = (offset + w / 2) / arcRadius;
      final x = cx + arcRadius * math.sin(angle);
      final y = cy - arcRadius * math.cos(angle);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      tp.paint(canvas, Offset(-w / 2, -glyphHeight / 2));
      canvas.restore();
      offset += w;
    }
  }

  void _drawWreathRings(Canvas canvas, double cx, double cy) {
    final outerRect = Rect.fromCircle(center: Offset(cx, cy), radius: 74);
    final innerRect = Rect.fromCircle(center: Offset(cx, cy), radius: 68.5);

    final outerPaint = Paint()
      ..color = _olive.withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25 * _strokeScale
      ..strokeCap = StrokeCap.round;

    final innerPaint = Paint()
      ..color = _champagne.withValues(alpha: 0.90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0 * _strokeScale
      ..strokeCap = StrokeCap.round;

    // Upper arc between the lily and the olive branch.
    canvas.drawArc(outerRect, -2.30, 1.18, false, outerPaint);
    canvas.drawArc(innerRect, -2.26, 1.12, false, innerPaint);

    // Lower-right sweeping down to lower-left arc.
    canvas.drawArc(outerRect, -0.18, 2.54, false, outerPaint);
    canvas.drawArc(innerRect, -0.14, 2.46, false, innerPaint);
  }

  void _drawLeftLily(Canvas canvas) {
    final stroke = Paint()
      ..color = _olive
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05 * _strokeScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leafFill = Paint()
      ..color = _oliveLight.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill;

    final petalFill = Paint()
      ..color = AppColors.paper
      ..style = PaintingStyle.fill;

    // Main curved stem following the lower-left circle edge.
    final stem = Path()
      ..moveTo(74, 188)
      ..cubicTo(60, 174, 52, 152, 54, 122);
    canvas.drawPath(stem, stroke);

    // Slender foliage leaves branching from the stem.
    void drawLeaf(Offset base, Offset tip, Offset ctrl1, Offset ctrl2) {
      final path = Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(ctrl1.dx, ctrl1.dy, tip.dx, tip.dy)
        ..quadraticBezierTo(ctrl2.dx, ctrl2.dy, base.dx, base.dy)
        ..close();
      canvas.drawPath(path, leafFill);
      canvas.drawPath(path, stroke);
    }

    drawLeaf(
      const Offset(66, 178),
      const Offset(34, 158),
      const Offset(47, 174),
      const Offset(54, 161),
    );
    drawLeaf(
      const Offset(58, 162),
      const Offset(32, 140),
      const Offset(42, 156),
      const Offset(48, 144),
    );
    drawLeaf(
      const Offset(65, 176),
      const Offset(68, 144),
      const Offset(61, 160),
      const Offset(72, 158),
    );
    drawLeaf(
      const Offset(56, 150),
      const Offset(66, 128),
      const Offset(56, 138),
      const Offset(66, 140),
    );

    // Closed lily bud branching left from the stem.
    final budStem = Path()
      ..moveTo(54, 146)
      ..quadraticBezierTo(46, 141, 42, 135);
    canvas.drawPath(budStem, stroke);

    final bud = Path()
      ..moveTo(43, 136)
      ..cubicTo(35, 133, 29, 125, 31, 118)
      ..cubicTo(38, 121, 44, 128, 43, 136)
      ..close();
    canvas.drawPath(bud, petalFill);
    canvas.drawPath(bud, stroke);

    // Open 6-petal white lily centered at (57, 108).
    const center = Offset(57, 108);
    void drawPetal(double angleDeg, double length, double width) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angleDeg * math.pi / 180);
      final p = Path()
        ..moveTo(0, 0)
        ..cubicTo(
          width * 0.45,
          -length * 0.30,
          width * 0.48,
          -length * 0.72,
          0,
          -length,
        )
        ..cubicTo(
          -width * 0.48,
          -length * 0.72,
          -width * 0.45,
          -length * 0.30,
          0,
          0,
        )
        ..close();
      canvas.drawPath(p, petalFill);
      canvas.drawPath(p, stroke);

      if (!compact) {
        canvas.drawLine(
          const Offset(0, -3),
          Offset(0, -length * 0.62),
          Paint()
            ..color = _olive.withValues(alpha: 0.45)
            ..strokeWidth = 0.7
            ..strokeCap = StrokeCap.round,
        );
      }
      canvas.restore();
    }

    // Back petals first
    drawPetal(-58, 22, 13);
    drawPetal(54, 21, 13);
    drawPetal(175, 20, 12);
    // Front petals
    drawPetal(-4, 24, 14);
    drawPetal(-118, 22, 13);
    drawPetal(116, 22, 13);

    // Delicate stamens in the center
    final stamenPaint = Paint()
      ..color = _olive
      ..strokeWidth = 0.8 * _strokeScale
      ..strokeCap = StrokeCap.round;
    final antherPaint = Paint()..color = _berryFill;
    for (final tip in const [Offset(-4, -9), Offset(2, -10), Offset(6, -5)]) {
      canvas.drawLine(center, center + tip, stamenPaint);
      canvas.drawCircle(center + tip, 1.35 * _strokeScale, antherPaint);
    }
  }

  void _drawRightOliveBranch(Canvas canvas) {
    final stroke = Paint()
      ..color = _olive
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05 * _strokeScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leafFill = Paint()
      ..color = _oliveLight.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;

    final berryFill = Paint()
      ..color = _berryFill
      ..style = PaintingStyle.fill;

    // Graceful upper-right stem hugging the outer circle.
    final stem = Path()
      ..moveTo(194, 124)
      ..cubicTo(192, 98, 178, 76, 152, 64);
    canvas.drawPath(stem, stroke);

    void drawOliveLeaf(Offset base, double angleDeg, double len, double w) {
      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.rotate(angleDeg * math.pi / 180);
      final p = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(w, -len * 0.48, 0, -len)
        ..quadraticBezierTo(-w, -len * 0.48, 0, 0)
        ..close();
      canvas.drawPath(p, leafFill);
      canvas.drawPath(p, stroke);
      if (!compact) {
        canvas.drawLine(
          Offset.zero,
          Offset(0, -len * 0.65),
          Paint()
            ..color = _olive.withValues(alpha: 0.45)
            ..strokeWidth = 0.7,
        );
      }
      canvas.restore();
    }

    drawOliveLeaf(const Offset(193, 114), 10, 21, 5.2);
    drawOliveLeaf(const Offset(190, 112), -36, 18, 4.8);

    drawOliveLeaf(const Offset(185, 96), -6, 20, 5.0);
    drawOliveLeaf(const Offset(180, 92), -68, 17, 4.6);

    drawOliveLeaf(const Offset(170, 77), -34, 20, 5.0);
    drawOliveLeaf(const Offset(166, 76), -94, 16, 4.5);

    drawOliveLeaf(const Offset(154, 65), -62, 18, 4.8);

    void drawBerry(Offset pos, double angleDeg) {
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angleDeg * math.pi / 180);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: 6.4,
        height: 8.6,
      );
      canvas.drawOval(rect, berryFill);
      canvas.drawOval(rect, stroke);
      canvas.restore();
    }

    drawBerry(const Offset(176, 98), -22);
    drawBerry(const Offset(170, 72), -48);
  }

  void _drawMonogramNA(Canvas canvas) {
    final fill = Paint()
      ..color = _olive
      ..style = PaintingStyle.fill;

    final thinStroke = Paint()
      ..color = _olive
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * _strokeScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // ── Calligraphic N (upper-left) ──────────────────────────────────
    canvas.drawLine(
      const Offset(88, 102),
      const Offset(99, 102),
      Paint()
        ..color = _olive
        ..strokeWidth = 1.9 * _strokeScale
        ..strokeCap = StrokeCap.round,
    );

    final nLeftStem = Path()
      ..moveTo(95, 102)
      ..lineTo(95, 134)
      ..cubicTo(95, 148, 88, 152, 81, 148);
    canvas.drawPath(nLeftStem, thinStroke);

    final nDiagonal = Path()
      ..moveTo(94, 102)
      ..lineTo(100.5, 102)
      ..lineTo(125.5, 139)
      ..lineTo(123.5, 144)
      ..lineTo(95, 106)
      ..close();
    canvas.drawPath(nDiagonal, fill);

    final nRightSwash = Path()
      ..moveTo(124.5, 142)
      ..lineTo(124.5, 112)
      ..cubicTo(124.5, 95, 136, 90, 145, 96);
    canvas.drawPath(
      nRightSwash,
      Paint()
        ..color = _olive
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.1 * _strokeScale
        ..strokeCap = StrokeCap.round,
    );

    // ── Calligraphic A (lower-right, interlocking) ───────────────────
    final aLeftLeg = Path()
      ..moveTo(138.5, 115)
      ..lineTo(122, 154)
      ..cubicTo(118, 163, 109, 166, 104, 162)
      ..cubicTo(100, 159, 101, 154, 105, 153);
    canvas.drawPath(aLeftLeg, thinStroke);

    final aRightLeg = Path()
      ..moveTo(137.5, 115)
      ..lineTo(141.5, 115)
      ..lineTo(157.5, 158)
      ..lineTo(151.0, 158)
      ..close();
    canvas.drawPath(aRightLeg, fill);

    canvas.drawLine(
      const Offset(147, 158),
      const Offset(161, 158),
      Paint()
        ..color = _olive
        ..strokeWidth = 2.0 * _strokeScale
        ..strokeCap = StrokeCap.round,
    );

    final aCrossbar = Path()
      ..moveTo(106, 149)
      ..cubicTo(118, 145, 132, 145, 148, 145.5);
    canvas.drawPath(
      aCrossbar,
      Paint()
        ..color = _olive
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9 * _strokeScale
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MemorialCrestPainter oldDelegate) {
    return oldDelegate.chars.length != chars.length ||
        oldDelegate.totalWidth != totalWidth ||
        oldDelegate.compact != compact;
  }
}
