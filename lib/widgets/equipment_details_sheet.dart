import 'package:flutter/material.dart';
import '../models/equipment.dart';
import '../state/mixer_simulation.dart';

class EquipmentDetailsSheet extends StatelessWidget {
  const EquipmentDetailsSheet({super.key, required this.equipment, required this.simulation});
  final Equipment equipment;
  final MixerSimulation simulation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: simulation,
      builder: (context, _) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: Colors.white30, borderRadius: BorderRadius.circular(8)))),
            const SizedBox(height: 18),
            Text(equipment.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            Text('Tag: ${equipment.id}  •  ${equipment.kind.name.toUpperCase()}', style: const TextStyle(color: Colors.white60)),
            const SizedBox(height: 10),
            Text(equipment.description.isEmpty ? 'عنصر من مخطط Ligne 1.' : equipment.description),
            const SizedBox(height: 16),
            if (equipment.kind == EquipmentKind.mixer)
              FilledButton.icon(onPressed: simulation.toggleRun, icon: Icon(simulation.running ? Icons.pause : Icons.play_arrow), label: Text(simulation.running ? 'إيقاف المحاكاة' : 'تشغيل المحاكاة')),
            if (equipment.kind == EquipmentKind.valve)
              FilledButton.tonalIcon(onPressed: simulation.toggleValve, icon: const Icon(Icons.tune), label: Text(simulation.valveOpen ? 'إغلاق الصمام (محاكاة)' : 'فتح الصمام (محاكاة)')),
            if (equipment.kind == EquipmentKind.panel)
              FilledButton.tonalIcon(onPressed: simulation.acknowledged ? simulation.resetAlarm : simulation.acknowledge, icon: const Icon(Icons.check), label: Text(simulation.acknowledged ? 'إلغاء ACK' : 'تأكيد ACK')),
            if (equipment.kind == EquipmentKind.meter)
              Text('قراءة تجريبية: ${simulation.sandWeight.toStringAsFixed(1)} kg  •  ماء ${simulation.waterPercent.toStringAsFixed(1)} %'),
            const SizedBox(height: 6),
          ]),
        ),
      ),
    );
  }
}
