
import 'package:flutter/material.dart';

class ScadaHeader extends StatelessWidget {
  const ScadaHeader({
    super.key,
    required this.running,
  });

  final bool running;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      color: const Color(0xFF17232B),
      child: Row(
        children: [
          const Icon(
            Icons.factory,
            color: Colors.white,
            size: 26,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'MIXER SCADA HMI',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: running ? Colors.green : Colors.red,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              running ? 'RUNNING' : 'STOPPED',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
