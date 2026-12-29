import 'package:flutter/material.dart';
import '../state/mixer_simulation.dart';

/// Shared lower SCADA process section.
class LowerProcessPainter extends CustomPainter {
  LowerProcessPainter({required this.simulations})
      : super(repaint: Listenable.merge(simulations));

  final List<MixerSimulation> simulations;

  static const double w = 3648;
  static const double h = 608;

  static const Color bg = Color(0xFF087D91);
  static const Color ink = Color(0xFF17131A);
  static const Color pink = Color(0xFFE7C6E2);
  static const Color pale = Color(0xFFF3E7F1);
  static const Color cyan = Color(0xFF00CDE0);
  static const Color green = Color(0xFF00B83D);
  static const Color dark = Color(0xFF101820);
  static const Color sandColor = Color(0xFF171512);
  static const Color yellow = Color(0xFFFFD52A);

  final Paint p = Paint()..isAntiAlias = true;

  MixerSimulation? get processSimulation =>
      simulations.isNotEmpty ? simulations.first : null;

  void rect(Canvas c, double x, double y, double rw, double rh,
      Color color, {Color border = ink, double stroke = 2}) {
    p
      ..color = color
      ..style = PaintingStyle.fill;
    c.drawRect(Rect.fromLTWH(x, y, rw, rh), p);

    if (stroke > 0) {
      p
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
      c.drawRect(Rect.fromLTWH(x, y, rw, rh), p);
    }
    p.style = PaintingStyle.fill;
  }

  void text(Canvas c, String value, double x, double y,
      {double size = 18,
      Color color = ink,
      FontWeight weight = FontWeight.w600}) {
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
      maxLines: 1,
    )..layout();

