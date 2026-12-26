import 'package:flutter/material.dart';

class ScadaHeader extends StatelessWidget {
  const ScadaHeader({super.key, required this.running});
  final bool running;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return Container(
      color: const Color(0xFFD9C9D8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: DefaultTextStyle(
        style: const TextStyle(color: Color(0xFF211A24), fontSize: 11, fontWeight: FontWeight.w700),
        child: Column(children: [
          Row(children: [const Text('Mixer'), const Spacer(), const Text('001'), const Spacer(), Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3), color: running ? Colors.green : Colors.red, child: Text(running ? 'RUN' : 'ALARM', style: const TextStyle(color: Colors.white))), const SizedBox(width: 8), const Text('AM'), const SizedBox(width: 12), Text('${two(now.hour)}:${two(now.minute)}:${two(now.second)}')]),
          const Divider(height: 7, color: Color(0xFF7B6579)),
          Row(children: List.generate(12, (i) => Expanded(child: Container(margin: const EdgeInsets.symmetric(horizontal: 1), padding: const EdgeInsets.symmetric(vertical: 3), alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xFFEFE6EF), border: Border.all(color: const Color(0xFF8C7A8B))), child: Text('F${i + 1}', style: const TextStyle(fontSize: 9))))),
        ]),
      ),
    );
  }
}
