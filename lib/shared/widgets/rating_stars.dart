import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Estrellas de visualización (5 estrellas, valor 0-10 en pasos de 0,5).
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 16,
    this.showValue = false,
  });

  /// Valor de 0 a 10.
  final double rating;
  final double size;
  final bool showValue;

  @override
  Widget build(BuildContext context) {
    final value = (rating * 2).round() / 2;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StarRow(value: value, size: size),
        if (showValue) ...[
          const SizedBox(width: 6),
          Text(
            _format(value),
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ],
    );
  }
}

/// Selector de puntuación: 5 estrellas, valor 0-10 en pasos de 0,5.
///
/// Cada estrella admite cuartos: al tocarla se va rellenando por 1/4
/// (1/4 → 1/2 → 3/4 → completa) y si está completa, la siguiente pulsación
/// la vacía.
class RatingSelector extends StatelessWidget {
  const RatingSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 40,
  });

  /// Valor de 0 a 10 (0 = sin puntuar).
  final double value;
  final ValueChanged<double> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final band = index * 2.0;
        final step = ((value - band) * 2).clamp(0.0, 4.0).roundToDouble() / 2;
        final next = step >= 2 ? 0.0 : step + 0.5;
        final starFill = ((value - band) / 2).clamp(0.0, 1.0);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(band + next),
          child: SizedBox(
            width: size,
            height: size + 8,
            child: _star(starFill, size),
          ),
        );
      }),
    );
  }
}

String _format(double value) =>
    value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);

class _StarRow extends StatelessWidget {
  const _StarRow({required this.value, required this.size});

  /// Valor de 0 a 10 en pasos de 0,5.
  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final f = ((value - index * 2) / 2).clamp(0.0, 1.0);
        return _star(f, size);
      }),
    );
  }
}

Widget _star(double fill, double size) {
  return CustomPaint(
    size: Size.square(size),
    painter: _StarPainter(fill: fill.clamp(0.0, 1.0)),
  );
}

/// Pinta una estrella de 5 puntas usando la misma forma para el fondo
/// (alfa bajo) y para el relleno (recortado por fracción). Al ser la misma
/// geometría no hay capas desalineadas ni artefactos en estrellas parciales.
class _StarPainter extends CustomPainter {
  const _StarPainter({required this.fill});

  final double fill;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _starPath(size);
    canvas.drawPath(
      path,
      Paint()..color = Colors.amber.withValues(alpha: 0.3),
    );
    if (fill <= 0.02) return;
    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(0, 0, size.width * fill, size.height),
    );
    canvas.drawPath(path, Paint()..color = Colors.amber);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) => oldDelegate.fill != fill;
}

Path _starPath(Size size) {
  final center = Offset(size.width / 2, size.height / 2);
  final outer = size.width / 2;
  final inner = outer * 0.382;
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final radius = i.isEven ? outer : inner;
    final angle = -math.pi / 2 + i * math.pi / 5;
    final point =
        center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
    if (i == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }
  path.close();
  return path;
}
