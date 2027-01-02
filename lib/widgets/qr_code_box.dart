import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:nanay_anita/core/utils/isolate_runner.dart';

/// Pure-Dart ISO/IEC 18004 QR Code renderer (Byte mode, ECC Level L,
/// Versions 1–5, up to 106 UTF-8 bytes) with zero external packages and
/// zero network dependencies.
///
/// Offloads Reed-Solomon error correction and matrix generation to
/// `Isolate.run` on native platforms (with an instant cache hit on repeat
/// builds and a loading spinner while computing).
class QrCodeBox extends StatefulWidget {
  final String data;
  final double size;
  final Color foregroundColor;
  final Color backgroundColor;

  const QrCodeBox({
    super.key,
    required this.data,
    this.size = 168,
    this.foregroundColor = Colors.black,
    this.backgroundColor = Colors.white,
  });

  @override
  State<QrCodeBox> createState() => _QrCodeBoxState();
}

class _QrCodeBoxState extends State<QrCodeBox> {
  List<List<bool>>? _matrix;

  @override
  void initState() {
    super.initState();
    _loadMatrix();
  }

  @override
  void didUpdateWidget(covariant QrCodeBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
      _loadMatrix();
    }
  }

  void _loadMatrix() {
    final data = widget.data;
    final cached = _QrEncoder.getCached(data);
    if (cached != null) {
      _matrix = cached;
      return;
    }
    _matrix = null;
    runInIsolate(() => _QrEncoder.encode(data)).then((matrix) {
      _QrEncoder.putCached(data, matrix);
      if (!mounted || widget.data != data) return;
      setState(() => _matrix = matrix);
    });
  }

  @override
  Widget build(BuildContext context) {
    final matrix = _matrix;
    if (matrix == null) {
      return SizedBox.square(
        dimension: widget.size,
        child: ColoredBox(
          color: widget.backgroundColor,
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: widget.foregroundColor,
              ),
            ),
          ),
        ),
      );
    }
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _QrMatrixPainter(
          matrix: matrix,
          foreground: widget.foregroundColor,
          background: widget.backgroundColor,
        ),
      ),
    );
  }
}

class _QrMatrixPainter extends CustomPainter {
  final List<List<bool>> matrix;
  final Color foreground;
  final Color background;

