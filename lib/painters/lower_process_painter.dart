
import 'package:flutter/material.dart';
import '../state/mixer_simulation.dart';

/// Shared lower process section for the three mixer lines.
class LowerProcessPainter extends CustomPainter {
  LowerProcessPainter({
    required this.simulations,
  }) : super(
          repaint: Listenable.merge(simulations),
        );

  final List<MixerSimulation> simulations;

  static const double w = 3648;
  static const double h = 608;

  static const Color blue = Color(0xFF087DBB);
  static const Color ink = Color(0xFF111111);
  static const Color pink = Color(0xFFE5B9D7);
  static const Color green = Color(0xFF00C83D);
  static const Color cyan = Color(0xFF00DDEB);

  final Paint p = Paint()..isAntiAlias = true;

  void rect(
    Canvas c,
    double x,
    double y,
    double width,
    double height,
    Color color, {
    Color border = ink,
    double stroke = 2,
  }) {
    p
      ..color = color
      ..style = PaintingStyle.fill;

    c.drawRect(
      Rect.fromLTWH(x, y, width, height),
      p,
    );

    if (stroke > 0 && border != Colors.transparent) {
      p
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;

      c.drawRect(
        Rect.fromLTWH(x, y, width, height),
        p,
      );
    }

    p.style = PaintingStyle.fill;
  }

  void text(
    Canvas c,
    String value,
    double x,
    double y, {
    double size = 19,
    Color color = ink,
    FontWeight weight = FontWeight.bold,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: weight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    tp.paint(c, Offset(x, y));
  }

  void pipe(
    Canvas c,
    List<Offset> points, {
    Color color = ink,
    double width = 6,
  }) {
    p
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(points.first.dx, points.first.dy);

    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }

    c.drawPath(path, p);
    p.style = PaintingStyle.fill;
  }

  void digitalBox(
    Canvas c,
    double x,
    double y,
    String value, {
    double width = 62,
    Color color = pink,
  }) {
    rect(c, x, y, width, 32, color);
    text(c, value, x + 7, y + 5, size: 17);
  }

  void indicator(
    Canvas c,
    double x,
    double y,
    String label,
    String value,
  ) {
    rect(c, x, y, 145, 61, pink);
    rect(c, x + 5, y + 5, 135, 22, const Color(0xFFF5EAF3));
    text(c, label, x + 9, y + 7, size: 15);
    text(c, value, x + 12, y + 32, size: 19);
  }

  void conveyor(
    Canvas c,
    double x,
    double y,
    double width,
    String tag,
  ) {
    rect(c, x, y, width, 18, const Color(0xFF282B30));

    for (double i = 8; i < width; i += 24) {
      pipe(
        c,
        [
          Offset(x + i, y + 3),
          Offset(x + i, y + 15),
        ],
        color: const Color(0xFF8B969D),
        width: 2,
      );
    }

    rect(c, x + width / 2 - 70, y - 42, 140, 38, cyan);
    text(c, tag, x + width / 2 - 54, y - 35, size: 21);

    rect(
      c,
      x + width / 2 - 105,
      y - 6,
      210,
      48,
      const Color(0xFF18B9C9),
    );

    rect(
      c,
      x + width / 2 - 85,
      y + 2,
      170,
      30,
      const Color(0xFF00A63A),
    );

    p.color = pink;
    c.drawCircle(
      Offset(x + width / 2 + 85, y + 17),
      18,
      p,
    );

    p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    c.drawCircle(
      Offset(x + width / 2 + 85, y + 17),
      18,
      p,
    );

    p.style = PaintingStyle.fill;
  }

