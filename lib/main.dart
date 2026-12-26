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
        scaffoldBackgroundColor: const Color(0xFF0077B6),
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
  int _activeFunction = 1;
  bool _globalAlarmAcked = false;
  final List<bool> _lineAcked = [false, false, false];
  bool _bottomAcked = false;

  final List<bool> _mixerCmd = [false, false, false];
  final List<bool> _sn01Cmd = [false, false, false, false, false];
  final TransformationController _zoomController = TransformationController();

  @override
  void dispose() {
    _zoomController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _zoomController.value = Matrix4.identity();
  }

  void _ackAll() {
    setState(() {
      _globalAlarmAcked = true;
      for (int i = 0; i < 3; i++) {
        _lineAcked[i] = true;
      }
      _bottomAcked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD0D0D0),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(),
            _buildSubToolbar(),
            Expanded(
              child: InteractiveViewer(
                transformationController: _zoomController,
                constrained: false,
                boundaryMargin: const EdgeInsets.all(200),
                minScale: 0.3,
                maxScale: 5.0,
                child: SizedBox(
                  width: 1280,
                  height: 690,
                  child: _activeFunction == 1
                      ? _buildMixerScreen()
                      : Center(
                          child: Text(
                            'Écran F$_activeFunction — En construction',
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                ),
              ),
            ),
            _buildFunctionBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Container(
      height: 24,
      color: const Color(0xFFD4D0C8),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          const Text(
            'Mixer',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(width: 24),
          const Text('001', style: TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.bold)),
          const Spacer(),
          InkWell(
            onTap: _ackAll,
            child: Container(
              width: 80,
              height: 18,
              alignment: Alignment.center,
              color: _globalAlarmAcked ? Colors.green[700] : const Color(0xFFD90429),
              child: Text(
                _globalAlarmAcked ? 'OK' : 'ALARM',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
              ),
            ),
          ),
          const SizedBox(width: 20),
          const Text('AM', style: TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(width: 28),
          const Text('09:51:56', style: TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(width: 28),
          const Text('31.01.2025', style: TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(width: 10),
          InkWell(
            onTap: _resetZoom,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              color: Colors.black87,
              child: const Text('1:1', style: TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubToolbar() {
    final items = ['F4', 'F11', 'F5', 'F13', 'F8', 'F8', 'F9', 'F14', 'F5', 'F15', 'F16', 'F8', 'F14', 'F7', 'F14', 'F15', 'F16', 'F17'];
    return Container(
      height: 18,
      color: const Color(0xFFE4E4E4),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Container(width: 16, height: 12, margin: const EdgeInsets.only(right: 6), color: Colors.blue[800]),
          ...items.map(
            (e) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFDCDCDC),
                border: Border.all(color: Colors.grey.shade600, width: 0.7),
              ),
              child: Text(e, style: const TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMixerScreen() {
    return Column(
      children: [
        SizedBox(
          height: 448,
          child: Row(
            children: [
              Expanded(
                child: _Ligne1DetailedColumn(
                  acked: _lineAcked[0],
                  onAck: () => setState(() => _lineAcked[0] = true),
                ),
              ),
              Expanded(
                child: _LineSummaryColumn(
                  title: 'Ligne 2',
                  siloCode: '204F2',
                  rate: '2.06 t/h',
                  bgColor: const Color(0xFF0088B8),
                  acked: _lineAcked[1],
                  onAck: () => setState(() => _lineAcked[1] = true),
                ),
              ),
              Expanded(
                child: _LineSummaryColumn(
                  title: 'Ligne 3',
                  siloCode: '204F1',
                  rate: '2.06 t/h',
                  bgColor: const Color(0xFFC4A000),
                  acked: _lineAcked[2],
                  onAck: () => setState(() => _lineAcked[2] = true),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: const Color(0xFF0077B6),
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                _buildLeftPanel(),
                const SizedBox(width: 8),
                Expanded(child: _buildCenterConveyor()),
                const SizedBox(width: 8),
                _buildRightSn01Panel(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeftPanel() {
    final labels = [
      'Niveau de commande mélangeur 1',
      'Niveau de commande mélangeur 2',
      'Niveau de commande mélangeur 3',
    ];
    final checks = [
      'Interdiction air comprimé niveau mélangeur',
      'Interdiction air comprimé du niveau 5102',
      'Interdiction air comprimé du niveau 5103',
    ];
    return Container(
      width: 245,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFFE0E0E0), border: Border.all(color: Colors.black, width: 1.2)),
      child: Column(
        children: [
          for (int i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                      color: const Color(0xFF8DB43A),
                      child: Text(labels[i], style: const TextStyle(color: Colors.black, fontSize: 8.5, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 3),
                  _Toggle01(isOn: _mixerCmd[i], onSet: (v) => setState(() => _mixerCmd[i] = v)),
                  const SizedBox(width: 3),
                  const _StatusMark(ok: true),
                ],
              ),
            ),
          const Divider(height: 6, color: Colors.black45),
          for (final t in checks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(child: Text(t, style: const TextStyle(color: Colors.black, fontSize: 8.5))),
                  const _StatusMark(ok: true),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCenterConveyor() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          height: 54,
          child: CustomPaint(
            painter: _ConveyorLinesPainter(),
            child: Stack(
              children: [
                for (final x in [76.0, 210.0, 330.0, 465.0])
                  Positioned(
                    left: x,
                    top: 6,
                    child: Container(
                      width: 24,
                      height: 15,
                      color: Colors.amber,
                      alignment: Alignment.center,
                      child: const Text('0', style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: const [
            _BottomHopper(code: '201F', rightVal: '202', label: '2P1F1'),
            _BottomHopper(code: '201F', rightVal: '202', label: '2P1F2'),
            _BottomHopper(code: '201F', rightVal: '202', label: '2P1F4'),
            _BottomHopper(code: '201F', rightVal: '202', label: '2P1F1'),
          ],
        ),
      ],
    );
  }

  Widget _buildRightSn01Panel() {
    final rows = [
      'tension de commande table préparé',
      'tension de commande visse sable',
      'air comprimé refroidisseur de sable',
      'inst. de dépoussiérage F36',
      'inst. de dépoussiérage F37',
    ];
    return Container(
      width: 310,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFF006699), border: Border.all(color: Colors.white54)),
      child: Column(
        children: [
          Row(
            children: [
              _AckBtn(acked: _bottomAcked, onTap: () => setState(() => _bottomAcked = true)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                color: const Color(0xFFE0E0E0),
                child: const Text('Code: SN01', style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Container(
              color: const Color(0xFFDDEEFF),
              padding: const EdgeInsets.all(4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (int i = 0; i < rows.length; i++)
                    Row(
                      children: [
                        Expanded(child: Text(rows[i], style: const TextStyle(color: Colors.black, fontSize: 8.5, fontWeight: FontWeight.w600))),
                        _Toggle01(isOn: _sn01Cmd[i], onSet: (v) => setState(() => _sn01Cmd[i] = v)),
                        const SizedBox(width: 3),
                        _StatusMark(ok: i < 3),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (int i = 0; i < 4; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: _AckBtn(small: true, acked: _bottomAcked, onTap: () => setState(() => _bottomAcked = true)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFunctionBar() {
    return Container(
      height: 40,
      color: const Color(0xFFD4D0C8),
      padding: const EdgeInsets.all(2),
      child: Row(
        children: List.generate(12, (i) {
          final f = i + 1;
          final selected = _activeFunction == f;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: InkWell(
                onTap: () {
                  setState(() => _activeFunction = f);
                  _resetZoom();
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFF9AC5E8) : const Color(0xFFEAEAEA),
                    border: Border.all(color: selected ? Colors.blue[900]! : Colors.grey[700]!, width: selected ? 1.5 : 1),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('F$f', style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
                      Text(
                        f == 1 ? 'Mixer' : f == 2 ? 'Retour' : f == 9 ? 'Alarm' : '',
                        style: const TextStyle(color: Colors.black87, fontSize: 8),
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

class _Ligne1DetailedColumn extends StatelessWidget {
  final bool acked;
  final VoidCallback onAck;

  const _Ligne1DetailedColumn({required this.acked, required this.onAck});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFF0E9F1A), border: Border.all(color: Colors.black, width: 1.5)),
      padding: const EdgeInsets.all(5),
      child: Column(
        children: [
          Row(
            children: [
              const Text('Ligne 1', style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              for (final b in ['PPE', 'PRE', 'PF', 'SW'])
                Container(
                  margin: const EdgeInsets.only(left: 3),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  color: Colors.black,
                  child: Text(b, style: const TextStyle(color: Colors.amber, fontSize: 8, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: CustomPaint(
              painter: _Ligne1Painter(),
              child: Stack(
                children: [
                  Positioned(left: 12, top: 10, child: _SiloBox(code: '204F1', cap: '(600T/h)')),
                  Positioned(left: 132, top: 20, child: _ValCard(tag: 'M', color: const Color(0xFFFFD60A))),
                  Positioned(left: 252, top: 20, child: _ValCard(tag: 'C', color: const Color(0xFF9C27B0))),
                  Positioned(left: 132, top: 118, child: _ValCard(tag: 'A', color: const Color(0xFF0077B6))),
                  Positioned(left: 252, top: 118, child: _ValCard(tag: 'B', color: const Color(0xFF023E8A))),
                  // عنقود صوامع فرعية مصغّرة
                  for (int i = 0; i < 3; i++)
                    Positioned(
                      left: 18 + (i * 58.0),
                      top: 192,
                      child: _MiniCluster(label: 'C${i + 1}'),
                    ),
                  // خلاط 2R001 + ACK
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 24,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: const Color(0xFF005F15), border: Border.all(color: Colors.black, width: 1.5)),
                      child: Row(
                        children: [
                          Container(
                            width: 120,
                            height: 54,
                            color: const Color(0xFF0A8F27),
                            alignment: Alignment.center,
                            child: const Text(
                              '2R001\n2.00 t/h  0.0 %',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text('AX01', style: TextStyle(color: Colors.cyanAccent, fontSize: 9, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              _AckBtn(acked: acked, onTap: onAck),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      color: const Color(0xFFEAEAEA),
                      child: const Text('201F1  0.0', style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      color: const Color(0xFFEAEAEA),
                      child: const Text('B1  M  0.0 t/h', style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Ligne1Painter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pipe = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    final flow = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // مسارات أنابيب بين الصومعة الرئيسية والعناقيد والعدادات
    final paths = <Path>[
      Path()..moveTo(54, 106)..lineTo(54, 192),
      Path()..moveTo(54, 145)..lineTo(188, 145)..lineTo(188, 118),
      Path()..moveTo(112, 192)..lineTo(112, 260)..lineTo(180, 260),
      Path()..moveTo(228, 192)..lineTo(228, 260)..lineTo(260, 260),
    ];

    for (final p in paths) {
      canvas.drawPath(p, pipe);
      canvas.drawPath(p, flow);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ConveyorLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(16, 20), Offset(size.width - 24, 20), p);
    canvas.drawLine(const Offset(90, 38), Offset(size.width - 48, 38), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SiloBox extends StatelessWidget {
  final String code;
  final String cap;
  const _SiloBox({required this.code, required this.cap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 84,
          height: 74,
          decoration: BoxDecoration(color: const Color(0xFFD9D9D9), border: Border.all(color: Colors.black, width: 1.5)),
          alignment: Alignment.center,
          child: Text('$code\n$cap', textAlign: TextAlign.center, style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
        ),
        CustomPaint(size: const Size(84, 24), painter: _ConePainter()),
      ],
    );
  }
}

class _ConePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width * 0.64, size.height)
      ..lineTo(size.width * 0.36, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFBDBDBD));
    canvas.drawPath(path, Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MiniCluster extends StatelessWidget {
  final String label;
  const _MiniCluster({required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 36,
          decoration: BoxDecoration(color: const Color(0xFFECECEC), border: Border.all(color: Colors.black, width: 1.2)),
          alignment: Alignment.center,
          child: Text(label, style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
        ),
        CustomPaint(size: const Size(44, 14), painter: _ConePainter()),
      ],
    );
  }
}

class _ValCard extends StatelessWidget {
  final String tag;
  final Color color;
  const _ValCard({required this.tag, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 106,
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.black, width: 1.2)),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 15,
            color: color,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.centerLeft,
            child: Text(tag, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
          ),
          const Padding(
            padding: EdgeInsets.all(4),
            child: Text('0.00 t\n0.0 %', textAlign: TextAlign.center, style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _LineSummaryColumn extends StatelessWidget {
  final String title;
  final String siloCode;
  final String rate;
  final Color bgColor;
  final bool acked;
  final VoidCallback onAck;

  const _LineSummaryColumn({
    required this.title,
    required this.siloCode,
    required this.rate,
    required this.bgColor,
    required this.acked,
    required this.onAck,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: bgColor, border: Border.all(color: Colors.black, width: 1.5)),
      padding: const EdgeInsets.all(6),
      child: Column(
        children: [
          Row(
            children: [
              Text(title, style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              for (final b in ['PPE', 'PRE', 'PF', 'SW'])
                Container(
                  margin: const EdgeInsets.only(left: 3),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  color: Colors.black,
                  child: Text(b, style: const TextStyle(color: Colors.amber, fontSize: 8, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SiloBox(code: siloCode, cap: '(600T/h)'),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  children: const [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _ValCard(tag: 'A', color: Color(0xFF0077B6)),
                        _ValCard(tag: 'B', color: Color(0xFF023E8A)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: const Color(0xFF005F15), border: Border.all(color: Colors.black, width: 1.5)),
            child: Row(
              children: [
                Container(
                  width: 120,
                  height: 54,
                  color: const Color(0xFF0A8F27),
                  alignment: Alignment.center,
                  child: Text('2R001\n$rate  0.0 %', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
                const Spacer(),
                _AckBtn(acked: acked, onTap: onAck),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomHopper extends StatelessWidget {
  final String code;
  final String rightVal;
  final String label;
  const _BottomHopper({required this.code, required this.rightVal, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 78,
          height: 36,
          decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.black)),
          alignment: Alignment.center,
          child: Text('$code  $rightVal', style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 3),
        Container(
          width: 78,
          height: 22,
          color: const Color(0xFF005B82),
          alignment: Alignment.center,
          child: Text(label, style: const TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

class _AckBtn extends StatelessWidget {
  final bool acked;
  final bool small;
  final VoidCallback onTap;
  const _AckBtn({required this.acked, required this.onTap, this.small = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: small ? 6 : 12, vertical: small ? 2 : 4),
        decoration: BoxDecoration(color: acked ? Colors.green[700] : const Color(0xFFD90429), border: Border.all(color: Colors.black, width: 1)),
        child: Text(acked ? 'OK' : 'ACK', style: TextStyle(color: Colors.white, fontSize: small ? 8 : 10, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _Toggle01 extends StatelessWidget {
  final bool isOn;
  final ValueChanged<bool> onSet;
  const _Toggle01({required this.isOn, required this.onSet});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () => onSet(false),
          child: Container(
            width: 18,
            height: 16,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: !isOn ? Colors.red[700] : Colors.white, border: Border.all(color: Colors.black, width: 0.8)),
            child: Text('0', style: TextStyle(color: !isOn ? Colors.white : Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
          ),
        ),
        InkWell(
          onTap: () => onSet(true),
          child: Container(
            width: 18,
            height: 16,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: isOn ? Colors.green[700] : Colors.white, border: Border.all(color: Colors.black, width: 0.8)),
            child: Text('1', style: TextStyle(color: isOn ? Colors.white : Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

class _StatusMark extends StatelessWidget {
  final bool ok;
  const _StatusMark({required this.ok});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: ok ? Colors.green[100] : Colors.red[100], border: Border.all(color: Colors.black, width: 0.8)),
      child: Text(ok ? '✓' : 'X', style: TextStyle(color: ok ? Colors.green : Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}
