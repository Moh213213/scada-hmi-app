import 'dart:ui';

enum EquipmentKind { silo, hopper, valve, meter, mixer, motor, panel, conveyor, sensor }

class Equipment {
  const Equipment({required this.id, required this.name, required this.kind, required this.bounds, this.description = ''});
  final String id;
  final String name;
  final EquipmentKind kind;
  /// Bounds in the reference drawing coordinate system (1216 x 1280).
  final Rect bounds;
  final String description;
}
