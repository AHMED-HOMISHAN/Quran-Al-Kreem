import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A tessellation of eight-pointed *khatim* stars, drawn as hairlines.
///
/// Used as a low-opacity overlay on the emerald hero gradients so headers read
/// as tooled leather rather than flat colour. Purely decorative.
class KhatimPatternPainter extends CustomPainter {
  const KhatimPatternPainter({
    required this.color,
    this.cell = 56,
    this.strokeWidth = 1,
  });

  final Color color;

  /// Edge length of one repeating tile in logical pixels.
  final double cell;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color;

    final r = cell * 0.44;
    // One extra tile on each axis so the pattern bleeds past the edges.
    for (double y = -cell; y < size.height + cell; y += cell) {
      for (double x = -cell; x < size.width + cell; x += cell) {
        // Offset alternating rows to break the grid into a weave.
        final row = (y / cell).round();
        final cx = x + (row.isOdd ? cell / 2 : 0);
        _star(canvas, paint, Offset(cx, y), r);
      }
    }
  }

  /// An eight-pointed star is two squares sharing a centre, 45° apart.
  void _star(Canvas canvas, Paint paint, Offset center, double r) {
    for (final rotation in const [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = rotation + i * math.pi / 2;
        final p = Offset(
          center.dx + r * math.cos(a),
          center.dy + r * math.sin(a),
        );
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(KhatimPatternPainter old) =>
      old.color != color || old.cell != cell || old.strokeWidth != strokeWidth;
}

/// Wraps [child] in the emerald hero gradient with the khatim pattern on top.
class HeroSurface extends StatelessWidget {
  const HeroSurface({
    super.key,
    required this.child,
    required this.gradient,
    this.borderRadius,
    this.patternOpacity = 0.10,
    this.cell = 56,
  });

  final Widget child;
  final List<Color> gradient;
  final BorderRadius? borderRadius;
  final double patternOpacity;
  final double cell;

  @override
  Widget build(BuildContext context) {
    final content = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: KhatimPatternPainter(
                  color: Colors.white.withValues(alpha: patternOpacity),
                  cell: cell,
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );

    if (borderRadius == null) return content;
    return ClipRRect(borderRadius: borderRadius!, child: content);
  }
}

/// The ۞ mark rendered as a filled badge — two overlaid squares.
///
/// Used behind surah numbers and juz markers instead of a plain circle.
class RubElHizb extends StatelessWidget {
  const RubElHizb({super.key, required this.color, this.size = 40, this.child});

  final Color color;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RubElHizbPainter(color),
        child: child == null ? null : Center(child: child),
      ),
    );
  }
}

class _RubElHizbPainter extends CustomPainter {
  const _RubElHizbPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final paint = Paint()..color = color;

    for (final rotation in const [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = rotation + i * math.pi / 2;
        final p = Offset(
          center.dx + r * math.cos(a),
          center.dy + r * math.sin(a),
        );
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_RubElHizbPainter old) => old.color != color;
}

/// A hairline rule with a small star at its centre — used between sections.
class ArabesqueDivider extends StatelessWidget {
  const ArabesqueDivider({super.key, required this.color, this.starSize = 10});

  final Color color;
  final double starSize;

  @override
  Widget build(BuildContext context) {
    Widget rule(AlignmentGeometry begin, AlignmentGeometry end) => Expanded(
      child: Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: begin,
            end: end,
            colors: [color.withValues(alpha: 0), color],
          ),
        ),
      ),
    );

    return Row(
      children: [
        rule(Alignment.centerLeft, Alignment.centerRight),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: RubElHizb(color: color, size: starSize),
        ),
        rule(Alignment.centerRight, Alignment.centerLeft),
      ],
    );
  }
}

/// A pointed *mihrab* arch, used to frame the splash logo and surah headers.
class MihrabBorder extends ShapeBorder {
  const MihrabBorder({this.archHeight = 0.42});

  /// Fraction of the total height occupied by the arch.
  final double archHeight;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final w = rect.width;
    final h = rect.height;
    final arch = h * archHeight;
    final apex = rect.top;
    final shoulder = rect.top + arch;

    return Path()
      ..moveTo(rect.left, rect.bottom)
      ..lineTo(rect.left, shoulder)
      // Left half of the ogee, meeting the right half at a point.
      ..quadraticBezierTo(
        rect.left,
        apex + arch * 0.1,
        rect.left + w * 0.5,
        apex,
      )
      ..quadraticBezierTo(rect.right, apex + arch * 0.1, rect.right, shoulder)
      ..lineTo(rect.right, rect.bottom)
      ..close();
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => MihrabBorder(archHeight: archHeight);
}
