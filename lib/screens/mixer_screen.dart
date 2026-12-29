
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../painters/three_lignes_painter.dart';
import '../state/mixer_simulation.dart';
import '../models/equipment.dart';
import '../widgets/equipment_details_sheet.dart';

class MixerScreen extends StatefulWidget {
  const MixerScreen({super.key});

  @override
  State<MixerScreen> createState() => _MixerScreenState();
}

class _MixerScreenState extends State<MixerScreen> {
  late final List<MixerSimulation> _simulations;
  late final List<Equipment> _equipment;

  static const double lineWidth = 1216;
  static const double lowerProcessTop = 1280;

  // مواقع مفاتيح الكهرباء الثلاثة في لوحة SCADA السفلية.
  static const List<Rect> _powerButtonBounds = [
    Rect.fromLTWH(555, 198, 48, 31),
    Rect.fromLTWH(555, 237, 48, 31),
    Rect.fromLTWH(555, 276, 48, 31),
  ];

  // موقع زر M الأصفر الصحيح بجانب الخلاط.
  // يتكرر نفس الموقع في كل خط إنتاج.
  static const Rect _mButtonBounds = Rect.fromLTWH(
    729,
    190,
    55,
    48,
  );

  List<Equipment> _createBaseEquipment() {
    return [
      Equipment(
        id: '1B401',
        name: 'صومعة الرمل',
        kind: EquipmentKind.silo,
        bounds: Rect.fromLTWH(115, 60, 185, 380),
        description: 'صومعة تخزين الرمل.',
      ),
      Equipment(
        id: '1B102',
        name: 'قمع التغذية العلوي',
        kind: EquipmentKind.hopper,
        bounds: Rect.fromLTWH(1012, 182, 174, 94),
      ),
      Equipment(
        id: '1H120',
        name: 'قمع المواد',
        kind: EquipmentKind.hopper,
        bounds: Rect.fromLTWH(1037, 333, 131, 128),
      ),
      Equipment(
        id: '1B101',
        name: 'قمع الرمل الأول',
        kind: EquipmentKind.hopper,
        bounds: Rect.fromLTWH(117, 618, 205, 131),
      ),
      Equipment(
        id: '1B120',
        name: 'قمع الرمل الثاني',
        kind: EquipmentKind.hopper,
        bounds: Rect.fromLTWH(487, 619, 133, 140),
      ),
      Equipment(
        id: '1B103',
        name: 'قمع التغذية الثالث',
        kind: EquipmentKind.hopper,
        bounds: Rect.fromLTWH(777, 620, 170, 107),
      ),
      Equipment(
        id: 'V101',
        name: 'صمام التحكم الأول',
        kind: EquipmentKind.valve,
        bounds: Rect.fromLTWH(830, 510, 55, 60),
      ),
      Equipment(
        id: 'V102',
        name: 'صمام الماء',
        kind: EquipmentKind.valve,
        bounds: Rect.fromLTWH(835, 730, 60, 60),
        description: 'صمام فتح وإغلاق الماء.',
      ),
      Equipment(
        id: 'V103',
        name: 'صمام التحكم الثالث',
        kind: EquipmentKind.valve,
        bounds: Rect.fromLTWH(990, 435, 60, 60),
      ),
      Equipment(
        id: '1R201',
        name: 'الخلاط الرئيسي',
        kind: EquipmentKind.mixer,
        bounds: Rect.fromLTWH(130, 905, 402, 162),
        description: 'الخلاط الرئيسي لعملية المزج.',
      ),
      Equipment(
        id: 'CTRL01',
        name: 'لوحة تشغيل الخلاط',
        kind: EquipmentKind.panel,
        bounds: Rect.fromLTWH(622, 853, 508, 237),
        description: 'لوحة التحكم والتشغيل والإنذارات.',
      ),
      Equipment(
        id: 'A301',
        name: 'محرك الخلاط',
        kind: EquipmentKind.motor,
        bounds: Rect.fromLTWH(547, 1139, 60, 95),
      ),
      Equipment(
        id: '1E201',
        name: 'ميزان الوزن',
        kind: EquipmentKind.meter,
        bounds: Rect.fromLTWH(245, 1118, 183, 113),
      ),
    ];
  }

  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );

    _simulations = [
      MixerSimulation(),
      MixerSimulation(),
      MixerSimulation(),
    ];

    final baseEquipment = _createBaseEquipment();
    _equipment = [];

    for (int line = 1; line <= 3; line++) {
      final offset = (line - 1) * lineWidth;

      for (final item in baseEquipment) {
        _equipment.add(
          Equipment(
            id: 'L$line-${item.id}',
            name: item.name,
            kind: item.kind,
            bounds: item.bounds.shift(
              Offset(offset, 0),
            ),
            description: 'Ligne $line - ${item.description}',
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    for (final simulation in _simulations) {
      simulation.dispose();
    }

    SystemChrome.setPreferredOrientations([]);
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );

    super.dispose();
  }

  bool _handleLowerProcessTap(Offset position) {
    final lowerY = position.dy - lowerProcessTop;

    if (lowerY < 0 || lowerY > 608) {
      return false;
    }

    final sim = _simulations[0];

    // زر الإيقاف العام.
    if ((position - Offset(600, lowerProcessTop + 355)).distance <= 32) {
      setState(() {
        if (sim.conveyorEmergencyStopped) {
          sim.releaseConveyorStop();
        } else {
          sim.stopAllConveyors();
        }
      });

      return true;
    }

    // صمام مخرج الصومعة.
    if ((position - Offset(800, lowerProcessTop + 390)).distance <= 30) {
      setState(() {
        if (sim.conveyorEmergencyStopped) {
          sim.releaseConveyorStop();
        }
        sim.toggleSandDischarge();
      });

      return true;
    }

    // السير الصغير.
    if (position.dx >= 800 &&
        position.dx <= 1010 &&
        lowerY >= 375 &&
        lowerY <= 415) {
      setState(() {
        if (!sim.conveyorEmergencyStopped) {
          sim.toggleSmallConveyor();
        }
      });

      return true;
    }

    // السير رقم 4.
    if (position.dx >= 1015 &&
        position.dx <= 1420 &&
        lowerY >= 375 &&
        lowerY <= 415) {
      setState(() {
        if (!sim.conveyorEmergencyStopped) {
          sim.toggleConveyor4();
        }
      });

      return true;
    }

    // السير الطويل.
    if (position.dx >= 1425 &&
        position.dx <= 2940 &&
        lowerY >= 375 &&
        lowerY <= 415) {
      setState(() {
        if (!sim.conveyorEmergencyStopped) {
          sim.toggleLongConveyor();
        }
      });

      return true;
    }

    // PP1.
    if ((position - Offset(1150, lowerProcessTop + 454)).distance <= 35) {
      setState(() {
        if (!sim.conveyorEmergencyStopped) {
          sim.selectSandDestination(SandDestination.pp1);
        }
      });

      return true;
    }

    // PP2.
    if ((position - Offset(1730, lowerProcessTop + 454)).distance <= 35) {
      setState(() {
        if (!sim.conveyorEmergencyStopped) {
          sim.selectSandDestination(SandDestination.pp2);
        }
      });

      return true;
    }

    // PM3.
    if ((position - Offset(2310, lowerProcessTop + 454)).distance <= 35) {
      setState(() {
        if (!sim.conveyorEmergencyStopped) {
          sim.selectSandDestination(SandDestination.pm3);
        }
      });

      return true;
    }

    // GP4.
    if ((position - Offset(2890, lowerProcessTop + 454)).distance <= 35) {
      setState(() {
        if (!sim.conveyorEmergencyStopped) {
          sim.selectSandDestination(SandDestination.gp4);
        }
      });

      return true;
    }

    return false;
  }

  void _onDrawingTap(TapUpDetails details) {
    final position = details.localPosition;

    // أولاً: معالجة أزرار المنطقة السفلية.
    if (_handleLowerProcessTap(position)) {
      return;
    }

    // مفاتيح الكهرباء الثلاثة.
    for (int i = 0; i < 3; i++) {
      final buttonBounds = _powerButtonBounds[i].shift(
        Offset(0, lowerProcessTop),
      );

      if (buttonBounds.contains(position)) {
        _simulations[i].togglePower();
        return;
      }
    }

    // أزرار M الصحيحة للخطوط الثلاثة.
    for (int i = 0; i < 3; i++) {
      final buttonBounds = _mButtonBounds.shift(
        Offset(i * lineWidth, 0),
      );

      if (buttonBounds.contains(position)) {
        _simulations[i].toggleRun();
        return;
      }
    }

    // تفاصيل المعدات.
    for (final item in _equipment.reversed) {
      if (item.bounds.contains(position)) {
        final lineNumber = int.parse(
          item.id.substring(1, 2),
        );

        final simulation = _simulations[lineNumber - 1];

        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: const Color(0xFF1B252D),
          builder: (context) {
            return EquipmentDetailsSheet(
              equipment: item,
              simulation: simulation,
            );
          },
        );

        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF087D91),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return InteractiveViewer(
            minScale: 0.2,
            maxScale: 4.0,
            constrained: true,
            boundaryMargin: const EdgeInsets.all(100),
            child: SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: FittedBox(
                fit: BoxFit.contain,
                alignment: Alignment.center,
                child: SizedBox(
                  width: lineWidth * 3,
                  height: ThreeLignesPainter.h,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: _onDrawingTap,
                    child: CustomPaint(
                      size: Size(
                        lineWidth * 3,
                        ThreeLignesPainter.h,
                      ),
                      painter: ThreeLignesPainter(
                        simulation1: _simulations[0],
                        simulation2: _simulations[1],
                        simulation3: _simulations[2],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
