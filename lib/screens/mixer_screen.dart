
import 'package:flutter/material.dart';

import '../painters/ligne1_painter.dart';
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
  late final MixerSimulation _simulation;

  final List<Equipment> _equipment = [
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

  @override
  void initState() {
    super.initState();
    _simulation = MixerSimulation();
  }

  @override
  void dispose() {
    _simulation.dispose();
    super.dispose();
  }

  void _onDrawingTap(TapUpDetails details) {
    final position = details.localPosition;

    for (final item in _equipment.reversed) {
      if (item.bounds.contains(position)) {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: const Color(0xFF1B252D),
          builder: (context) {
            return EquipmentDetailsSheet(
              equipment: item,
              simulation: _simulation,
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
      backgroundColor: const Color(0xFF111820),
      body: SafeArea(
        child: Column(
          children: [
            AnimatedBuilder(
              animation: _simulation,
              builder: (context, child) {
                return ScadaHeader(
                  running: _simulation.running,
                );
              },
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final scale = [
                    constraints.maxWidth / Ligne1Painter.w,
                    constraints.maxHeight / Ligne1Painter.h,
                  ].reduce((a, b) => a < b ? a : b);

                  return Center(
                    child: InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: SizedBox(
                        width: Ligne1Painter.w * scale,
                        height: Ligne1Painter.h * scale,
                        child: FittedBox(
                          fit: BoxFit.fill,
                          child: SizedBox(
                            width: Ligne1Painter.w,
                            height: Ligne1Painter.h,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapUp: _onDrawingTap,
                              child: CustomPaint(
                                size: const Size(
                                  Ligne1Painter.w,
                                  Ligne1Painter.h,
                                ),
                                painter: Ligne1Painter(
                                  simulation: _simulation,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _simulation.toggleRun,
                      icon: Icon(
                        _simulation.running
                            ? Icons.stop
                            : Icons.play_arrow,
                      ),
                      label: Text(
                        _simulation.running ? 'STOP' : 'START',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _simulation.toggleValve,
                      icon: const Icon(Icons.tune),
                      label: Text(
                        _simulation.valveOpen
                            ? 'CLOSE VALVE'
                            : 'OPEN VALVE',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
