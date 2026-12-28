
import 'package:flutter/material.dart';
import '../state/mixer_simulation.dart';

/// Shared lower SCADA process section.
/// Reconstructed to follow the original reference layout.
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

  final Paint p = Paint()..isAntiAlias = true;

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
    rect(c, x, y, width, height, pale, stroke: ink,);
    text(c, value, x + 7, y + 4, size: 17);
  }

  void check(Canvas c, double x, double y, {bool active = true}) {
    rect(c, x, y, 48, 31, pale);
    text(c, active ? '✓' : '✕', x + 12, y - 1,
        size: 25, color: active ? const Color(0xFF168A37) : Colors.red);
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
      digital(c, 430, y + 1, '0', width: 55);
      digital(c, 492, y + 1, '0', width: 55);
      cross(c, 555, y + 1);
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
    rect(c, x, y, 205, 126, pink, stroke: ink, stroke: 3);

    rect(c, x + 9, y + 8, 187, 27, const Color(0xFFEADBE8));
    text(c, tag, x + 18, y + 10, size: 19);

    rect(c, x + 12, y + 42, 180, 39, const Color(0xFF171923));
    text(c, weight, x + 25, y + 46,
        size: 25, color: const Color(0xFFE9E4D0));

    rect(c, x + 12, y + 87, 180, 27, pale);
    text(c, percent, x + 28, y + 90, size: 19);

    rect(c, x - 12, y + 45, 12, 12, const Color(0xFFFFD52A));
    rect(c, x - 12, y + 70, 12, 12, const Color(0xFFFFD52A));
    rect(c, x + 205, y + 45, 12, 12, const Color(0xFFFFD52A));

    text(c, 'H3120', x + 70, y + 116, size: 12);
  }

  void station(Canvas c, double x, String label,
      {bool demand = true, bool greenLamp = false}) {
    // Separate conveyor section.
    rect(c, x, 468, 555, 18, const Color(0xFF17191C), stroke: ink);

    for (double i = 8; i < 550; i += 27) {
      pipe(c, [
        Offset(x + i, 470),
        Offset(x + i, 484),
      ], color: const Color(0xFF7E8A90), width: 2);
    }

    // Pink independent station frame.
    rect(c, x + 205, 422, 350, 65,
        const Color(0xFF16AFC0), stroke: ink, stroke: 3);
    rect(c, x + 225, 430, 255, 48, pink, stroke: ink, stroke: 2);

    // Station name above its own frame.
    rect(c, x + 95, 410, 105, 36, cyan, stroke: ink, stroke: 2);
    text(c, label, x + 108, 415, size: 22);

    if (demand) {
      rect(c, x + 245, 439, 180, 29, green, stroke: ink, stroke: 2);
      text(c, 'demande', x + 270, 442, size: 20);
    } else {
      rect(c, x + 245, 439, 180, 29, pink, stroke: ink, stroke: 2);
      text(c, 'commande', x + 265, 442, size: 17);
    }

    p
      ..color = pink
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

    // Four red acknowledgement indicators.
    if (label == 'GP (4)') {
      for (int i = 0; i < 4; i++) {
        rect(c, x + 5 + i * 72, 390, 65, 28, Colors.red);
        text(c, 'ACK', x + 13 + i * 72, 393,
            size: 17, color: Colors.white);
      }
    }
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

    for (final x in [850.0, 1090.0, 1330.0, 1570.0, 1810.0, 2050.0]) {
      valve(c, x, 80);
    }
  }

  void alarmPanel(Canvas c) {
    rect(c, 2945, 25, 680, 190, pale, stroke: ink, stroke: 3);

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
      digital(c, 3400, y - 2, i < 3 ? '0' : '0', width: 45);
      rect(c, 3450, y - 2, 55, 30,
          i < 3 ? const Color(0xFFE5F0E5) : Colors.red);
      text(c, i < 3 ? '✓' : 'X', 3465, y, size: 21,
          color: i < 3 ? green : Colors.white);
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

    rect(canvas, 0, 0, w, h, bg, stroke: ink,);

    // Upper process pipework and instruments.
    topPipes(canvas);

    // Left interlock and compressed-air panel.
    interlockPanel(canvas);

    // Four independent weighing units.
    scaleUnit(canvas, 1050, 205, 'B321', '1483 kg', '44 %');
    scaleUnit(canvas, 1320, 205, 'B322', '1769 kg', '88 %');
    scaleUnit(canvas, 1810, 205, 'B311', '7887 kg', '59 %');
    scaleUnit(canvas, 2580, 205, 'B312', '2344 kg', '59 %');

    // Four physically separate lower process stations.
    station(canvas, 650, 'PP (1)', demand: true);
    station(canvas, 1230, 'PP (2)', demand: true);
    station(canvas, 1810, 'PM (3)', demand: false);
    station(canvas, 2390, 'GP (4)', demand: false, greenLamp: true);

    // Connections from scales to their respective process units.
    for (final x in [1150.0, 1420.0, 1910.0, 2680.0]) {
      pipe(canvas, [
        Offset(x, 331),
        Offset(x, 365),
        Offset(x + 80, 365),
        Offset(x + 80, 410),
      ], color: ink, width: 4);
      valve(canvas, x, 365);
    }

    // Alarm and command area on the right.
    alarmPanel(canvas);
    dischargeHopper(canvas);

    // Original-style function key strip.
    functionKeys(canvas);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LowerProcessPainter oldDelegate) {
    return oldDelegate.simulations != simulations;
  }
}