  // Dynamic sand level indicators for the three mixers.
  void mixerLevelPanel(Canvas c) {
    const labels = [
      'Niveau de commande melangeur 1',
      'Niveau de commande melangeur 2',
      'Niveau de commande melangeur 3',
    ];

    for (int i = 0; i < 3; i++) {
      final sim = simulations[i];

      final weight = sim.sandWeight.clamp(0.0, 500.0);
      final level = (weight / 500.0).clamp(0.0, 1.0);
      final percentage = level * 100;

      final y = 160.0 + i * 39;

      rect(
        c,
        8,
        y,
        620,
        34,
        const Color(0xFFB8EFA7),
      );

      text(
        c,
        labels[i],
        18,
        y + 7,
        size: 19,
      );

      digitalBox(
        c,
        430,
        y + 1,
        weight.toStringAsFixed(1),
        width: 55,
      );

      digitalBox(
        c,
        492,
        y + 1,
        '${percentage.toStringAsFixed(0)}%',
        width: 55,
      );

      rect(
        c,
        552,
        y + 1,
        65,
        32,
        const Color(0xFFE7F4E4),
      );

      rect(
        c,
        554,
        y + 3,
        61 * level,
        28,
        sim.running
            ? green
            : const Color(0xFF79B98A),
        border: Colors.transparent,
        stroke: 0,
      );
    }

    const interlocks = [
      'Interdiction air comprime niveau melangeur',
      'Interdiction air comprime du niveau 5102',
      'Interdiction air comprime du niveau 5103',
    ];

    for (int i = 0; i < 3; i++) {
      final y = 286.0 + i * 38;

      rect(
        c,
        8,
        y,
        620,
        33,
        const Color(0xFFF0E8ED),
      );

      text(
        c,
        interlocks[i],
        18,
        y + 7,
        size: 17,
      );

      rect(
        c,
        552,
        y + 1,
        65,
        31,
        const Color(0xFFE7F4E4),
      );

      text(
        c,
        '✓',
        569,
        y + 1,
        size: 25,
        color: green,
      );
    }
  }

  // Dynamic water and temperature panels for each mixer.
  void waterTemperaturePanels(Canvas c) {
    for (int i = 0; i < 3; i++) {
      final sim = simulations[i];

      final x = 650.0 + i * 710;
      const y = 380.0;

      final water = sim.waterPercent.clamp(0.0, 100.0).toDouble();
      final waterLevel = water / 100.0;

      final temperature =
          sim.mixerTemperature.clamp(0.0, 100.0).toDouble();
      final temperatureLevel = temperature / 100.0;

      // Main panel.
      rect(
        c,
        x,
        y,
        650,
        88,
        const Color(0xFF063E24),
      );

      // Mixer title.
      text(
        c,
        'Ligne ${i + 1}',
        x + 12,
        y + 5,
        size: 21,
        color: Colors.white,
      );

      // Running status.
      text(
        c,
        sim.running ? 'RUNNING' : 'STOPPED',
        x + 500,
        y + 6,
        size: 19,
        color: sim.running
            ? Colors.greenAccent
            : Colors.redAccent,
      );

      // Water value.
      text(
        c,
        'Water',
        x + 12,
        y + 43,
        size: 17,
        color: Colors.white,
      );

      digitalBox(
        c,
        x + 100,
        y + 37,
        '${water.toStringAsFixed(1)}%',
        width: 75,
      );

      // Water level bar.
      rect(
        c,
        x + 185,
        y + 44,
        130,
        19,
        const Color(0xFFE7F4E4),
      );

      rect(
        c,
        x + 187,
        y + 46,
        126 * waterLevel,
        15,
        cyan,
        border: Colors.transparent,
        stroke: 0,
      );

      // Temperature value.
      text(
        c,
        'Temp',
        x + 330,
        y + 43,
        size: 17,
        color: Colors.white,
      );

      digitalBox(
        c,
        x + 390,
        y + 37,
        '${temperature.toStringAsFixed(1)}',
        width: 85,
      );

      text(
        c,
        '°C',
        x + 480,
        y + 44,
        size: 17,
        color: Colors.white,
      );

      // Temperature level bar.
      rect(
        c,
        x + 520,
        y + 44,
        115,
        19,
        const Color(0xFFE7F4E4),
      );

      rect(
        c,
        x + 522,
        y + 46,
        111 * temperatureLevel,
        15,
        temperature >= 70
            ? Colors.red
            : Colors.orange,
        border: Colors.transparent,
        stroke: 0,
      );
    }
  }

  void alarmPanel(Canvas c) {
    rect(
      c,
      2780,
      30,
      850,
      290,
      const Color(0xFF087DBB),
    );

    rect(
      c,
      2788,
      32,
      65,
      48,
      const Color(0xFFFFD72A),
    );

    text(c, 'M', 2807, 39, size: 28);

    digitalBox(c, 2860, 32, '0', width: 70);

    rect(c, 2940, 32, 65, 48, pink);

    rect(c, 3010, 32, 100, 48, Colors.red);

    text(
      c,
      'ACK',
      3027,
      40,
      size: 25,
      color: Colors.white,
    );

    rect(
      c,
      3150,
      32,
      170,
      42,
      const Color(0xFFF5EAF3),
    );

    text(c, 'Code: SN01', 3160, 42, size: 18);

    const messages = [
      'tension de commande table prepare',
      'tension de commande visse sable',
      'air comprime refroidisseur de sable',
      'inst. de depoussierage F36',
      'inst. de depoussierage F37',
    ];

    for (int i = 0; i < messages.length; i++) {
      final y = 105.0 + i * 39;

      text(
        c,
        messages[i],
        2788,
        y,
        size: 17,
        color: Colors.white,
      );

      rect(
        c,
        3360,
        y - 2,
        55,
        30,
        i < 3
            ? const Color(0xFFE8F4E8)
            : Colors.red,
      );

      text(
        c,
        i < 3 ? '✓' : '✕',
        3375,
        y - 1,
        size: 23,
        color: i < 3 ? green : Colors.white,
      );
    }
  }

