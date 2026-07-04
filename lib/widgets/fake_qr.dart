import 'package:flutter/material.dart';

/// Deterministic pseudo-QR for the access prototype — not a scannable code.
class FakeQr extends StatelessWidget {
  const FakeQr({super.key, required this.seed, this.size = 200});

  final int seed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _QrPainter(seed),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.seed);

  final int seed;
  static const _modules = 25;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF0B1F23);
    final cell = size.width / _modules;
    var state = seed * 2654435761 % 0xFFFFFFFF;

    for (var y = 0; y < _modules; y++) {
      for (var x = 0; x < _modules; x++) {
        if (_inFinder(x, y)) continue;
        state = (state * 1103515245 + 12345) & 0x7FFFFFFF;
        if (state % 100 < 46) {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell + 0.5, cell + 0.5),
            paint,
          );
        }
      }
    }

    for (final origin in const [Offset(0, 0), Offset(18, 0), Offset(0, 18)]) {
      _drawFinder(canvas, origin * cell, cell, paint);
    }
  }

  bool _inFinder(int x, int y) =>
      (x < 8 && y < 8) || (x > 16 && y < 8) || (x < 8 && y > 16);

  void _drawFinder(Canvas canvas, Offset o, double cell, Paint paint) {
    final outer = Rect.fromLTWH(o.dx, o.dy, cell * 7, cell * 7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(outer, Radius.circular(cell * 1.6)),
      Paint()
        ..color = paint.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(o.dx + cell * 2, o.dy + cell * 2, cell * 3, cell * 3),
        Radius.circular(cell * 0.8),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) => oldDelegate.seed != seed;
}
