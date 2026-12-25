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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      InteractiveViewer(
                        transformationController: _zoomController,
                        constrained: false,
                        boundaryMargin: const EdgeInsets.all(320),
                        minScale: 0.2,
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
                            color: Colors.black.withValues(alpha: 0.72),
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
                  );
                },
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
        return MixerReplicaCanvas(
          alarmAcked: _alarmAcked,
          onAck: () => setState(() => _alarmAcked = true),
        );
      case 2:
        return RetourSableReplicaCanvas(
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

// ======================= F1: Mixer طبق الأصل (1280x800) =======================
class MixerReplicaCanvas extends StatelessWidget {
  final bool alarmAcked;
  final VoidCallback onAck;

  const MixerReplicaCanvas({
    super.key,
    required this.alarmAcked,
    required this.onAck,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF007E9A),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _MixerSchematicPainter())),
          _LineReplicaFrame(
            left: 0,
            width: 426.6,
            title: 'Ligne 1',
            bg: const Color(0xFF3E6E2B),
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
          _LineReplicaFrame(
            left: 426.6,
            width: 426.6,
            title: 'Ligne 2',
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
          _LineReplicaFrame(
            left: 853.2,
            width: 426.8,
            title: 'Ligne 3',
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

          // يسار أسفل: مفاتيح الخلاطات + الهواء المضغوط (✓)
          Positioned(
            left: 8,
            top: 542,
            child: _MixerSwitchesWithAirBox(),
          ),

          // أرقام المسارات العلوية في الشريط السفلي
          for (final entry in const [
            (296.0, 536.0, '0'),
            (486.0, 534.0, '0'),
            (618.0, 534.0, '0'),
            (788.0, 544.0, '0'),
            (948.0, 534.0, '0'),
          ])
            Positioned(
              left: entry.$1,
              top: entry.$2,
              child: _TinyNumBox(entry.$3),
            ),

          // تسميات A01 / A02 / A03
          const Positioned(left: 332, top: 564, child: _PipeTag('H302')),
          const Positioned(left: 504, top: 576, child: _PipeTag('A01')),
          const Positioned(left: 668, top: 576, child: _PipeTag('A02')),
          const Positioned(left: 816, top: 618, child: _PipeTag('A01')),
          const Positioned(left: 936, top: 576, child: _PipeTag('A03')),
          const Positioned(left: 1188, top: 564, child: _PipeTag('H303')),

          // وحدات B312 .. B331
          const Positioned(left: 368, top: 618, child: _UnitCard(code: 'B312', line1: '%', line2: 'kg', foot: 'H312', active: false)),
          const Positioned(left: 472, top: 618, child: _UnitCard(code: 'B311', line1: '%', line2: 'kg', foot: 'H311', active: false)),
          const Positioned(left: 616, top: 618, child: _UnitCard(code: 'B321', line1: '88 %', line2: '1413 kg', foot: 'H321', active: true)),
          const Positioned(left: 728, top: 618, child: _UnitCard(code: 'B322', line1: '88 %', line2: '1769 kg', foot: 'H322', active: true)),
          const Positioned(left: 888, top: 626, child: _UnitCard(code: 'B331', line1: '', line2: '7887 kg', foot: 'H331', active: true)),

          // طلبات السيور السفلية
          const Positioned(left: 356, top: 716, child: _BeltDemand(label: 'PP (1)', status: 'demande')),
          const Positioned(left: 526, top: 716, child: _BeltDemand(label: 'PP (2)', status: 'demande')),
          const Positioned(left: 752, top: 716, child: _BeltDemand(label: 'PM (3)', status: 'demande')),
          const Positioned(left: 966, top: 716, child: _BeltDemand(label: 'GP (4)', status: 'demande')),

          // لوحة Code SNVI + F551/F571
          Positioned(
            left: 1004,
            top: 540,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  color: Colors.white,
                  child: const Text(
                    'Code SNVI',
                    style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 6),
                _SnviMiniPanel(),
              ],
            ),
          ),

          // وحدة B342 + B343
          const Positioned(left: 1026, top: 644, child: _UnitCard(code: 'B342', line1: '59 %', line2: '2344 kg', foot: 'H342', active: true)),
          Positioned(
            left: 1184,
            top: 648,
            child: Container(
              width: 66,
              height: 54,
              decoration: BoxDecoration(color: const Color(0xFFB8C4CA), border: Border.all(color: Colors.black)),
              alignment: Alignment.center,
              child: const Text('B343', style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ),

          // شريط ACK الرباعي
          Positioned(
            left: 862,
            top: 766,
            child: Row(
              children: List.generate(
                4,
                (_) => Padding(
                  padding: const EdgeInsets.only(right: 3),
                  child: _AckButton(acked: alarmAcked, onTap: onAck),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LineReplicaFrame extends StatefulWidget {
  final double left;
  final double width;
  final String title;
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

  const _LineReplicaFrame({
    required this.left,
    required this.width,
    required this.title,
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
  State<_LineReplicaFrame> createState() => _LineReplicaFrameState();
}

class _LineReplicaFrameState extends State<_LineReplicaFrame> {
  bool autoMain = false;
  bool autoAdd = false;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: widget.left,
      top: 0,
      width: widget.width,
      height: 526,
      child: Container(
        decoration: BoxDecoration(
          color: widget.bg,
          border: Border.all(color: Colors.black54, width: 1.2),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _LinePipesPainter())),
            // عنوان الخط
            Positioned(
              left: 10,
              top: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                color: Colors.black87,
                child: Text(
                  widget.title,
                  style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
            // شارات B PRE PF SN
            Positioned(
              right: 8,
              top: 8,
              child: Row(
                children: [
                  for (final tag in ['B', 'PRE', 'PF', 'SN'])
                    Container(
                      margin: const EdgeInsets.only(left: 3),
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      color: const Color(0xFF5A3E2B),
                      child: Text(tag, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            ),
            // صومعة VS الرئيسية
            Positioned(
              left: 14,
              top: 40,
              child: SizedBox(
                width: 86,
                height: 142,
                child: CustomPaint(
                  painter: _ConicalSiloPainter(color: const Color(0xFFC5C0C6)),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Column(
                      children: [
                        Text(widget.siloCode, style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
                        const Text('vieux sable', style: TextStyle(color: Colors.black87, fontSize: 8)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          color: Colors.white,
                          child: const Text('VS', style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // أزرار M/A و H2O-1 و 1B102 / 1H120
            Positioned(
              left: 112,
              top: 46,
              child: Row(
                children: [
                  _ModeChip(auto: autoMain, onTap: () => setState(() => autoMain = !autoMain)),
                  const SizedBox(width: 6),
                  const _ReadBox(text: '0.0 kg'),
                ],
              ),
            ),
            Positioned(
              right: 12,
              top: 44,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                color: const Color(0xFFD964A8),
                child: Text('${widget.bAdd}  0.0 kg', style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
              ),
            ),
            Positioned(
              left: 148,
              top: 96,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: const Color(0xFF0097A7),
                child: const Text('H2O-1', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
              ),
            ),
            Positioned(
              right: 12,
              top: 94,
              child: Container(
                width: 72,
                height: 54,
                decoration: BoxDecoration(color: const Color(0xFFC8649C), border: Border.all(color: Colors.black)),
                alignment: Alignment.center,
                child: Text('${widget.hAdd}\n0.0 kg', textAlign: TextAlign.center, style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
              ),
            ),
            Positioned(
              left: 112,
              top: 156,
              child: Row(
                children: [
                  _ModeChip(auto: autoAdd, onTap: () => setState(() => autoAdd = !autoAdd)),
                  const SizedBox(width: 6),
                  const _ReadBox(text: 'eau prédosée'),
                ],
              ),
            ),
            Positioned(
              right: 12,
              top: 158,
              child: const _ReadBox(text: '0.10 bar'),
            ),
            // ثلاث قواديس B101 / B120 / B103
            Positioned(left: 24, top: 206, child: _HopperBox(code: widget.b1, val: '0 kg', color: const Color(0xFFC5C0C6))),
            Positioned(left: 154, top: 214, child: _HopperBox(code: widget.b2, val: '0.0 kg', color: const Color(0xFFD088B8))),
            Positioned(left: 286, top: 214, child: _HopperBox(code: widget.b3, val: '0.0 kg', color: const Color(0xFF4285B4))),
            // الرطوبة والحرارة
            Positioned(
              left: 124,
              top: 318,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: Colors.white,
                child: Text('${widget.humidity}\n${widget.temp}', style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
              ),
            ),
            // الخلاط EIRICH
            Positioned(
              left: 14,
              top: 366,
              child: Container(
                width: 174,
                height: 78,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(color: const Color(0xFF008A2E), border: Border.all(color: Colors.black)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(widget.mixerCode, style: const TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold)),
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
            ),
            // لوحة التحكم الخضراء + ACK
            Positioned(
              left: 204,
              top: 366,
              child: Container(
                width: 176,
                height: 82,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(color: const Color(0xFF007E28), border: Border.all(color: Colors.black)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _ModeChip(auto: autoMain, onTap: () => setState(() => autoMain = !autoMain)),
                        const SizedBox(width: 6),
                        const _ReadBox(text: '0'),
                      ],
                    ),
                    const Spacer(),
                    _AckButton(acked: widget.alarmAcked, onTap: widget.onAck),
                  ],
                ),
              ),
            ),
            // A301 + النسبة اليمنى
            Positioned(
              left: 206,
              top: 454,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                color: Colors.white,
                child: Text('A301\n${widget.a301Pct}\n${widget.a301Force}', style: const TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold)),
              ),
            ),
            Positioned(
              left: 282,
              top: 456,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                color: Colors.white,
                child: Text(widget.pctRight, style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
              ),
            ),
            // المحركات وصومعة الأسفل
            Positioned(
              left: 14,
              top: 492,
              child: Row(
                children: [
                  Text('${widget.motorL}  |  ${widget.pipeCode}', style: const TextStyle(color: Colors.white70, fontSize: 8)),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    color: const Color(0xFFD9C3C9),
                    child: Text('${widget.bottomSilo}  0 kg', style: const TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 12,
              top: 494,
              child: Text(widget.motorR, style: const TextStyle(color: Colors.white70, fontSize: 8)),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================= F2: RetourSable طبق الأصل (1280x800) =======================
class RetourSableReplicaCanvas extends StatelessWidget {
  final bool alarmAcked;
  final VoidCallback onAck;

  const RetourSableReplicaCanvas({
    super.key,
    required this.alarmAcked,
    required this.onAck,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0E4A52),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _RetourSchematicPainter())),

          // السيور العلوية
          const Positioned(left: 140, top: 44, child: _BeltDemand(label: 'GP (4)', status: 'demande')),
          const Positioned(left: 420, top: 44, child: _BeltDemand(label: 'PM (3)', status: 'demande')),
          const Positioned(left: 710, top: 44, child: _BeltDemand(label: 'PP (2)', status: 'demande')),
          const Positioned(left: 1010, top: 44, child: _BeltDemand(label: 'PP (1)', status: 'demande')),

          // لوحة Code SNVI
          Positioned(
            left: 24,
            top: 170,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  color: Colors.white,
                  child: const Text('Code SNVI', style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 6),
                _SnviMiniPanel(),
                const SizedBox(height: 14),
                _AckButton(acked: alarmAcked, onTap: onAck),
              ],
            ),
          ),

          // الصوامع الرمادية الوسطى الثلاث
          const Positioned(left: 440, top: 370, child: _MidSiloCard(label: '12500 kg')),
          const Positioned(left: 715, top: 370, child: _MidSiloCard(label: '12500 kg')),
          const Positioned(left: 1005, top: 370, child: _MidSiloCard(label: '2000 kg')),

          // الصوامع الملونة الأربع
          const Positioned(left: 432, top: 530, child: _SiloTank(code: 'B501', name: 'bentonite', color: Color(0xFF9C27B0))),
          const Positioned(left: 642, top: 530, child: _SiloTank(code: 'B502', name: 'Premix', color: Color(0xFFE91E63))),
          const Positioned(left: 852, top: 530, child: _SiloTank(code: 'B503', name: 'Filter dust', color: Color(0xFF8D4E2A))),
          const Positioned(left: 1062, top: 530, child: _SiloTank(code: 'B511', name: 'sable neuf', color: Color(0xFFE65100))),
        ],
      ),
    );
  }
}

// ======================= رسامات المخطط =======================
class _LinePipesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.black54
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(const Offset(56, 182), const Offset(56, 366), p);
    canvas.drawLine(const Offset(68, 282), const Offset(330, 282), p);
    canvas.drawLine(const Offset(200, 290), const Offset(200, 366), p);
    canvas.drawLine(const Offset(330, 290), const Offset(330, 366), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MixerSchematicPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pipe = Paint()
      ..color = Colors.white70
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    canvas.drawLine(const Offset(280, 560), const Offset(1220, 560), pipe);
    canvas.drawLine(const Offset(410, 600), const Offset(1120, 600), pipe);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RetourSchematicPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final belt = Paint()
      ..color = const Color(0xFFB5B5B5)
      ..strokeWidth = 10;
    canvas.drawLine(const Offset(40, 102), const Offset(1240, 102), belt);

    final pipe = Paint()
      ..color = Colors.white70
      ..strokeWidth = 3.5;
    canvas.drawLine(const Offset(330, 412), const Offset(1220, 412), pipe);
    for (final x in [492.0, 767.0, 1057.0]) {
      canvas.drawLine(Offset(x, 446), Offset(x, 530), pipe);
    }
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

// ======================= عناصر مساعدة =======================
class _TinyNumBox extends StatelessWidget {
  final String text;
  const _TinyNumBox(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      color: Colors.white,
      child: Text(text, style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }
}

class _PipeTag extends StatelessWidget {
  final String text;
  const _PipeTag(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold));
  }
}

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
        child: Text(auto ? 'A' : 'M', style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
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
      width: 96,
      height: 82,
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
        child: Text(acked ? 'OK' : 'ACK', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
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
              Text(code, style: TextStyle(color: active ? Colors.amber : Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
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

class _MixerSwitchesWithAirBox extends StatefulWidget {
  @override
  State<_MixerSwitchesWithAirBox> createState() => _MixerSwitchesWithAirBoxState();
}

class _MixerSwitchesWithAirBoxState extends State<_MixerSwitchesWithAirBox> {
  final List<bool> states = [false, false, false];
  final List<String> mixerLabels = [
    'tension de commande mélangeur 1',
    'tension de commande mélangeur 2',
    'tension de commande mélangeur 3',
  ];
  final List<String> airLabels = [
    'alimentation air comprimé au niveau mélangeur',
    'alimentation air comprimé au niveau B102',
    'alimentation air comprimé au niveau B103',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 282,
      padding: const EdgeInsets.all(5),
      color: const Color(0xFFD9D9D9),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1.5),
              child: Row(
                children: [
                  Expanded(child: Text(mixerLabels[i], style: const TextStyle(color: Colors.black, fontSize: 8.5))),
                  _BitToggle(isOn: states[i], onSet: (v) => setState(() => states[i] = v)),
                ],
              ),
            ),
          for (final air in airLabels)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1.5),
              child: Row(
                children: [
                  Expanded(child: Text(air, style: const TextStyle(color: Colors.black, fontSize: 8.2))),
                  Container(
                    width: 18,
                    height: 15,
                    alignment: Alignment.center,
                    color: Colors.white,
                    child: const Text('✓', style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SnviMiniPanel extends StatefulWidget {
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
      width: 266,
      padding: const EdgeInsets.all(4),
      color: const Color(0xFFD9D9D9),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (i) {
          final isAlarmRow = i >= 3;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 1.2),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    color: isAlarmRow ? Colors.red[700] : Colors.transparent,
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      labels[i],
                      style: TextStyle(color: isAlarmRow ? Colors.white : Colors.black, fontSize: 8),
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
            width: 17,
            height: 14,
            alignment: Alignment.center,
            color: !isOn ? Colors.red[700] : Colors.white,
            child: Text('0', style: TextStyle(color: !isOn ? Colors.white : Colors.black, fontSize: 8.5)),
          ),
        ),
        InkWell(
          onTap: () => onSet(true),
          child: Container(
            width: 17,
            height: 14,
            alignment: Alignment.center,
            color: isOn ? Colors.green[700] : Colors.white,
            child: Text('I', style: TextStyle(color: isOn ? Colors.white : Colors.black, fontSize: 8.5)),
          ),
        ),
        Container(
          width: 17,
          height: 14,
          margin: const EdgeInsets.only(left: 2),
          alignment: Alignment.center,
          color: Colors.white,
          child: Text(
            isOn ? '✓' : '✕',
            style: TextStyle(color: isOn ? Colors.green[800] : Colors.red[800], fontSize: 8.5, fontWeight: FontWeight.bold),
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
      width: 112,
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
      width: 116,
      height: 195,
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
