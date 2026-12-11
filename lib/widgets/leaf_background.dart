import 'package:flutter/material.dart';

/// Фон з м'яким градієнтом і листочками по кутках.
/// Колір листя береться з поточної сезонної теми.
class LeafBackground extends StatelessWidget {
  final Widget child;
  const LeafBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = scheme.primary;
    final bg = scheme.surface;

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.alphaBlend(color.withAlpha(22), bg),
                  bg,
                  Color.alphaBlend(color.withAlpha(34), bg),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _LeafPainter(color)),
          ),
        ),
        child,
      ],
    );
  }
}

class _LeafPainter extends CustomPainter {
  final Color color;
  _LeafPainter(this.color);

  void _leaf(Canvas c, Offset o, double angle, double len, Color col) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(angle);
    final w = len * 0.28;
    final p = Path()
      ..moveTo(0, 0)
      ..cubicTo(w * 1.3, -len * 0.25, w * 1.1, -len * 0.75, 0, -len)
      ..cubicTo(-w * 1.3, -len * 0.75, -w * 1.1, -len * 0.25, 0, 0);
    c.drawPath(p, Paint()..color = col);
    c.drawLine(
      Offset.zero,
      Offset(0, -len * 0.9),
      Paint()
        ..color = Colors.white.withAlpha(70)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );
    c.restore();
  }

  void _branch(Canvas c, Offset base, double angle, double len, int leaves,
      Color col) {
    c.save();
    c.translate(base.dx, base.dy);
    c.rotate(angle);
    c.drawLine(
      Offset.zero,
      Offset(0, -len),
      Paint()
        ..color = col
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
    for (var i = 0; i < leaves; i++) {
      final t = (i + 1) / leaves;
      final y = -len * t;
      final l = len * 0.32 * (1.1 - 0.4 * t);
      _leaf(c, Offset(0, y), -0.9, l, col);
      _leaf(c, Offset(0, y + len * 0.06), 0.9, l, col);
    }
    _leaf(c, Offset(0, -len), 0, len * 0.28, col);
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size s) {
    final a = color.withAlpha(48);
    final b = color.withAlpha(30);

    // м'які кола для глибини
    canvas.drawCircle(
        Offset(s.width * 0.9, s.height * 0.08), 90, Paint()..color = b);
    canvas.drawCircle(
        Offset(s.width * 0.05, s.height * 0.7), 110, Paint()..color = b);

    // верхній правий кут
    _branch(canvas, Offset(s.width + 10, 40), -2.36, 170, 5, a);
    _branch(canvas, Offset(s.width + 10, 150), -2.0, 120, 4, b);

    // нижній лівий кут
    _branch(canvas, Offset(-10, s.height - 120), 0.78, 170, 5, a);
    _branch(canvas, Offset(-10, s.height - 40), 1.2, 130, 4, b);
  }

  @override
  bool shouldRepaint(covariant _LeafPainter old) => old.color != color;
}