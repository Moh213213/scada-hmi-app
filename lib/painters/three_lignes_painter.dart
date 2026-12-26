
import 'package:flutter/material.dart';

import 'ligne1_painter.dart';
import '../state/mixer_simulation.dart';

/// رسم الخطوط الثلاثة أفقيًا في لوحة واحدة.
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
  static const double h = Ligne1Painter.h;

  @override
  void paint(Canvas canvas, Size size) {
    final simulations = [
      simulation1,
      simulation2,
      simulation3,
    ];

    for (int i = 0; i < 3; i++) {
      canvas.save();

      canvas.translate(i * lineWidth, 0);

      final painter = Ligne1Painter(
        simulation: simulations[i],
      );

      painter.paint(
        canvas,
        const Size(lineWidth, h),
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant ThreeLignesPainter oldDelegate) {
    return oldDelegate.simulation1 != simulation1 ||
        oldDelegate.simulation2 != simulation2 ||
        oldDelegate.simulation3 != simulation3;
  }
}
