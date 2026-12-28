
import 'package:flutter/material.dart';
import '../state/mixer_simulation.dart';

/// Vector reconstruction of Ligne 1.
/// Reference canvas: 1216 x 1280.
class Ligne1Painter extends CustomPainter {
  Ligne1Painter({
    required this.simulation,
    this.backgroundColor = const Color(0xFF07551D),
  }) : super(repaint: simulation);

  final MixerSimulation simulation;
  final Color backgroundColor;

  static const double w = 1216, h = 1280;

  static const Color green = Color(0xFF07551D);
  static const Color pink = Color(0xFFE5B9D7);
  static const Color purple = Color(0xFF741A83);
  static const Color blue = Color(0xFF1645E9);
  static const Color ink = Color(0xFF111111);

  final Paint _p = Paint()..isAntiAlias = true;

  void rect(
    Canvas c,
    double x,
    double y,
    double rw,
    double rh,
    Color color, {
    Color? stroke,
    double sw = 2,
    double radius = 0,
  }) {
    _p
      ..color = color
      ..style = PaintingStyle.fill
      ..strokeWidth = sw;

    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, rw, rh),
      Radius.circular(radius),
    );

    c.drawRRect(r, _p);

    if (stroke != null) {
      _p
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw;

      c.drawRRect(r, _p);
      _p.style = PaintingStyle.fill;
    }
  }

  void line(
    Canvas c,
    Offset a,
    Offset b, {
    Color color = ink,
    double sw = 3,
  }) {
    _p
      ..color = color
      ..strokeWidth = sw
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    c.drawLine(a, b, _p);
    _p.style = PaintingStyle.fill;
  }

  void txt(
    Canvas c,
    String s,
    double x,
    double y,
    double size, {
    Color color = ink,
    FontWeight weight = FontWeight.w600,
    double maxWidth = 300,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: weight,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: maxWidth);

    tp.paint(c, Offset(x, y));
  }

  void boxLabel(
    Canvas c,
    String s,
    double x,
    double y,
    double rw,
    double rh, {
    Color fill = pink,
    double size = 22,
  }) {
    rect(c, x, y, rw, rh, fill, stroke: ink, sw: 2);
    txt(c, s, x + 8, y + 3, size);
  }

  void pipe(
    Canvas c,
    List<Offset> pts, {
    Color color = const Color(0xFF031E0A),
    double sw = 4,
  }) {
    for (var i = 0; i < pts.length - 1; i++) {
      line(c, pts[i], pts[i + 1], color: color, sw: sw);
    }
  }

  void valve(Canvas c, double x, double y, {bool open = false}) {
    final path = Path()
      ..moveTo(x - 13, y - 18)
      ..lineTo(x, y)
      ..lineTo(x - 13, y + 18)
      ..close();

    final path2 = Path()
      ..moveTo(x + 13, y - 18)
      ..lineTo(x, y)
      ..lineTo(x + 13, y + 18)
      ..close();

    _p
      ..color = const Color(0xFFF8F1F8)
      ..style = PaintingStyle.fill;

    c.drawPath(path, _p);
    c.drawPath(path2, _p);

    _p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    c.drawPath(path, _p);
    c.drawPath(path2, _p);
    _p.style = PaintingStyle.fill;

    if (open) {
      line(
        c,
        Offset(x - 8, y - 22),
        Offset(x + 8, y + 22),
        color: Colors.green,
        sw: 4,
      );
    }
  }

  // قادوس مع مستوى تعبئة متغير حسب كمية المادة.
  void hopper(
    Canvas c,
    double x,
    double y,
    double rw,
    double rh,
    String tag,
    String value, {
    Color fill = pink,
    Color materialColor = const Color(0xFFB5A27A),
    double levelPercent = 0,
  }) {
    final path = Path()
      ..moveTo(x, y)
      ..lineTo(x + rw, y)
      ..lineTo(x + rw * .78, y + rh * .65)
      ..lineTo(x + rw * .60, y + rh * .88)
      ..lineTo(x + rw * .40, y + rh * .88)
      ..lineTo(x + rw * .22, y + rh * .65)
      ..close();

    // جسم القادوس.
    _p
      ..color = fill
      ..style = PaintingStyle.fill;

    c.drawPath(path, _p);

    // مستوى المادة داخل القادوس.
    final level = levelPercent.clamp(0.0, 100.0);

    if (level > 0) {
      c.save();
      c.clipPath(path);

      final bodyBottom = y + rh * .88;
      final bodyHeight = rh * .88;
      final materialHeight = bodyHeight * level / 100;

      _p
        ..color = materialColor
        ..style = PaintingStyle.fill;

      c.drawRect(
        Rect.fromLTWH(
          x,
          bodyBottom - materialHeight,
          rw,
          materialHeight,
        ),
        _p,
      );

      c.restore();
    }

    // حدود القادوس.
    _p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    c.drawPath(path, _p);
    _p.style = PaintingStyle.fill;

    // اسم القادوس.
    txt(c, tag, x + 7, y + 5, 18);

    // شاشة قراءة الوزن أو كمية الماء.
    rect(
      c,
      x + rw * .12,
      y + rh * .30,
      rw * .76,
      25,
      const Color(0xFFF0DDED),
      stroke: ink,
      sw: 1,
    );

    txt(
      c,
      value,
      x + rw * .19,
      y + rh * .30 + 2,
      17,
      maxWidth: rw * .70,
    );

    // مخرج القادوس.
    rect(
      c,
      x + rw * .43,
      y + rh * .87,
      rw * .14,
      17,
      const Color(0xFF5C4A5B),
      stroke: ink,
      sw: 1,
    );

    rect(
      c,
      x + rw * .44,
      y + rh * .75,
      rw * .12,
      10,
      Colors.green,
      stroke: ink,
      sw: 1,
    );
  }

  void silo(Canvas c) {
    rect(
      c,
      115,
      60,
      185,
      302,
      const Color(0xFFD8C8D4),
      stroke: ink,
      sw: 4,
      radius: 8,
    );

    rect(
      c,
      194,
      70,
      24,
      14,
      const Color(0xFFF2D500),
      stroke: ink,
      sw: 2,
    );

    rect(
      c,
      178,
      93,
      55,
      37,
      const Color(0xFF6B6570),
      stroke: ink,
      sw: 3,
    );

    final tri = Path()
      ..moveTo(190, 102)
      ..lineTo(220, 102)
      ..lineTo(205, 120)
      ..close();

    _p
      ..color = Colors.green
      ..style = PaintingStyle.fill;

    c.drawPath(tri, _p);

    _p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    c.drawPath(tri, _p);
    _p.style = PaintingStyle.fill;

    txt(c, '1B401', 164, 160, 24, color: Colors.white);
    txt(c, 'sable', 169, 202, 21, color: Colors.white);

    rect(
      c,
      177,
      270,
      66,
      30,
      const Color(0xFFD7C7D5),
      stroke: ink,
      sw: 2,
    );

    txt(c, 'VS', 193, 273, 21);

    final funnel = Path()
      ..moveTo(116, 362)
      ..lineTo(299, 362)
      ..lineTo(262, 417)
      ..lineTo(227, 440)
      ..lineTo(188, 440)
      ..lineTo(153, 417)
      ..close();

    _p
      ..color = const Color(0xFFD8C8D4)
      ..style = PaintingStyle.fill;

    c.drawPath(funnel, _p);

    _p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    c.drawPath(funnel, _p);
    _p.style = PaintingStyle.fill;

    pipe(c, [
      const Offset(206, 440),
      const Offset(206, 457),
      const Offset(292, 457),
    ]);

    txt(c, '1H101', 224, 443, 17);
  }

  void controller(
    Canvas c,
    double x,
    double y,
    double rw,
    double rh, {
    bool bluePanel = false,
  }) {
    rect(
      c,
      x,
      y,
      rw,
      rh,
      bluePanel ? blue : const Color(0xFFD9BBD3),
      stroke: ink,
      sw: 3,
    );

    rect(
      c,
      x + 9,
      y + 10,
      48,
      42,
      const Color(0xFFFFD92B),
      stroke: ink,
      sw: 2,
    );

    txt(c, 'M', x + 22, y + 13, 29);

    rect(
      c,
      x + 69,
      y + 10,
      44,
      42,
      const Color(0xFFAAA0B0),
      stroke: ink,
      sw: 2,
    );

    rect(
      c,
      x + 122,
      y + 10,
      48,
      42,
      const Color(0xFFB9B1BF),
      stroke: ink,
      sw: 2,
    );

    txt(c, '➜', x + 128, y + 8, 30);

    rect(
      c,
      x + rw - 67,
      y + 10,
      52,
      42,
      const Color(0xFFE8D6E7),
      stroke: ink,
      sw: 2,
    );

    txt(
      c,
      'Q',
      x + rw - 53,
      y + 13,
      28,
      color: const Color(0xFFFFD82B),
    );

    rect(
      c,
      x + 8,
      y + 64,
      rw - 16,
      27,
      const Color(0xFFF1DFEF),
      stroke: ink,
      sw: 1,
    );

    txt(c, 'AUTO MODE', x + 14, y + 64, 19);

    rect(
      c,
      x + 8,
      y + 93,
      rw - 16,
      27,
      const Color(0xFFF1DFEF),
      stroke: ink,
      sw: 1,
    );

    txt(c, 'STATUS READY', x + 14, y + 93, 18);

    rect(
      c,
      x + 8,
      y + 122,
      rw - 16,
      17,
      const Color(0xFFE8D8E7),
      stroke: ink,
      sw: 1,
    );
  }

  void mixer(Canvas c) {
    rect(
      c,
      130,
      905,
      402,
      162,
      const Color(0xFF006A20),
      stroke: ink,
      sw: 4,
      radius: 12,
    );

    rect(
      c,
      148,
      940,
      365,
      105,
      const Color(0xFF087A2B),
      stroke: ink,
      sw: 3,
      radius: 8,
    );

    // مستوى التعبئة: الخلاط يمتلئ باللون الأسود.
    final level = simulation.mixer1LevelPercent.clamp(0.0, 50.0);
    final fillHeight = 105 * level / 100;

    if (fillHeight > 0) {
      rect(
        c,
        151,
        1042 - fillHeight,
        359,
        fillHeight,
        Colors.black,
        radius: 5,
      );
    }

    txt(
      c,
      '1R201',
      207,
      910,
      25,
      color: Colors.white,
      weight: FontWeight.bold,
    );

    line(
      c,
      const Offset(165, 964),
      const Offset(495, 964),
      color: const Color(0xFFB7D6B8),
      sw: 5,
    );

    line(
      c,
      const Offset(165, 1030),
      const Offset(495, 1030),
      color: const Color(0xFFB7D6B8),
      sw: 5,
    );

    for (final x in [166.0, 500.0]) {
      _p
        ..color = const Color(0xFFEADBEA)
        ..style = PaintingStyle.fill;

      c.drawCircle(Offset(x, 981), 18, _p);

      _p
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;

      c.drawCircle(Offset(x, 981), 18, _p);
    }

    for (final point in [
      const Offset(174, 1035),
      const Offset(493, 1035),
      const Offset(335, 1052),
    ]) {
      _p
        ..color = Colors.white
        ..style = PaintingStyle.fill;

      c.drawCircle(point, 10, _p);

      _p
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      c.drawCircle(point, 10, _p);
    }

    rect(
      c,
      210,
      986,
      70,
      55,
      const Color(0xFFE7CFE2),
      stroke: ink,
      sw: 2,
    );

    txt(
      c,
      '${simulation.mixer1LevelPercent.toStringAsFixed(0)}%',
      220,
      987,
      23,
    );

    txt(
      c,
      '${simulation.mixer1LoadKg.toStringAsFixed(0)} kg',
      220,
      1014,
      18,
    );

    rect(c, 49, 954, 78, 29, pink, stroke: ink);
    txt(c, '0 A', 66, 957, 20);

    rect(c, 541, 954, 78, 29, pink, stroke: ink);
    txt(c, '0 A', 558, 957, 20);

    final imp = Path()
      ..moveTo(304, 1072)
      ..lineTo(347, 1072)
      ..lineTo(325, 1112)
      ..close();

    _p
      ..color = Colors.green
      ..style = PaintingStyle.fill;

    c.drawPath(imp, _p);

    _p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    c.drawPath(imp, _p);
    _p.style = PaintingStyle.fill;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / w, size.height / h);

    rect(canvas, 0, 0, w, h, backgroundColor);

    rect(
      canvas,
      0,
      0,
      w,
      h,
      backgroundColor,
      stroke: const Color(0xFF102D18),
      sw: 8,
    );

    rect(
      canvas,
      24,
      36,
      68,
      65,
      const Color(0xFFD9D1DA),
      stroke: ink,
      sw: 3,
    );

    // مفتاح الكهرباء I:
    // أخضر عند توصيل الكهرباء، وأزرق عند فصلها.
    rect(
      canvas,
      32,
      44,
      52,
      49,
      simulation.powerOn
          ? Colors.green
          : const Color(0xFF173FC5),
      stroke: ink,
      sw: 2,
    );

    rect(
      canvas,
      52,
      44,
      32,
      49,
      const Color(0xFFEFEFEF),
      stroke: ink,
      sw: 1,
    );

    rect(canvas, 24, 111, 58, 57, pink, stroke: ink, sw: 3);
    txt(canvas, '◆', 36, 119, 33, color: purple);

    rect(
      canvas,
      370,
      63,
      226,
      72,
      backgroundColor,
      stroke: ink,
      sw: 3,
    );

    txt(
      canvas,
      'Ligne 1',
      394,
      75,
      43,
      color: ink,
      weight: FontWeight.bold,
    );

    const labels = ['B', 'PRE', 'PF', 'SN'];

    for (var i = 0; i < 4; i++) {
      final x = 758.0 + i * 116;

      rect(
        canvas,
        x,
        18,
        68,
        44,
        i == 0 ? purple : const Color(0xFF5D1820),
        stroke: ink,
        sw: 2,
      );

      txt(canvas, labels[i], x + 15, 20, 25, color: Colors.white);

      for (var j = 0; j < 2; j++) {
        rect(
          canvas,
          x + 20 + j * 45,
          76,
          39,
          26,
          const Color(0xFFE6D9E7),
          stroke: ink,
          sw: 2,
        );

        line(
          canvas,
          Offset(x + 23 + j * 45, 89),
          Offset(x + 54 + j * 45, 89),
          color: purple,
          sw: 3,
        );
      }
    }

    boxLabel(
      canvas,
      '▽     0%',
      652,
      85,
      128,
      33,
      fill: const Color(0xFFE8D9E7),
      size: 20,
    );

    silo(canvas);

    controller(canvas, 720, 180, 278, 148);

    hopper(
      canvas,
      1012,
      182,
      174,
      94,
      '1B102',
      '0.0 kg',
    );

    hopper(
      canvas,
      1037,
      333,
      131,
      128,
      '1H120',
      '0.0kg',
    );

    // لوحة التحكم الخاصة بالمسحوق.
    // قراءة المسحوق الفعلية تظهر في القادوس الثاني.
    controller(canvas, 24, 456, 268, 143);

    controller(canvas, 326, 419, 205, 145);
    controller(canvas, 565, 419, 278, 184, bluePanel: true);

    rect(
      canvas,
      821,
      374,
      68,
      32,
      const Color(0xFF00D4E8),
      stroke: ink,
      sw: 2,
    );

    txt(canvas, 'H2O-1', 827, 377, 20);

    // القادوس الأول: الرمل.
    hopper(
      canvas,
      117,
      618,
      205,
      131,
      'SAND',
      '${simulation.sandWeight.toStringAsFixed(0)} kg',
      fill: const Color(0xFFD8C8D4),
      materialColor: const Color(0xFFB5A27A),
      levelPercent: simulation.sandWeight / 2870 * 100,
    );

    // القادوس الثاني: المسحوق الأبيض.
    hopper(
      canvas,
      487,
      619,
      133,
      140,
      'POWDER',
      '${simulation.whitePowderWeight.toStringAsFixed(1)} kg',
      fill: const Color(0xFFD8C8D4),
      materialColor: Colors.white,
      levelPercent: simulation.whitePowderWeight / 30 * 100,
    );

    // القادوس الثالث: الماء.
    hopper(
      canvas,
      777,
      620,
      170,
      107,
      'WATER',
      '${simulation.waterLiters.toStringAsFixed(1)} L',
      fill: const Color(0xFF67A9E6),
      materialColor: const Color(0xFF00BFFF),
      levelPercent: simulation.waterLiters,
    );

    pipe(canvas, [
      const Offset(224, 749),
      const Offset(224, 785),
      const Offset(320, 785),
      const Offset(320, 905),
    ]);

    pipe(canvas, [
      const Offset(553, 760),
      const Offset(553, 788),
      const Offset(320, 788),
    ]);

    pipe(canvas, [
      const Offset(862, 727),
      const Offset(862, 817),
      const Offset(320, 817),
    ]);

    pipe(canvas, [
      const Offset(1140, 460),
      const Offset(1180, 460),
      const Offset(1180, 484),
      const Offset(980, 484),
    ]);

    valve(canvas, 857, 540);
    valve(canvas, 865, 760, open: simulation.valveOpen);
    valve(canvas, 1018, 465);

    boxLabel(
      canvas,
      '0',
      886,
      526,
      58,
      38,
      fill: const Color(0xFFE9D8E8),
      size: 24,
    );

    // درجة الحرارة فقط؛ قراءة الماء أصبحت في القادوس الثالث.
    rect(
      canvas,
      382,
      837,
      145,
      67,
      pink,
      stroke: ink,
      sw: 3,
    );

    txt(
      canvas,
      'TEMP',
      390,
      839,
      19,
    );

    txt(
      canvas,
      '${simulation.mixerTemperature.toStringAsFixed(1)}°C',
      390,
      870,
      21,
    );

    mixer(canvas);

    // لوحة رقم 2 ووزن الحمولة المنقولة.
    rect(
      canvas,
      622,
      853,
      508,
      237,
      const Color(0xFF00751F),
      stroke: ink,
      sw: 4,
    );

    rect(
      canvas,
      638,
      865,
      54,
      40,
      const Color(0xFFFFD72B),
      stroke: ink,
      sw: 2,
    );

    txt(canvas, 'M', 650, 868, 27);

    boxLabel(
      canvas,
      '${simulation.mixer2WeightKg.toStringAsFixed(0)} kg',
      700,
      865,
      116,
      40,
      fill: pink,
      size: 19,
    );

    rect(
      canvas,
      829,
      865,
      57,
      40,
      const Color(0xFFE2D1E1),
      stroke: ink,
      sw: 2,
    );

    txt(canvas, '↟', 841, 862, 32);

    txt(canvas, '2', 974, 867, 23, color: Colors.black);

    txt(
      canvas,
      '${(simulation.mixer2WeightKg / 3000 * 100).clamp(0, 100).toStringAsFixed(0)}%',
      968,
      909,
      25,
      color: Colors.black,
    );

    // مؤشر مستوى رقم 2.
    rect(
      canvas,
      640,
      925,
      190,
      35,
      const Color(0xFFE8D5E5),
      stroke: ink,
      sw: 2,
    );

    rect(
      canvas,
      640,
      925,
      190 * (simulation.mixer2WeightKg / 3000).clamp(0, 1),
      35,
      Colors.lightGreen,
      stroke: ink,
      sw: 1,
    );

    for (var i = 0; i < 3; i++) {
      rect(
        canvas,
        640 + i * 67,
        975,
        56,
        35,
        const Color(0xFFE8D5E5),
        stroke: ink,
        sw: 2,
      );
    }

    rect(
      canvas,
      703,
      1015,
      65,
      40,
      pink,
      stroke: ink,
      sw: 2,
    );

    txt(canvas, '⚙', 716, 1018, 30);

    rect(
      canvas,
      800,
      1040,
      93,
      38,
      simulation.acknowledged ? Colors.green : Colors.red,
      stroke: ink,
      sw: 3,
    );

    txt(
      canvas,
      'ACK',
      812,
      1042,
      27,
      color: Colors.white,
      weight: FontWeight.bold,
    );

    rect(
      canvas,
      903,
      968,
      217,
      108,
      const Color(0xFFE8D9E8),
      stroke: ink,
      sw: 3,
    );

    for (var i = 0; i < 3; i++) {
      rect(
        canvas,
        912 + i * 68,
        978,
        62,
        65,
        const Color(0xFFF8F1F8),
        stroke: ink,
        sw: 1,
      );
    }

    txt(canvas, '0', 914, 1047, 22);

    rect(
      canvas,
      245,
      1118,
      183,
      113,
      pink,
      stroke: ink,
      sw: 3,
    );

    txt(canvas, '1E201', 253, 1120, 22);

    boxLabel(
      canvas,
      'Q',
      365,
      1130,
      52,
      35,
      fill: pink,
      size: 24,
    );

    boxLabel(
      canvas,
      '0 kg',
      274,
      1180,
      127,
      30,
      fill: pink,
      size: 19,
    );

    rect(
      canvas,
      547,
      1139,
      60,
      95,
      const Color(0xFF00641B),
      stroke: ink,
      sw: 3,
    );

    _p
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(const Offset(578, 1173), 13, _p);

    txt(canvas, 'A301', 546, 1113, 20, color: Colors.white);

    boxLabel(
      canvas,
      'P',
      651,
      1106,
      42,
      33,
      fill: const Color(0xFFE7F2E7),
      size: 22,
    );

    boxLabel(
      canvas,
      '41.4%',
      630,
      1150,
      83,
      31,
      fill: pink,
      size: 19,
    );

    boxLabel(
      canvas,
      'M',
      720,
      1140,
      55,
      40,
      fill: const Color(0xFFFFD72B),
      size: 25,
    );

    boxLabel(
      canvas,
      '2.40 N/cm²',
      630,
      1184,
      142,
      30,
      fill: pink,
      size: 17,
    );

    pipe(
      canvas,
      [
        const Offset(235, 1248),
        const Offset(620, 1248),
      ],
      color: const Color(0xFFE6CFE4),
      sw: 9,
    );

    line(
      canvas,
      const Offset(235, 1248),
      const Offset(620, 1248),
      color: ink,
      sw: 2,
    );

    txt(canvas, '1H301', 548, 1230, 18, color: Colors.white);

    rect(
      canvas,
      670,
      1210,
      54,
      37,
      pink,
      stroke: ink,
      sw: 2,
    );

    txt(canvas, '▽', 681, 1211, 28);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant Ligne1Painter oldDelegate) {
    return oldDelegate.simulation != simulation ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
