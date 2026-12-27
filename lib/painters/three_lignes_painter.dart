
import 'package:flutter/material.dart';

import 'ligne1_painter.dart';
import 'lower_process_painter.dart';
import '../state/mixer_simulation.dart';

class ThreeLignesPainter extends CustomPainter {
  ThreeLignesPainter({
    required this.simulation1,
    required this.simulation2,
    required this.simulation3,
  }) : super(
          repaint: Listenable.merge([
            simulation1,
            simulation2,
            simulation3,
          ]),
        );

  final MixerSimulation simulation1;
  final MixerSimulation simulation2;
  final MixerSimulation simulation3;

  static const double lineWidth = Ligne1Painter.w;
  static const double w = lineWidth * 3;

  static const double upperHeight = Ligne1Painter.h;
  static const double lowerHeight = LowerProcessPainter.h;
  static const double h = upperHeight + lowerHeight;

  static const List<Color> lineColors = [
    Color(0xFF07551D),
    Color(0xFF00A6C8),
    Color(0xFFE2C323),
  ];

  void drawLineTitle(Canvas canvas, int index) {
    final color = lineColors[index];

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(
        index * lineWidth + 370,
        63,
        226,
        72,
      ),
      paint,
    );

    paint
      ..color = const Color(0xFF111111)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRect(
      Rect.fromLTWH(
        index * lineWidth + 370,
        63,
        226,
        72,
      ),
      paint,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: 'Ligne ${index + 1}',
        style: const TextStyle(
          color: Color(0xFF111111),
          fontSize: 43,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        index * lineWidth + 394,
        75,
      ),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final simulations = [
      simulation1,
      simulation2,
      simulation3,
    ];

    // رسم الخطوط الثلاثة في الأعلى
    for (int i = 0; i < 3; i++) {
      canvas.save();

      canvas.translate(i * lineWidth, 0);

      final painter = Ligne1Painter(
        simulation: simulations[i],
        backgroundColor: lineColors[i],
      );

      painter.paint(
        canvas,
        const Size(lineWidth, upperHeight),
      );

      canvas.restore();

      drawLineTitle(canvas, i);
    }

    // رسم منطقة التشغيل المشتركة أسفل الخطوط الثلاثة
    canvas.save();

    canvas.translate(0, upperHeight);

    final lowerPainter = LowerProcessPainter(
      simulations: simulations,
    );

    lowerPainter.paint(
      canvas,
      const Size(w, lowerHeight),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ThreeLignesPainter oldDelegate) {
    return oldDelegate.simulation1 != simulation1 ||
        oldDelegate.simulation2 != simulation2 ||
        oldDelegate.simulation3 != simulation3;
  }
}