    tp.paint(c, Offset(x, y));
  }

  void pipe(Canvas c, List<Offset> points,
      {Color color = ink, double width = 4}) {
    p
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(points.first.dx, points.first.dy);

    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }

    c.drawPath(path, p);
    p.style = PaintingStyle.fill;
  }

  void digital(Canvas c, double x, double y, String value,
      {double width = 65, double height = 31}) {
    rect(c, x, y, width, height, pale, border: ink);
    text(c, value, x + 7, y + 4, size: 17);
  }

  void check(Canvas c, double x, double y, {bool active = true}) {
    rect(c, x, y, 48, 31, pale);
    text(c, active ? '✓' : '✕', x + 12, y - 1,
        size: 25,
        color: active ? const Color(0xFF168A37) : Colors.red);
  }

  void cross(Canvas c, double x, double y) {
    rect(c, x, y, 48, 31, pale);
    text(c, 'X', x + 13, y + 2, size: 21, color: Colors.red);
  }

  void valve(Canvas c, double x, double y) {
    final a = Path()
      ..moveTo(x - 16, y - 13)
      ..lineTo(x, y)
      ..lineTo(x - 16, y + 13)
      ..close();

    final b = Path()
      ..moveTo(x + 16, y - 13)
      ..lineTo(x, y)
      ..lineTo(x + 16, y + 13)
      ..close();

    p
      ..color = pink
      ..style = PaintingStyle.fill;

    c.drawPath(a, p);
    c.drawPath(b, p);

    p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    c.drawPath(a, p);
    c.drawPath(b, p);

    p.style = PaintingStyle.fill;
  }

  // مفاتيح كهرباء الخلاطات الثلاثة.
  void interlockPanel(Canvas c) {
    rect(c, 18, 190, 620, 215, pale);

    final labels = [
      'tension de commande melangeur 1',
      'tension de commande melangeur 2',
      'tension de commande melangeur 3',
    ];

    for (int i = 0; i < 3; i++) {
      final y = 197.0 + i * 39;

      rect(c, 25, y, 605, 33, const Color(0xFFE9D9E6));
      text(c, labels[i], 34, y + 7, size: 17);

      digital(c, 430, y + 1,
          i < simulations.length && simulations[i].powerOn ? '1' : '0',
          width: 55);

      digital(c, 492, y + 1,
          i < simulations.length && simulations[i].powerOn ? '1' : '0',
          width: 55);

      final isPowered =
          i < simulations.length && simulations[i].powerOn;

      if (isPowered) {
        check(c, 555, y + 1);
      } else {
        cross(c, 555, y + 1);
      }
    }

    final air = [
      'alimentation air comprime au niveau melangeur',
      'alimentation air comprime au niveau B102',
      'alimentation air comprime au niveau B103',
    ];

    for (int i = 0; i < 3; i++) {
      final y = 318.0 + i * 28;

      text(c, air[i], 34, y, size: 16);
      check(c, 555, y - 3);
    }
  }

  void scaleUnit(Canvas c, double x, double y, String tag,
      String weight, String percent) {
    rect(c, x, y, 205, 126, pink, border: ink, stroke: 3);

    rect(c, x + 9, y + 8, 187, 27, const Color(0xFFEADBE8));
    text(c, tag, x + 18, y + 10, size: 19);

    rect(c, x + 12, y + 42, 180, 39, const Color(0xFF171923));

    text(c, weight, x + 25, y + 46,
        size: 25, color: const Color(0xFFE9E4D0));

    rect(c, x + 12, y + 87, 180, 27, pale);
    text(c, percent, x + 28, y + 90, size: 19);

    rect(c, x - 12, y + 45, 12, 12, yellow);
    rect(c, x - 12, y + 70, 12, 12, yellow);
    rect(c, x + 205, y + 45, 12, 12, yellow);

    text(c, 'H3120', x + 70, y + 116, size: 12);
  }

  Color _destinationLamp(String label) {
    final sim = processSimulation;

    if (sim == null) return pink;

    final selected = sim.sandDestination;

    if (label == 'PP (1)' && selected == SandDestination.pp1) {
      return yellow;
    }

    if (label == 'PP (2)' && selected == SandDestination.pp2) {
      return yellow;
    }

    if (label == 'PM (3)' && selected == SandDestination.pm3) {
      return yellow;
    }

    if (label == 'GP (4)' && selected == SandDestination.gp4) {
      return yellow;
    }

    return pink;
  }

  void station(Canvas c, double x, String label,
      {bool demand = true, bool greenLamp = false}) {
    rect(c, x, 468, 555, 18, const Color(0xFF17191C), border: ink);

    for (double i = 8; i < 550; i += 27) {
      pipe(c, [
        Offset(x + i, 470),
        Offset(x + i, 484),
      ], color: const Color(0xFF7E8A90), width: 2);
    }

    rect(c, x + 205, 422, 350, 65,
        const Color(0xFF16AFC0), border: ink, stroke: 3);

    rect(c, x + 225, 430, 255, 48, pink, border: ink, stroke: 2);

    rect(c, x + 95, 410, 105, 36, cyan, border: ink, stroke: 2);
    text(c, label, x + 108, 415, size: 22);

    if (demand) {
      rect(c, x + 245, 439, 180, 29, green, border: ink, stroke: 2);
      text(c, 'demande', x + 270, 442, size: 20);
    } else {
      rect(c, x + 245, 439, 180, 29, pink, border: ink, stroke: 2);
      text(c, 'commande', x + 265, 442, size: 17);
    }

    p
      ..color = _destinationLamp(label)
      ..style = PaintingStyle.fill;

    c.drawCircle(Offset(x + 500, 454), 21, p);

    p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    c.drawCircle(Offset(x + 500, 454), 21, p);
    p.style = PaintingStyle.fill;

    if (greenLamp) {
      p.color = green;
      c.drawCircle(Offset(x + 500, 454), 9, p);
    }

    if (label == 'GP (4)') {
      for (int i = 0; i < 4; i++) {
        rect(c, x + 5 + i * 72, 390, 65, 28, Colors.red);
        text(c, 'ACK', x + 13 + i * 72, 393,
            size: 17, color: Colors.white);
      }
    }
  }

  // الصومعة: يظهر الرمل حسب الكمية الموجودة فيها.
  void sandSilo(Canvas c, MixerSimulation sim) {
    const x = 700.0;
    const top = 245.0;

    rect(c, x + 25, top, 150, 12, dark, border: ink, stroke: 2);

    final silo = Path()
      ..moveTo(x + 25, top + 12)
      ..lineTo(x + 175, top + 12)
      ..lineTo(x + 145, top + 90)
      ..lineTo(x + 105, top + 120)
      ..lineTo(x + 95, top + 120)
      ..lineTo(x + 55, top + 90)
      ..close();

    p
      ..color = const Color(0xFFE7C6E2)
      ..style = PaintingStyle.fill;

    c.drawPath(silo, p);

    // قص الرمل داخل حدود الصومعة.
    if (sim.siloSandKg > 0) {
      final ratio = (sim.siloSandKg / 3000).clamp(0.0, 1.0);
      final sandHeight = 108.0 * ratio;
      final sandTop = top + 132 - sandHeight;

      canvasClip(c, silo);

      p
        ..color = sandColor
        ..style = PaintingStyle.fill;

      c.drawRect(
        Rect.fromLTWH(
          x + 20,
          sandTop,
          160,
          sandHeight + 8,
        ),
        p,
      );

      c.restore();
    }

    p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    c.drawPath(silo, p);
    p.style = PaintingStyle.fill;

    text(c, 'SILO', x + 70, top + 42, size: 20);

    text(
      c,
      '${sim.siloSandKg.toStringAsFixed(0)} kg',
      x + 55,
      top + 72,
      size: 15,
      color: sim.siloHasSand ? Colors.white : ink,
    );

    pipe(c, [
      Offset(x + 100, top + 120),
      Offset(x + 100, top + 145),
    ], color: ink, width: 7);

    valve(c, x + 100, top + 145);

    p
      ..color = sim.sandDischargeOpen ? green : yellow
      ..style = PaintingStyle.fill;

    c.drawCircle(Offset(x + 195, top + 145), 16, p);

    p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    c.drawCircle(Offset(x + 195, top + 145), 16, p);
    p.style = PaintingStyle.fill;

    text(c, 'SORTIE', x + 215, top + 135, size: 14);
  }

  // قص الرسم داخل حدود الصومعة.
  void canvasClip(Canvas c, Path path) {
    c.save();
    c.clipPath(path);
  }

  // رسم السير مع الرمل الأسود المتحرك.
  void sandBelt(Canvas c, double x1, double x2, double y,
      {required bool running, double thickness = 15}) {
    rect(c, x1, y, x2 - x1, thickness, dark,
        border: ink, stroke: 2);

    if (!running) return;

    final phase =
        (DateTime.now().millisecondsSinceEpoch ~/ 180) % 22;

    for (int i = 0; i < 22; i++) {
      final segmentX =
          x1 + ((i * 31.0 + phase * 13.0) % (x2 - x1 - 12));

      rect(c, segmentX, y + 2, 24, thickness - 4,
          sandColor, border: const Color(0xFF29231F), stroke: 1);
    }

    for (int i = 0; i < 35; i++) {
      final sx =
          x1 + ((i * 47.0 + phase * 9.0) % (x2 - x1 - 4));

      p
        ..color = const Color(0xFF35302B)
        ..style = PaintingStyle.fill;

      c.drawCircle(Offset(sx, y + 5 + (i % 3) * 3.0), 2, p);
    }
  }

  void sandConveyorSystem(Canvas c, MixerSimulation sim) {
    const beltY = 390.0;

    pipe(c, [
      const Offset(800, 390),
      const Offset(800, 378),
      const Offset(1010, 378),
      const Offset(1010, 390),
    ], color: ink, width: 5);

    // السير الأول.
    sandBelt(
      c,
      800,
      1010,
      beltY,
      running: sim.siloHasSand &&
          sim.sandDischargeOpen &&
          sim.smallConveyorRunning,
    );

    // السير رقم 4.
    sandBelt(
      c,
      1015,
      1420,
      beltY,
      running: sim.siloHasSand &&
          sim.sandDischargeOpen &&
          sim.smallConveyorRunning &&
          sim.conveyor4Running,
    );

    // السير الطويل.
    sandBelt(
      c,
      1425,
      2940,
      beltY,
      running: sim.sandMovingOnLongConveyor,
      thickness: 17,
    );

    text(c, 'CONVOYEUR 1', 845, 365, size: 14);
    text(c, 'CONVOYEUR 4', 1110, 365, size: 14);
    text(c, 'CONVOYEUR PRINCIPAL', 1900, 365, size: 16);

    for (final x in [970.0, 1330.0, 1700.0, 2100.0, 2500.0]) {
      pipe(c, [
        Offset(x, 375),
        Offset(x + 20, 375),
        Offset(x + 12, 367),
      ], color: yellow, width: 3);

      pipe(c, [
        Offset(x + 20, 375),
        Offset(x + 12, 383),
      ], color: yellow, width: 3);
    }

    final destination = sim.sandDestination;

    double? targetX;

    if (destination == SandDestination.pp1) {
      targetX = 925;
    } else if (destination == SandDestination.pp2) {
      targetX = 1505;
    } else if (destination == SandDestination.pm3) {
      targetX = 2085;
    } else if (destination == SandDestination.gp4) {
      targetX = 2665;
    }

    if (targetX != null && sim.sandMovingOnLongConveyor) {
      pipe(c, [
        Offset(targetX, 407),
        Offset(targetX, 425),
      ], color: sandColor, width: 9);

      p
        ..color = sandColor
        ..style = PaintingStyle.fill;

      c.drawCircle(Offset(targetX, 416), 5, p);
    }
  }

  // زر الإيقاف العام.
  void emergencyStopButton(Canvas c, MixerSimulation sim) {
    const center = Offset(600, 355);

    p
      ..color = sim.conveyorEmergencyStopped ? Colors.red : yellow
      ..style = PaintingStyle.fill;

    c.drawCircle(center, 25, p);

    p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    c.drawCircle(center, 25, p);

    p.style = PaintingStyle.fill;

    text(c, 'STOP', 570, 388, size: 15, color: ink);

    p.color = Colors.white;
    p.style = PaintingStyle.fill;

    c.drawCircle(center, 10, p);

    p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    c.drawCircle(center, 10, p);

    p.style = PaintingStyle.fill;
  }

  void topPipes(Canvas c) {
    pipe(c, [
      const Offset(250, 80),
      const Offset(2390, 80),
    ], color: const Color(0xFFEADBE8), width: 13);

    pipe(c, [
      const Offset(250, 80),
      const Offset(2390, 80),
    ], color: ink, width: 3);

    pipe(c, [
      const Offset(700, 145),
      const Offset(2350, 145),
    ], color: const Color(0xFFEADBE8), width: 12);

    pipe(c, [
      const Offset(700, 145),
      const Offset(2350, 145),
    ], color: ink, width: 3);

    for (int i = 0; i < 7; i++) {
      final x = 820.0 + i * 230;

      digital(c, x, 32, '0', width: 62);

      pipe(c, [
        Offset(x + 31, 63),
        Offset(x + 31, 80),
      ]);
    }

    for (final x in [
      850.0,
      1090.0,
      1330.0,
      1570.0,
      1810.0,
      2050.0
    ]) {
      valve(c, x, 80);
    }
  }

  void alarmPanel(Canvas c) {
    rect(c, 2945, 25, 680, 190, pale, border: ink, stroke: 3);

    final messages = [
      'tension de commande sable prepare',
      'tension de commande vis sable',
      'air comprime refroidisseur de sable',
      'inst. de depoussierage F551',
      'inst. de depoussierage F571',
    ];

    for (int i = 0; i < messages.length; i++) {
      final y = 34.0 + i * 35;

      text(c, messages[i], 2960, y, size: 16);
      digital(c, 3400, y - 2, '0', width: 45);

      rect(c, 3450, y - 2, 55, 30,
          i < 3 ? const Color(0xFFE5F0E5) : Colors.red);

      text(c, i < 3 ? '✓' : 'X', 3465, y,
          size: 21, color: i < 3 ? green : Colors.white);
    }

    rect(c, 2400, 28, 250, 120, const Color(0xFFFFD72A));
    rect(c, 2410, 38, 55, 38, pink);

    text(c, 'M', 2420, 39, size: 28);
    digital(c, 2470, 38, '0');

    rect(c, 2540, 38, 55, 38, pink);
    text(c, 'ACK', 2480, 91, size: 25, color: Colors.red);
  }

  void dischargeHopper(Canvas c) {
    digital(c, 3220, 285, '0', width: 60);

    final path = Path()
      ..moveTo(3165, 385)
      ..lineTo(3385, 385)
      ..lineTo(3320, 475)
      ..lineTo(3230, 475)
      ..close();

    p
      ..color = pink
      ..style = PaintingStyle.fill;

    c.drawPath(path, p);

    p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    c.drawPath(path, p);
    p.style = PaintingStyle.fill;

    text(c, 'B343', 3240, 410, size: 19);

    pipe(c, [
      const Offset(3275, 475),
      const Offset(3275, 505),
      const Offset(3500, 505),
    ], color: pink, width: 12);

    pipe(c, [
      const Offset(3275, 475),
      const Offset(3275, 505),
      const Offset(3500, 505),
    ], color: ink, width: 3);
  }

  void functionKeys(Canvas c) {
    const names = [
      'F1', 'F2', 'F3', 'F4', 'F5', 'F6',
      'F7', 'F8', 'F9', 'F10', 'F11', 'F12'
    ];

    const symbols = [
      '▣', '⚙', '▥', '♧', '▤', '▱',
      '▦', '▣', '△', '◀', '△', '➜'
    ];

    const keyWidth = 302.0;

    for (int i = 0; i < 12; i++) {
      final x = i * keyWidth + 10;

      rect(c, x, 535, keyWidth - 5, 61, pink,
          border: ink, stroke: 2);

      text(c, names[i], x + 8, 539, size: 19);

      rect(c, x + 115, 543, 72, 42,
          const Color(0xFFEADDE8));

      text(c, symbols[i], x + 132, 543,
          size: 31, color: const Color(0xFF164B46));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / w, size.height / h);

    rect(canvas, 0, 0, w, h, bg, border: ink);

    topPipes(canvas);
    interlockPanel(canvas);

    scaleUnit(canvas, 1050, 205, 'B321', '1483 kg', '44 %');
    scaleUnit(canvas, 1320, 205, 'B322', '1769 kg', '88 %');
    scaleUnit(canvas, 1810, 205, 'B311', '7887 kg', '59 %');
    scaleUnit(canvas, 2580, 205, 'B312', '2344 kg', '59 %');

    final sim = processSimulation;

    if (sim != null) {
      sandSilo(canvas, sim);
      sandConveyorSystem(canvas, sim);
      emergencyStopButton(canvas, sim);
    }

    station(canvas, 650, 'PP (1)', demand: true);
    station(canvas, 1230, 'PP (2)', demand: true);
    station(canvas, 1810, 'PM (3)', demand: false);
    station(canvas, 2390, 'GP (4)', demand: false, greenLamp: true);

    for (final x in [1150.0, 1420.0, 1910.0, 2680.0]) {
      pipe(canvas, [
        Offset(x, 331),
        Offset(x, 365),
        Offset(x + 80, 365),
        Offset(x + 80, 410),
      ], color: ink, width: 4);

      valve(canvas, x, 365);
    }

    alarmPanel(canvas);
    dischargeHopper(canvas);
    functionKeys(canvas);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LowerProcessPainter oldDelegate) {
    return oldDelegate.simulations != simulations;
  }
}
