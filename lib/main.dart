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
  int _activeFunction = 1;
  bool _alarmAcked = false;
  final TransformationController _zoomController = TransformationController();

  @override
  void dispose() {
    _zoomController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _zoomController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopAlarmBar(),
            Expanded(
              child: Stack(
                children: [
                  InteractiveViewer(
                    transformationController: _zoomController,
                    constrained: false,
                    boundaryMargin: const EdgeInsets.all(240),
                    minScale: 0.25,
                    maxScale: 6.0,
                    child: SizedBox(
                      width: 1280,
                      height: 800,
                      child: _buildCurrentScreen(),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 6,
                    child: InkWell(
                      onTap: _resetZoom,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        color: Colors.black.withValues(alpha: 0.65),
                        child: const Text(
                          '1:1',
                          style: TextStyle(
                            color: Colors.amber,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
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
        return MixerDetailedScreen(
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
            style: const TextStyle(color: Colors.white70, fontSize: 22),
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
                onTap: () {
                  setState(() => _activeFunction = fNum);
                  _resetZoom();
                },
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

// ======================= F1: Mixer تفصيلي =======================
class MixerDetailedScreen extends StatelessWidget {
  final bool alarmAcked;
  final VoidCallback onAck;

  const MixerDetailedScreen({
    super.key,
    required this.alarmAcked,
    required this.onAck,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 520,
          child: Row(
            children: [
              Expanded(
                child: _LineModule(
                  lineTitle: 'Ligne 1',
                  bg: const Color(0xFF3F6E2B),
                  siloCode: '1B401',
                  pipeCode: '1H101',
                  b1: '1B101',
                  b2: '1B120',
                  b3: '1B103',
                  bAdd: '1B102',
                  hAdd: '1H120',
                  mixerCode: '1R201',
                  motorL: '88M01',
                  motorR: '89M01',
                  bottomSilo: '1B301',
                  humidity: '2.71%',
                  temp: '38.7°C',
                  a301Pct: '41.4%',
                  a301Force: '2.40 N/cm²',
                  pctRight: '4%',
                  alarmAcked: alarmAcked,
                  onAck: onAck,
                ),
              ),
              Expanded(
                child: _LineModule(
                  lineTitle: 'Ligne 2',
                  bg: const Color(0xFF1F7A96),
                  siloCode: '2B401',
                  pipeCode: '2H101',
                  b1: '2B101',
                  b2: '2B120',
                  b3: '2B103',
                  bAdd: '2B102',
                  hAdd: '2H120',
                  mixerCode: '2R201',
                  motorL: '88M01',
                  motorR: '89M01',
                  bottomSilo: '2B301',
                  humidity: '2.61%',
                  temp: '40.3°C',
                  a301Pct: '40.8%',
                  a301Force: '1.99 N/cm²',
                  pctRight: '5%',
                  alarmAcked: alarmAcked,
                  onAck: onAck,
                ),
              ),
              Expanded(
                child: _LineModule(
                  lineTitle: 'Ligne 3',
                  bg: const Color(0xFF94893E),
                  siloCode: '3B401',
                  pipeCode: '3H101',
                  b1: '3B101',
                  b2: '3B120',
                  b3: '3B103',
                  bAdd: '3B102',
                  hAdd: '3H120',
                  mixerCode: '3R201',
                  motorL: '88M01',
                  motorR: '89M01',
                  bottomSilo: '3B301',
                  humidity: '2.46%',
                  temp: '33.1°C',
                  a301Pct: '45.9%',
                  a301Force: '2.58 N/cm²',
                  pctRight: '2%',
                  alarmAcked: alarmAcked,
                  onAck: onAck,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: const Color(0xFF00829E),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _BottomNetworkPainter())),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _MixerSwitchesBox(),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: const [
                              _UnitCard(code: 'B312', line1: '%', line2: 'kg', foot: 'H312', active: false),
                              _UnitCard(code: 'B311', line1: '%', line2: 'kg', foot: 'H311', active: false),
                              _UnitCard(code: 'B321', line1: '88 %', line2: '1413 kg', foot: 'H321', active: true),
                              _UnitCard(code: 'B322', line1: '88 %', line2: '1769 kg', foot: 'H322', active: true),
                              _UnitCard(code: 'B331', line1: '', line2: '7887 kg', foot: 'H331', active: true),
                            ],
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: const [
                              _BeltDemand(label: 'PP (1)', status: 'demande'),
                              _BeltDemand(label: 'PP (2)', status: 'demande'),
                              _BeltDemand(label: 'PM (3)', status: 'demande'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
                              const SizedBox(width: 8),
                              _SnviMiniPanel(),
                            ],
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              const _UnitCard(code: 'B342', line1: '59 %', line2: '2344 kg', foot: 'H342', active: true),
                              const SizedBox(width: 12),
                              Column(
                                children: [
                                  Container(
                                    width: 58,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFB8C4CA),
                                      border: Border.all(color: Colors.black),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text(
                                      'B343',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const _BeltDemand(label: 'GP (4)', status: 'demande'),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: List.generate(
                              4,
                              (_) => Padding(
                                padding: const EdgeInsets.only(right: 3),
                                child: _AckButton(acked: alarmAcked, onTap: onAck),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LineModule extends StatefulWidget {
  final String lineTitle;
  final Color bg;
  final String siloCode;
  final String pipeCode;
  final String b1;
  final String b2;
  final String b3;
  final String bAdd;
  final String hAdd;
  final String mixerCode;
  final String motorL;
  final String motorR;
  final String bottomSilo;
  final String humidity;
  final String temp;
  final String a301Pct;
  final String a301Force;
  final String pctRight;
  final bool alarmAcked;
  final VoidCallback onAck;

  const _LineModule({
    required this.lineTitle,
    required this.bg,
    required this.siloCode,
    required this.pipeCode,
    required this.b1,
    required this.b2,
    required this.b3,
    required this.bAdd,
    required this.hAdd,
    required this.mixerCode,
    required this.motorL,
    required this.motorR,
    required this.bottomSilo,
    required this.humidity,
    required this.temp,
    required this.a301Pct,
    required this.a301Force,
    required this.pctRight,
    required this.alarmAcked,
    required this.onAck,
  });

  @override
  State<_LineModule> createState() => _LineModuleState();
}

class _LineModuleState extends State<_LineModule> {
  bool autoMain = false;
  bool autoAdd = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.bg,
        border: Border.all(color: Colors.black54, width: 1.2),
      ),
      padding: const EdgeInsets.all(6),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _LinePipesPainter())),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    color: Colors.black87,
                    child: Text(
                      widget.lineTitle,
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const Spacer(),
                  for (final tag in ['B', 'PRE', 'PF', 'SN'])
                    Container(
                      margin: const EdgeInsets.only(left: 3),
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      color: const Color(0xFF5A3E2B),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 82,
                    height: 138,
                    child: CustomPaint(
                      painter: _ConicalSiloPainter(color: const Color(0xFFC5C0C6)),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Column(
                          children: [
                            Text(
                              widget.siloCode,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text('vieux sable', style: TextStyle(color: Colors.black87, fontSize: 8)),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                              color: Colors.white,
                              child: const Text(
                                'VS',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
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
                            _ModeChip(auto: autoMain, onTap: () => setState(() => autoMain = !autoMain)),
                            const SizedBox(width: 6),
                            const _ReadBox(text: '0.0 kg'),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                              color: const Color(0xFFD964A8),
                              child: Text(
                                '${widget.bAdd}  0.0 kg',
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              color: const Color(0xFF0097A7),
                              child: const Text(
                                'H2O-1',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 66,
                              height: 50,
                              decoration: BoxDecoration(
                                color: const Color(0xFFC8649C),
                                border: Border.all(color: Colors.black),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${widget.hAdd}\n0.0 kg',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _ModeChip(auto: autoAdd, onTap: () => setState(() => autoAdd = !autoAdd)),
                            const SizedBox(width: 6),
                            const _ReadBox(text: 'eau prédosée'),
                            const Spacer(),
                            const _ReadBox(text: '0.10 bar'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _HopperBox(code: widget.b1, val: '0 kg', color: const Color(0xFFC5C0C6)),
                  _HopperBox(code: widget.b2, val: '0.0 kg', color: const Color(0xFFD088B8)),
                  _HopperBox(code: widget.b3, val: '0.0 kg', color: const Color(0xFF4285B4)),
                ],
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        color: Colors.white,
                        child: Text(
                          '${widget.humidity}\n${widget.temp}',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 148,
                        height: 62,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF008A2E),
                          border: Border.all(color: Colors.black),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  widget.mixerCode,
                                  style: const TextStyle(
                                    color: Colors.amber,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                const Text('EIRICH', style: TextStyle(color: Colors.white70, fontSize: 9)),
                              ],
                            ),
                            const Spacer(),
                            Row(
                              children: const [
                                _ReadBox(text: '0 A'),
                                SizedBox(width: 6),
                                _ReadBox(text: '0%'),
                                Spacer(),
                                _ReadBox(text: '0 A'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 112,
                        height: 68,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF007E28),
                          border: Border.all(color: Colors.black),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _ModeChip(auto: autoMain, onTap: () => setState(() => autoMain = !autoMain)),
                                const SizedBox(width: 4),
                                const _ReadBox(text: '0'),
                              ],
                            ),
                            const Spacer(),
                            _AckButton(acked: widget.alarmAcked, onTap: widget.onAck),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            color: Colors.white,
                            child: Text(
                              'A301\n${widget.a301Pct}\n${widget.a301Force}',
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            color: Colors.white,
                            child: Text(
                              widget.pctRight,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 9,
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
              const SizedBox(height: 4),
              Row(
                children: [
                  Text('${widget.motorL}  |  ${widget.pipeCode}', style: const TextStyle(color: Colors.white70, fontSize: 8)),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    color: const Color(0xFFD9C3C9),
                    child: Text(
                      '${widget.bottomSilo}  0 kg',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(widget.motorR, style: const TextStyle(color: Colors.white70, fontSize: 8)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ======================= F2: RetourSable =======================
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
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: const [
              _BeltDemand(label: 'GP (4)', status: 'demande'),
              _BeltDemand(label: 'PM (3)', status: 'demande'),
              _BeltDemand(label: 'PP (2)', status: 'demande'),
              _BeltDemand(label: 'PP (1)', status: 'demande'),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 8, color: Colors.grey[400]),
          const SizedBox(height: 20),
          Expanded(
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      color: Colors.white,
                      child: const Text(
                        'Code SNVI',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _SnviMiniPanel(),
                    const SizedBox(height: 14),
                    _AckButton(acked: alarmAcked, onTap: onAck),
                  ],
                ),
                const SizedBox(width: 28),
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
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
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
    );
  }
}

// ======================= رسامات الأنابيب والصوامع =======================
class _LinePipesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.black54
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(size.width * 0.14, 168), Offset(size.width * 0.14, size.height - 62), p);
    canvas.drawLine(Offset(size.width * 0.25, 168), Offset(size.width * 0.25, size.height - 62), p);
    canvas.drawLine(Offset(size.width * 0.14, size.height - 135), Offset(size.width * 0.85, size.height - 135), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BottomNetworkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white70
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(size.width * 0.28, 12), Offset(size.width * 0.76, 12), p);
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
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(6, 4)
      ..lineTo(size.width - 6, 4)
      ..lineTo(size.width - 6, size.height * 0.68)
      ..lineTo(size.width * 0.5, size.height - 4)
      ..lineTo(6, size.height * 0.68)
      ..close();

    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ======================= عناصر تفاعلية ومساعدة =======================
class _ModeChip extends StatelessWidget {
  final bool auto;
  final VoidCallback onTap;
  const _ModeChip({required this.auto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 24,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: auto ? Colors.green[700] : Colors.amber,
          border: Border.all(color: Colors.black),
        ),
        child: Text(
          auto ? 'A' : 'M',
          style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _ReadBox extends StatelessWidget {
  final String text;
  const _ReadBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.black54)),
      child: Text(text, style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }
}

class _HopperBox extends StatelessWidget {
  final String code;
  final String val;
  final Color color;
  const _HopperBox({required this.code, required this.val, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      height: 76,
      child: CustomPaint(
        painter: _ConicalSiloPainter(color: color),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(code, style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
            const SizedBox(height: 3),
            _ReadBox(text: val),
          ],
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
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: acked ? Colors.green[700] : Colors.red[700],
          border: Border.all(color: Colors.white),
        ),
        child: Text(
          acked ? 'OK' : 'ACK',
          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  final String code;
  final String line1;
  final String line2;
  final String foot;
  final bool active;

  const _UnitCard({
    required this.code,
    required this.line1,
    required this.line2,
    required this.foot,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 82,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF141820) : const Color(0xFFD6DCE0),
            border: Border.all(color: Colors.white),
          ),
          child: Column(
            children: [
              Text(
                code,
                style: TextStyle(
                  color: active ? Colors.amber : Colors.black,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (line1.isNotEmpty) _ReadBox(text: line1),
              const SizedBox(height: 2),
              _ReadBox(text: line2),
            ],
          ),
        ),
        Text(foot, style: const TextStyle(color: Colors.white70, fontSize: 8)),
      ],
    );
  }
}

class _BeltDemand extends StatelessWidget {
  final String label;
  final String status;
  const _BeltDemand({required this.label, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: const Color(0xFF00A859), border: Border.all(color: Colors.white)),
      child: Text('$label  $status', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}

class _MixerSwitchesBox extends StatefulWidget {
  const _MixerSwitchesBox();

  @override
  State<_MixerSwitchesBox> createState() => _MixerSwitchesBoxState();
}

class _MixerSwitchesBoxState extends State<_MixerSwitchesBox> {
  final List<bool> states = [false, false, false];
  final List<String> labels = [
    'tension de commande mélangeur 1',
    'tension de commande mélangeur 2',
    'tension de commande mélangeur 3',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 265,
      padding: const EdgeInsets.all(5),
      color: const Color(0xFFD9D9D9),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Expanded(child: Text(labels[i], style: const TextStyle(color: Colors.black, fontSize: 9))),
                _BitToggle(
                  isOn: states[i],
                  onSet: (v) => setState(() => states[i] = v),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _SnviMiniPanel extends StatefulWidget {
  const _SnviMiniPanel();

  @override
  State<_SnviMiniPanel> createState() => _SnviMiniPanelState();
}

class _SnviMiniPanelState extends State<_SnviMiniPanel> {
  final List<bool> states = [false, false, false, false, false];
  final List<String> labels = [
    'tension de commande sable préparé',
    'tension de commande vieux sable',
    'air comprimé refroidisseur de sable',
    'inst. de dépoussiérage F551',
    'inst. de dépoussiérage F571',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 290,
      padding: const EdgeInsets.all(4),
      color: const Color(0xFFD9D9D9),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (i) {
          final isAlarmRow = i >= 3;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 1.5),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    color: isAlarmRow ? Colors.red[700] : Colors.transparent,
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      labels[i],
                      style: TextStyle(color: isAlarmRow ? Colors.white : Colors.black, fontSize: 8.5),
                    ),
                  ),
                ),
                _BitToggle(isOn: states[i], onSet: (v) => setState(() => states[i] = v)),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _BitToggle extends StatelessWidget {
  final bool isOn;
  final ValueChanged<bool> onSet;
  const _BitToggle({required this.isOn, required this.onSet});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () => onSet(false),
          child: Container(
            width: 18,
            height: 15,
            alignment: Alignment.center,
            color: !isOn ? Colors.red[700] : Colors.white,
            child: Text('0', style: TextStyle(color: !isOn ? Colors.white : Colors.black, fontSize: 9)),
          ),
        ),
        InkWell(
          onTap: () => onSet(true),
          child: Container(
            width: 18,
            height: 15,
            alignment: Alignment.center,
            color: isOn ? Colors.green[700] : Colors.white,
            child: Text('I', style: TextStyle(color: isOn ? Colors.white : Colors.black, fontSize: 9)),
          ),
        ),
        Container(
          width: 18,
          height: 15,
          margin: const EdgeInsets.only(left: 2),
          alignment: Alignment.center,
          color: Colors.white,
          child: Text(
            isOn ? '✓' : '✕',
            style: TextStyle(color: isOn ? Colors.green[800] : Colors.red[800], fontSize: 9, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

class _MidSiloCard extends StatelessWidget {
  final String label;
  const _MidSiloCard({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 105,
      height: 76,
      decoration: BoxDecoration(color: const Color(0xFFD6DCE0), border: Border.all(color: Colors.black87)),
      alignment: Alignment.center,
      child: Text(label, style: const TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}

class _SiloTank extends StatelessWidget {
  final String code;
  final String name;
  final Color color;
  const _SiloTank({required this.code, required this.name, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      height: 185,
      decoration: BoxDecoration(color: color, border: Border.all(color: Colors.white70)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(code, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          Text(name, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }
}