  void dosingStation(Canvas c, double x, int index) {
    rect(c, x, 250, 190, 110, pink);

    text(c, '201F${index + 1}', x + 10, 255, size: 19);
    text(c, '202', x + 120, 255, size: 19);

    rect(
      c,
      x + 12,
      285,
      165,
      27,
      const Color(0xFFF7EAF4),
    );

    text(c, '0.00 t', x + 45, 288, size: 20);

    rect(
      c,
      x + 12,
      318,
      165,
      25,
      const Color(0xFFF7EAF4),
    );

    text(c, '0.0 %', x + 48, 320, size: 18);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    canvas.scale(
      size.width / w,
      size.height / h,
    );

    rect(
      canvas,
      0,
      0,
      w,
      h,
      blue,
      border: ink,
      stroke: 4,
    );

    // Horizontal transport lines.
    pipe(
      canvas,
      [
        const Offset(250, 95),
        const Offset(2390, 95),
      ],
      color: const Color(0xFFE8DCE8),
      width: 16,
    );

    pipe(
      canvas,
      [
        const Offset(250, 95),
        const Offset(2390, 95),
      ],
      color: ink,
      width: 3,
    );

    pipe(
      canvas,
      [
        const Offset(700, 190),
        const Offset(1650, 190),
        const Offset(2350, 190),
      ],
      color: const Color(0xFFE8DCE8),
      width: 13,
    );

    // Conveyor junctions and values.
    for (int i = 0; i < 7; i++) {
      final x = 850.0 + i * 205;

      rect(canvas, x, 53, 65, 38, pink);
      text(canvas, '0', x + 22, 58, size: 22);

      pipe(
        canvas,
        [
          Offset(x + 32, 91),
          Offset(x + 32, 95),
        ],
      );
    }

    // Three dynamic mixer level panels.
    mixerLevelPanel(canvas);

    // Dosing stations.
    dosingStation(canvas, 1050, 0);
    dosingStation(canvas, 1310, 1);
    dosingStation(canvas, 1570, 2);
    dosingStation(canvas, 1830, 3);
    dosingStation(canvas, 2090, 4);
    dosingStation(canvas, 2350, 5);

    // Vertical connections to conveyors.
    for (int i = 0; i < 6; i++) {
      final x = 1140.0 + i * 260;

      pipe(
        canvas,
        [
          Offset(x, 190),
          Offset(x, 250),
        ],
        color: ink,
        width: 5,
      );
    }

    // Dynamic water and temperature panels.
    waterTemperaturePanels(canvas);

    // Lower transport equipment.
    conveyor(canvas, 650, 515, 470, '2P1F1');
    conveyor(canvas, 1230, 515, 470, '2P1F2');
    conveyor(canvas, 1810, 515, 470, '2P1F4');
    conveyor(canvas, 2390, 515, 470, '2P1F1');

    // Alarm and command status panel.
    alarmPanel(canvas);

    // Water and material discharge hopper.
    final hopper = Path()
      ..moveTo(3220, 360)
      ..lineTo(3430, 360)
      ..lineTo(3370, 450)
      ..lineTo(3280, 450)
      ..close();

    p
      ..color = pink
      ..style = PaintingStyle.fill;

    canvas.drawPath(hopper, p);

    p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawPath(hopper, p);
    p.style = PaintingStyle.fill;

    text(canvas, '0.0S/OP', 3270, 386, size: 22);

    pipe(
      canvas,
      [
        const Offset(3325, 450),
        const Offset(3325, 485),
        const Offset(3500, 485),
      ],
      color: const Color(0xFFE8DCE8),
      width: 12,
    );

    pipe(
      canvas,
      [
        const Offset(3325, 450),
        const Offset(3325, 485),
        const Offset(3500, 485),
      ],
      color: ink,
      width: 3,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LowerProcessPainter oldDelegate) {
    return oldDelegate.simulations != simulations;
  }
}
