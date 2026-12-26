
import 'package:flutter/material.dart';
import '../models/equipment.dart';
import '../state/mixer_simulation.dart';

class EquipmentDetailsSheet extends StatelessWidget {
  const EquipmentDetailsSheet({
    super.key,
    required this.equipment,
    required this.simulation,
  });

  final Equipment equipment;
  final MixerSimulation simulation;

  Widget _reading(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF263640),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.lightGreenAccent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: simulation,
      builder: (context, _) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white30,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  Text(
                    equipment.name,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    'Tag: ${equipment.id} • ${equipment.kind.name.toUpperCase()}',
                    style: const TextStyle(color: Colors.white60),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    equipment.description.isEmpty
                        ? 'عنصر من مخطط Ligne 1.'
                        : equipment.description,
                  ),

                  const SizedBox(height: 20),

                  if (equipment.kind == EquipmentKind.silo ||
                      equipment.kind == EquipmentKind.hopper ||
                      equipment.kind == EquipmentKind.meter) ...[
                    const Text(
                      'قراءات الوزن والمواد',
                      style: TextStyle(
                        color: Colors.lightGreenAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _reading(
                      'وزن الرمل',
                      '${simulation.sandWeight.toStringAsFixed(1)} kg',
                      Icons.scale,
                    ),
                    _reading(
                      'نسبة الماء',
                      '${simulation.waterPercent.toStringAsFixed(1)} %',
                      Icons.water_drop,
                    ),
                  ],

                  if (equipment.kind == EquipmentKind.mixer) ...[
                    _reading(
                      'درجة الحرارة',
                      '${simulation.mixerTemperature.toStringAsFixed(1)} °C',
                      Icons.thermostat,
                    ),
                    _reading(
                      'سرعة المحرك',
                      '${simulation.mixerSpeed.toStringAsFixed(0)} RPM',
                      Icons.speed,
                    ),
                    _reading(
                      'تيار المحرك',
                      '${simulation.motorCurrent.toStringAsFixed(1)} A',
                      Icons.electric_bolt,
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: simulation.toggleRun,
                        icon: Icon(
                          simulation.running
                              ? Icons.stop
                              : Icons.play_arrow,
                        ),
                        label: Text(
                          simulation.running
                              ? 'إيقاف المحاكاة'
                              : 'تشغيل المحاكاة',
                        ),
                      ),
                    ),
                  ],

                  if (equipment.kind == EquipmentKind.valve) ...[
                    _reading(
                      'حالة الصمام',
                      simulation.valveOpen ? 'مفتوح' : 'مغلق',
                      Icons.tune,
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        onPressed: simulation.toggleValve,
                        icon: const Icon(Icons.water_drop),
                        label: Text(
                          simulation.valveOpen
                              ? 'إغلاق الصمام'
                              : 'فتح الصمام',
                        ),
                      ),
                    ),
                  ],

                  if (equipment.kind == EquipmentKind.motor) ...[
                    _reading(
                      'سرعة المحرك',
                      '${simulation.mixerSpeed.toStringAsFixed(0)} RPM',
                      Icons.speed,
                    ),
                    _reading(
                      'تيار المحرك',
                      '${simulation.motorCurrent.toStringAsFixed(1)} A',
                      Icons.electric_bolt,
                    ),
                  ],

                  if (equipment.kind == EquipmentKind.panel)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        onPressed: simulation.acknowledged
                            ? simulation.resetAlarm
                            : simulation.acknowledge,
                        icon: const Icon(Icons.check),
                        label: Text(
                          simulation.acknowledged
                              ? 'إلغاء ACK'
                              : 'تأكيد ACK',
                        ),
                      ),
                    ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
