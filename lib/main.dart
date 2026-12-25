import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const ScadaHmiApp());
}

class ScadaHmiApp extends StatelessWidget {
  const ScadaHmiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SCADA HMI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E4A52),
      ),
      home: const HmiShellScreen(),
    );
  }
}

class HmiShellScreen extends StatefulWidget {
  const HmiShellScreen({super.key});

  @override
  State<HmiShellScreen> createState() => _HmiShellScreenState();
}

class _HmiShellScreenState extends State<HmiShellScreen> {
  int _activeFunction = 1; // F1 = Mixer, F2 = RetourSable
  bool _alarmAcked = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopAlarmBar(),
            Expanded(
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 4.0,
                child: _buildCurrentScreen(),
              ),
            ),
            _buildBottomFunctionBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_activeFunction) {
      case 1:
        return MixerScreen(
          alarmAcked: _alarmAcked,
          onAck: () => setState(() => _alarmAcked = true),
        );
      case 2:
        return RetourSableScreen(
          alarmAcked: _alarmAcked,
          onAck: () => setState(() => _alarmAcked = true),
        );
      default:
        return Center(
          child: Text(
            'F$_activeFunction — En attente de capture',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
        );
    }
  }

  Widget _buildTopAlarmBar() {
    final screenName = _activeFunction == 1
        ? 'Mixer'
        : _activeFunction == 2
            ? 'RetourSable'
            : 'F$_activeFunction';
    return Column(
      children: [
        Container(
          height: 22,
          color: const Color(0xFFB5B5B5),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: [
              Container(
                width: 14,
                height: 10,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black54, width: 0.7),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0055A4), Colors.white, Color(0xFFEF4135)],
                  ),
                ),
              ),
              Text(
                screenName,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 16),
              const Text('003', style: TextStyle(color: Colors.black, fontSize: 11)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                color: _alarmAcked ? Colors.green[700] : Colors.red[700],
                child: Text(
                  _alarmAcked ? 'OK' : 'A',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              const Text(
                'M',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 24),
              const Text('09:51:55', style: TextStyle(color: Colors.black, fontSize: 11)),
              const SizedBox(width: 16),
              const Text('31.08.2026', style: TextStyle(color: Colors.black, fontSize: 11)),
            ],
          ),
        ),
        Container(
          height: 20,
          width: double.infinity,
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.centerLeft,
          child: const Text(
            'Srv  00198 09:35:30.04 31.08.26 PL00 M 72.6  F551 défaut système de dépoussiérage ventilateur V551',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.black87, fontSize: 10),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomFunctionBar() {
    final labels = {
      1: 'Mixer',
      2: 'Retour',
      3: 'F3',
      4: 'F4',
      5: 'F5',
      6: 'F6',
      7: 'F7',
      8: 'F8',
      9: 'Alarm',
      10: 'Info',
      11: 'Warn',
      12: 'Menu',
    };

    return Container(
      height: 36,
      color: const Color(0xFFD0D0D0),
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: Row(
        children: List.generate(12, (index) {
          final fNum = index + 1;
          final isSelected = _activeFunction == fNum;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: InkWell(
                onTap: () => setState(() => _activeFunction = fNum),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF8FB8D8)
                        : const Color(0xFFE6E6E6),
                    border: Border.all(
                      color: isSelected ? Colors.blue[900]! : Colors.grey[700]!,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'F$fNum',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        labels[fNum] ?? '',
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ======================= شاشة F1: Mixer =======================
class MixerScreen extends StatelessWidget {
  final bool alarmAcked;
  final VoidCallback onAck;

  const MixerScreen({
    super.key,
    required this.alarmAcked,
    required this.onAck,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 7,
          child: Row(
            children: [
              Expanded(
                child: MixerLineColumn(
                  title: 'Ligne 1',
                  bgColor: const Color(0xFF4F7A38),
                  mixerName: '1R201',
                  humidity: '2.71%',
                  temp: '38.7°C',
                  pressure: '41.4%',
                  alarmAcked: alarmAcked,
                  onAck: onAck,
                ),
              ),
              Expanded(
                child: MixerLineColumn(
                  title: 'Ligne 2',
                  bgColor: const Color(0xFF288BA8),
                  mixerName: '2R201',
                  humidity: '2.61%',
                  temp: '40.3°C',
                  pressure: '40.8%',
                  alarmAcked: alarmAcked,
                  onAck: onAck,
                ),
              ),
              Expanded(
                child: MixerLineColumn(
                  title: 'Ligne 3',
                  bgColor: const Color(0xFF9E9448),
                  mixerName: '3R201',
                  humidity: '2.46%',
                  temp: '33.1°C',
                  pressure: '45.9%',
                  alarmAcked: alarmAcked,
                  onAck: onAck,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 3,
          child: Container(
            color: const Color(0xFF007D9E),
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                const _StatusSwitchPanel(
                  showChecks: true,
                  items: [
                    'tension de commande mélangeur 1',
                    'tension de commande mélangeur 2',
                    'tension de commande mélangeur 3',
                  ],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: const [
                      _ConveyorBadge(label: 'PP(1)', state: 'demande'),
                      _ConveyorBadge(label: 'PP(2)', state: 'demande'),
                      _ConveyorBadge(label: 'PM(3)', state: '7887 kg'),
                      _ConveyorBadge(label: 'GP(4)', state: '2344 kg'),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _AckButton(acked: alarmAcked, onTap: onAck),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class MixerLineColumn extends StatefulWidget {
  final String title;
  final Color bgColor;
  final String mixerName;
  final String humidity;
  final String temp;
  final String pressure;
  final bool alarmAcked;
  final VoidCallback onAck;

  const MixerLineColumn({
    super.key,
    required this.title,
    required this.bgColor,
    required this.mixerName,
    required this.humidity,
    required this.temp,
    required this.pressure,
    required this.alarmAcked,
    required this.onAck,
  });

  @override
  State<MixerLineColumn> createState() => _MixerLineColumnState();
}

class _MixerLineColumnState extends State<MixerLineColumn> {
  bool isAuto = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.bgColor,
        border: Border.all(color: Colors.black54, width: 1),
      ),
      padding: const EdgeInsets.all(6),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _MixerPipesPainter()),
          ),
          Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    color: Colors.black87,
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const _TinyBadge(text: 'B'),
                  const _TinyBadge(text: 'PRE'),
                  const _TinyBadge(text: 'PF'),
                  const _TinyBadge(text: 'SN'),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 72,
                    height: 92,
                    child: CustomPaint(
                      painter: _ConicalSiloPainter(color: const Color(0xFFD6C8C8)),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'VS',
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '0.0 kg',
                              style: TextStyle(color: Colors.black87, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _ModeButton(
                              label: isAuto ? 'A' : 'M',
                              color: isAuto ? Colors.green[700]! : Colors.amber,
                              onTap: () => setState(() => isAuto = !isAuto),
                            ),
                            const SizedBox(width: 4),
                            const _MiniValueBox(value: '0.0 kg'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF425CFF),
                            border: Border.all(color: Colors.black),
                          ),
                          child: const Text(
                            '0.0 kg  eau prédosée',
                            style: TextStyle(color: Colors.white, fontSize: 9),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const _MiniValueBox(value: '0.10 bar'),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  Container(
                    width: 112,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF008A2E),
                      border: Border.all(color: Colors.black),
                    ),
                    child: Column(
                      children: [
                        Text(
                          widget.mixerName,
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${widget.humidity}  |  ${widget.temp}',
                          style: const TextStyle(color: Colors.white, fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  _AckButton(acked: widget.alarmAcked, onTap: widget.onAck),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    color: Colors.white,
                    child: Text(
                      widget.pressure,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ======================= شاشة F2: RetourSable =======================
class RetourSableScreen extends StatelessWidget {
  final bool alarmAcked;
  final VoidCallback onAck;

  const RetourSableScreen({
    super.key,
    required this.alarmAcked,
    required this.onAck,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0E4A52),
      padding: const EdgeInsets.all(8),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _RetourPipesPainter()),
          ),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  _ConveyorBadge(label: 'GP (4)', state: 'demande'),
                  _ConveyorBadge(label: 'PM (3)', state: 'demande'),
                  _ConveyorBadge(label: 'PP (2)', state: 'demande'),
                  _ConveyorBadge(label: 'PP (1)', state: 'demande'),
                ],
              ),
              const SizedBox(height: 6),
              Container(height: 6, color: Colors.grey[400]),
              const SizedBox(height: 10),
              Expanded(
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          color: Colors.white,
                          child: const Text(
                            'Code SNVI',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const _StatusSwitchPanel(
                          showChecks: true,
                          items: [
                            'tension de commande sable préparé',
                            'tension de commande vieux sable',
                            'air comprimé refroidisseur de sable',
                            'inst. de dépoussiérage F551',
                            'inst. de dépoussiérage F571',
                          ],
                        ),
                        const SizedBox(height: 8),
                        _AckButton(acked: alarmAcked, onTap: onAck),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: const [
                              _MidSiloCard(label: '12500 kg'),
                              _MidSiloCard(label: '12500 kg'),
                              _MidSiloCard(label: '2000 kg'),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: const [
                              _SiloTank(code: 'B501', name: 'bentonite', color: Color(0xFF9C27B0)),
                              _SiloTank(code: 'B502', name: 'Premix', color: Color(0xFFE91E63)),
                              _SiloTank(code: 'B503', name: 'Filter dust', color: Color(0xFF8D4E2A)),
                              _SiloTank(code: 'B511', name: 'sable neuf', color: Color(0xFFE65100)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ======================= رسام الأنابيب والصوامع =======================
class _MixerPipesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black45
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final startX = size.width * 0.22;
    final endX = size.width * 0.28;
    canvas.drawLine(Offset(startX, 118), Offset(startX, size.height - 32), paint);
    canvas.drawLine(Offset(endX, 118), Offset(endX, size.height - 32), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RetourPipesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white54
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final yLine = size.height * 0.56;
    canvas.drawLine(Offset(size.width * 0.34, yLine), Offset(size.width * 0.96, yLine), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ConicalSiloPainter extends CustomPainter {
  final Color color;
  const _ConicalSiloPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = Colors.black87
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(6, 4)
      ..lineTo(size.width - 6, 4)
      ..lineTo(size.width - 6, size.height * 0.65)
      ..lineTo(size.width * 0.5, size.height - 4)
      ..lineTo(6, size.height * 0.65)
      ..close();

    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ======================= مكونات مساعدة تفاعلية =======================
class _MidSiloCard extends StatelessWidget {
  final String label;
  const _MidSiloCard({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFFD6DCE0),
        border: Border.all(color: Colors.black87),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 24,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: Colors.black),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _AckButton extends StatelessWidget {
  final bool acked;
  final VoidCallback onTap;

  const _AckButton({required this.acked, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: acked ? Colors.green[700] : Colors.red[700],
          border: Border.all(color: Colors.white),
        ),
        child: Text(
          acked ? 'ACKED' : 'ACK',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _TinyBadge extends StatelessWidget {
  final String text;
  const _TinyBadge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 2),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      color: Colors.white,
      child: Text(text, style: const TextStyle(color: Colors.black, fontSize: 8)),
    );
  }
}

class _MiniValueBox extends StatelessWidget {
  final String value;
  const _MiniValueBox({required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      color: Colors.white,
      child: Text(value, style: const TextStyle(color: Colors.black, fontSize: 9)),
    );
  }
}

class _ConveyorBadge extends StatelessWidget {
  final String label;
  final String state;

  const _ConveyorBadge({required this.label, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF00A859),
        border: Border.all(color: Colors.white),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(state, style: const TextStyle(color: Colors.yellow, fontSize: 9)),
        ],
      ),
    );
  }
}

class _SiloTank extends StatelessWidget {
  final String code;
  final String name;
  final Color color;

  const _SiloTank({
    required this.code,
    required this.name,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 66,
      height: 105,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: Colors.white70),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            code,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class _StatusSwitchPanel extends StatefulWidget {
  final List<String> items;
  final bool showChecks;
  const _StatusSwitchPanel({required this.items, this.showChecks = false});

  @override
  State<_StatusSwitchPanel> createState() => _StatusSwitchPanelState();
}

class _StatusSwitchPanelState extends State<_StatusSwitchPanel> {
  late List<bool> states;

  @override
  void initState() {
    super.initState();
    states = List.filled(widget.items.length, false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.showChecks ? 265 : 245,
      padding: const EdgeInsets.all(4),
      color: const Color(0xFFD9D9D9),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(widget.items.length, (i) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 1.5),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.items[i],
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black, fontSize: 8.5),
                  ),
                ),
                InkWell(
                  onTap: () => setState(() => states[i] = false),
                  child: Container(
                    width: 16,
                    height: 14,
                    alignment: Alignment.center,
                    color: !states[i] ? Colors.red[700] : Colors.white,
                    child: Text(
                      '0',
                      style: TextStyle(
                        color: !states[i] ? Colors.white : Colors.black,
                        fontSize: 8,
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => setState(() => states[i] = true),
                  child: Container(
                    width: 16,
                    height: 14,
                    alignment: Alignment.center,
                    color: states[i] ? Colors.green[700] : Colors.white,
                    child: Text(
                      'I',
                      style: TextStyle(
                        color: states[i] ? Colors.white : Colors.black,
                        fontSize: 8,
                      ),
                    ),
                  ),
                ),
                if (widget.showChecks)
                  Container(
                    width: 16,
                    height: 14,
                    margin: const EdgeInsets.only(left: 2),
                    alignment: Alignment.center,
                    color: Colors.white,
                    child: Text(
                      states[i] ? '✓' : '✕',
                      style: TextStyle(
                        color: states[i] ? Colors.green[800] : Colors.red[800],
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
