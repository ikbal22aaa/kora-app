import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../config/colors.dart';

class RadarChartWidget extends StatelessWidget {
  final double precision;
  final double vitesse;
  final double force;
  final double technique;
  final double espritEquipe;
  final double experience;
  final double moyenne;

  const RadarChartWidget({
    super.key,
    required this.precision,
    required this.vitesse,
    required this.force,
    required this.technique,
    required this.espritEquipe,
    required this.experience,
    required this.moyenne,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.radar, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  'Statistiques d\'Évaluation',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: CustomPaint(
                size: const Size(double.infinity, 250),
                painter: _RadarPainter(
                  values: [
                    precision / 5.0,
                    vitesse / 5.0,
                    force / 5.0,
                    technique / 5.0,
                    espritEquipe / 5.0,
                    experience / 5.0,
                  ],
                  labels: ['Précision', 'Vitesse', 'Force', 'Technique', 'Esprit', 'Expérience'],
                  borderColor: AppColors.primary,
                  fillColor: AppColors.primary.withValues(alpha: 0.15),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Moyenne: ${moyenne.toStringAsFixed(1)} / 5',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final Color borderColor;
  final Color fillColor;

  _RadarPainter({
    required this.values,
    required this.labels,
    required this.borderColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 30;
    final sides = values.length;

    final paintGrid = Paint()
      ..color = AppColors.gray200
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final paintFill = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final paintBorder = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final paintDot = Paint()
      ..color = borderColor
      ..style = PaintingStyle.fill;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    for (int level = 1; level <= 4; level++) {
      final path = Path();
      final currentRadius = radius * level / 4;
      for (int i = 0; i < sides; i++) {
        final angle = (2 * math.pi * i / sides) - math.pi / 2;
        final x = center.dx + currentRadius * math.cos(angle);
        final y = center.dy + currentRadius * math.sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, paintGrid);
    }

    for (int i = 0; i < sides; i++) {
      final angle = (2 * math.pi * i / sides) - math.pi / 2;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      canvas.drawLine(center, Offset(x, y), paintGrid);
    }

    final dataPath = Path();
    for (int i = 0; i < sides; i++) {
      final angle = (2 * math.pi * i / sides) - math.pi / 2;
      final r = radius * values[i].clamp(0.0, 1.0);
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        dataPath.moveTo(x, y);
      } else {
        dataPath.lineTo(x, y);
      }
    }
    dataPath.close();

    canvas.drawPath(dataPath, paintFill);
    canvas.drawPath(dataPath, paintBorder);

    for (int i = 0; i < sides; i++) {
      final angle = (2 * math.pi * i / sides) - math.pi / 2;
      final r = radius * values[i].clamp(0.0, 1.0);
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      canvas.drawCircle(Offset(x, y), 4, paintDot);
    }

    for (int i = 0; i < sides; i++) {
      final angle = (2 * math.pi * i / sides) - math.pi / 2;
      final x = center.dx + (radius + 20) * math.cos(angle);
      final y = center.dy + (radius + 20) * math.sin(angle);

      textPainter.text = TextSpan(
        text: labels[i],
        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x - textPainter.width / 2, y - textPainter.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}