  const _QrMatrixPainter({
    required this.matrix,
    required this.foreground,
    required this.background,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);

    final n = matrix.length;
    if (n == 0) return;

    const quiet = 2; // Outer white card adds the remaining quiet-zone margin.
    final total = n + quiet * 2;
    final cell = size.width / total;
    final paint = Paint()..color = foreground;

    for (var r = 0; r < n; r++) {
      final row = matrix[r];
      for (var c = 0; c < n; c++) {
        if (row[c]) {
          canvas.drawRect(
            Rect.fromLTWH(
              (c + quiet) * cell,
              (r + quiet) * cell,
              cell + 0.35,
              cell + 0.35,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrMatrixPainter oldDelegate) =>
      oldDelegate.matrix != matrix ||
      oldDelegate.foreground != foreground ||
      oldDelegate.background != background;
}

/// Minimal standards-compliant QR encoder (Byte mode, ECC Level L, Mask 0).
class _QrEncoder {
  // (version, moduleCount, dataCodewords, ecCodewords, alignmentCenter)
  static const _versions = <(int, int, int, int, int?)>[
    (1, 21, 19, 7, null),
    (2, 25, 34, 10, 18),
    (3, 29, 55, 15, 22),
    (4, 33, 80, 20, 26),
    (5, 37, 108, 26, 30),
  ];

  // ISO/IEC 18004 Format Info for ECC Level L (01) + Mask 0 (000): 0x77C4.
  static const int _formatBits = 0x77C4;
  static final Map<String, List<List<bool>>> _cache = {};
  static const int _cacheLimit = 32;

  static List<List<bool>>? getCached(String text) => _cache[text];

  static void putCached(String text, List<List<bool>> matrix) {
    if (_cache.length >= _cacheLimit) _cache.clear();
    _cache[text] = matrix;
  }

  static List<List<bool>> encode(String text) {
    final cached = _cache[text];
    if (cached != null) return cached;
    var bytes = utf8.encode(text);
    if (bytes.length > 106) {
      bytes = bytes.sublist(0, 106);
    }

    // Pick smallest version that fits 4-bit mode + 8-bit length + payload.
    final spec = _versions.firstWhere(
      (v) => bytes.length + 2 <= v.$3,
      orElse: () => _versions.last,
    );
    final size = spec.$2;
    final dataCount = spec.$3;
    final ecCount = spec.$4;
    final alignCenter = spec.$5;

    // 1. Build bit stream: Byte mode (0100), 8-bit char count, payload bytes.
    final bits = <int>[];
    void pushBits(int value, int count) {
      for (var i = count - 1; i >= 0; i--) {
        bits.add((value >> i) & 1);
      }
    }

    pushBits(0x4, 4);
    pushBits(bytes.length, 8);
    for (final b in bytes) {
      pushBits(b, 8);
    }

    final totalDataBits = dataCount * 8;
    // Terminator (up to 4 zeros).
    for (var i = 0; i < 4 && bits.length < totalDataBits; i++) {
      bits.add(0);
    }
    // Pad to byte boundary.
    while (bits.length % 8 != 0) {
      bits.add(0);
    }

    final codewords = <int>[];
    for (var i = 0; i < bits.length; i += 8) {
      var byte = 0;
      for (var b = 0; b < 8; b++) {
        byte = (byte << 1) | bits[i + b];
      }
      codewords.add(byte);
    }
    // Pad codewords alternating 0xEC and 0x11.
    const padBytes = [0xEC, 0x11];
    var padIdx = 0;
    while (codewords.length < dataCount) {
      codewords.add(padBytes[padIdx % 2]);
      padIdx++;
    }

    // 2. Append Reed-Solomon error-correction codewords.
    final ec = _reedSolomon(codewords, ecCount);
    final allCodewords = [...codewords, ...ec];

    // 3. Allocate matrix & function-module mask.
    final grid = List.generate(size, (_) => List<bool>.filled(size, false));
    final isFunction = List.generate(
      size,
      (_) => List<bool>.filled(size, false),
    );

    void setFunc(int r, int c, bool dark) {
      if (r < 0 || r >= size || c < 0 || c >= size) return;
      grid[r][c] = dark;
      isFunction[r][c] = true;
    }

    void drawFinder(int top, int left) {
      for (var dr = -1; dr <= 7; dr++) {
        for (var dc = -1; dc <= 7; dc++) {
          final r = top + dr;
          final c = left + dc;
          if (r < 0 || r >= size || c < 0 || c >= size) continue;
          final inBorder =
              dr >= 0 &&
              dr <= 6 &&
              dc >= 0 &&
              dc <= 6 &&
              (dr == 0 || dr == 6 || dc == 0 || dc == 6);
          final inCore = dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4;
          setFunc(r, c, inBorder || inCore);
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(0, size - 7);
    drawFinder(size - 7, 0);

    // Alignment pattern (Versions 2–5).
    if (alignCenter != null) {
      for (var dr = -2; dr <= 2; dr++) {
        for (var dc = -2; dc <= 2; dc++) {
          final dark =
              dr.abs() == 2 || dc.abs() == 2 || (dr == 0 && dc == 0);
          setFunc(alignCenter + dr, alignCenter + dc, dark);
        }
      }
    }

    // Timing patterns.
    for (var i = 8; i < size - 8; i++) {
      setFunc(6, i, i.isEven);
      setFunc(i, 6, i.isEven);
    }

    // Dark module.
    setFunc(size - 8, 8, true);

    // Reserve format-info cells before placing data bits.
    for (var i = 0; i <= 8; i++) {
      if (!isFunction[8][i]) setFunc(8, i, false);
      if (!isFunction[i][8]) setFunc(i, 8, false);
    }
    for (var i = size - 8; i < size; i++) {
      if (!isFunction[8][i]) setFunc(8, i, false);
      if (!isFunction[i][8]) setFunc(i, 8, false);
    }

    // 4. Place data + EC bits in standard upward/downward 2-column zig-zag
    //    and apply Mask 0 ((r + c) % 2 == 0).
    var bitIndex = 0;
    final totalBits = allCodewords.length * 8;
    var upward = true;
    for (var right = size - 1; right >= 1; right -= 2) {
      if (right == 6) right = 5; // Skip vertical timing column.
      for (var step = 0; step < size; step++) {
        final r = upward ? (size - 1 - step) : step;
        for (var dx = 0; dx < 2; dx++) {
          final c = right - dx;
          if (isFunction[r][c]) continue;
          var dark = false;
          if (bitIndex < totalBits) {
            final cw = allCodewords[bitIndex >> 3];
            dark = ((cw >> (7 - (bitIndex & 7))) & 1) == 1;
            bitIndex++;
          }
          // Mask 0: invert when (r + c) is even.
          if ((r + c).isEven) dark = !dark;
          grid[r][c] = dark;
        }
      }
      upward = !upward;
    }

    // 5. Write 15-bit format info around finders.
    bool fmtBit(int i) => ((_formatBits >> i) & 1) == 1;
    // Top-left horizontal & vertical.
    for (var i = 0; i <= 5; i++) {
      grid[8][i] = fmtBit(14 - i);
    }
    grid[8][7] = fmtBit(8);
    grid[8][8] = fmtBit(7);
    grid[7][8] = fmtBit(6);
    for (var i = 9; i < 15; i++) {
      grid[14 - i][8] = fmtBit(14 - i);
    }
    // Bottom-left vertical & top-right horizontal.
    for (var i = 0; i < 7; i++) {
      grid[size - 1 - i][8] = fmtBit(14 - i);
    }
    for (var i = 0; i < 8; i++) {
      grid[8][size - 8 + i] = fmtBit(7 - i);
    }

    if (_cache.length >= _cacheLimit) _cache.clear();
    _cache[text] = grid;
    return grid;
  }

  /// GF(256) Reed-Solomon remainder with primitive polynomial 0x11D.
  static List<int> _reedSolomon(List<int> data, int degree) {
    var gen = <int>[1];
    var root = 1;
    for (var i = 0; i < degree; i++) {
      final next = List<int>.filled(gen.length + 1, 0);
      for (var j = 0; j < gen.length; j++) {
        next[j] ^= gen[j];
        next[j + 1] ^= _gfMul(gen[j], root);
      }
      gen = next;
      root = _gfMul(root, 2);
    }

    final rem = List<int>.filled(degree, 0);
    for (final b in data) {
      final factor = b ^ rem[0];
      for (var i = 0; i < degree - 1; i++) {
        rem[i] = rem[i + 1];
      }
      rem[degree - 1] = 0;
      for (var i = 0; i < degree; i++) {
        rem[i] ^= _gfMul(gen[i + 1], factor);
      }
    }
    return rem;
  }

  static int _gfMul(int a, int b) {
    var res = 0;
    var x = a;
    var y = b;
    while (y > 0) {
      if ((y & 1) != 0) res ^= x;
      x <<= 1;
      if ((x & 0x100) != 0) x ^= 0x11D;
      y >>= 1;
    }
    return res;
  }
}
