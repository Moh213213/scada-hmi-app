
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../painters/three_lignes_painter.dart';
import '../state/mixer_simulation.dart';
import '../models/equipment.dart';
import '../widgets/equipment_details_sheet.dart';
import '../widgets/scada_header.dart';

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

  // مفاتيح الكهرباء I الثلاثة.
  static const Rect _iButtonBounds = Rect.fromLTWH(
    24,
    36,
    68,
    65,
  );

  // أزرار تشغيل الخلاطات M.
  static const Rect _mButtonBounds = Rect.fromLTWH(
    33,
    466,
    48,
    42,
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

    // إخفاء أشرطة النظام السوداء.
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

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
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

    // السير الصغير الخارج من الصومعة.
    if (position.dx >= 800 &&
        position.dx <= 1010 &&
        lowerY >= 375 &&
        lowerY <= 415) {
      setState(() {
        if (sim.conveyorEmergencyStopped) {
          return;
        }
        sim.toggleSmallConveyor();
      });

      return true;
    }

    // السير رقم 4.
    if (position.dx >= 1015 &&
        position.dx <= 1420 &&
        lowerY >= 375 &&
        lowerY <= 415) {
      setState(() {
        if (sim.conveyorEmergencyStopped) {
          return;
        }
        sim.toggleConveyor4();
      });

      return true;
    }

    // السير الطويل.
    if (position.dx >= 1425 &&
        position.dx <= 2940 &&
        lowerY >= 375 &&
        lowerY <= 415) {
      setState(() {
        if (sim.conveyorEmergencyStopped) {
          return;
        }
        sim.toggleLongConveyor();
      });

      return true;
    }

    // اختيار وجهة الرمل: PP1.
    if ((position - Offset(1150, lowerProcessTop + 454)).distance <= 35) {
      setState(() {
        if (!sim.conveyorEmergencyStopped) {
          sim.selectSandDestination(SandDestination.pp1);
        }
      });

      return true;
    }

    // اختيار وجهة الرمل: PP2.
    if ((position - Offset(1730, lowerProcessTop + 454)).distance <= 35) {
      setState(() {
        if (!sim.conveyorEmergencyStopped) {
          sim.selectSandDestination(SandDestination.pp2);
        }
      });

      return true;
    }

    // اختيار وجهة الرمل: PM3.
    if ((position - Offset(2310, lowerProcessTop + 454)).distance <= 35) {
      setState(() {
        if (!sim.conveyorEmergencyStopped) {
          sim.selectSandDestination(SandDestination.pm3);
        }
      });

      return true;
    }

    // اختيار وجهة الرمل: GP4.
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

    if (_handleLowerProcessTap(position)) {
      return;
    }

    // مفاتيح الكهرباء I: كل مفتاح يتحكم في خط مستقل.
    for (int i = 0; i < 3; i++) {
      final offset = i * lineWidth;

      final buttonBounds = _iButtonBounds.shift(
        Offset(offset, 0),
      );

      if (buttonBounds.contains(position)) {
        setState(() {
          _simulations[i].togglePower();
        });

        return;
      }
    }

    // أزرار تشغيل الخلاطات M الثلاثة.
    for (int i = 0; i < 3; i++) {
      final offset = i * lineWidth;

      final buttonBounds = _mButtonBounds.shift(
        Offset(offset, 0),
      );

      if (buttonBounds.contains(position)) {
        setState(() {
          _simulations[i].toggleRun();
        });

        return;
      }
    }

    // الضغط على المعدات لعرض تفاصيلها.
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

  Widget _lineButton(int index) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: ElevatedButton(
          onPressed: () {
            setState(() {
              _simulations[index].toggleRun();
            });
          },
          child: Text(
            'Ligne ${index + 1}\n'
            '${_simulations[index].running ? 'STOP' : 'START'}',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _functionKeyBar() {
    return Container(
      width: double.infinity,
      color: const Color(0xFF17232B),
      padding: const EdgeInsets.symmetric(
        horizontal: 5,
        vertical: 5,
      ),
      child: Row(
        children: List.generate(
          12,
          (index) {
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 1,
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 7,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFE6EF),
                  border: Border.all(
                    color: const Color(0xFF8C7A8B),
                  ),
                ),
                child: Text(
                  'F${index + 1}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111820),
      body: Column(
        children: [
          AnimatedBuilder(
            animation: Listenable.merge(_simulations),
            builder: (context, child) {
              return ScadaHeader(
                running: _simulations.any(
                  (simulation) => simulation.running,
                ),
              );
            },
          ),
          Expanded(
            child: InteractiveViewer(
              minScale: 0.2,
              maxScale: 3.0,
              constrained: false,
              boundaryMargin: const EdgeInsets.all(100),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: _onDrawingTap,
                child: CustomPaint(
                  size: const Size(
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
          Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                _lineButton(0),
                _lineButton(1),
                _lineButton(2),
              ],
            ),
          ),
          _functionKeyBar(),
        ],
      ),
    );
  }
}
