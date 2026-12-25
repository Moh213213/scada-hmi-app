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
  bool _showHotspotGuides = true;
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
    final assetPath = _activeFunction == 1
        ? 'assets/mixer_ref.jpg'
        : _activeFunction == 2
            ? 'assets/retour_ref.jpg'
            : null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(),
            Expanded(
              child: Stack(
                children: [
                  InteractiveViewer(
                    transformationController: _zoomController,
                    constrained: false,
                    boundaryMargin: const EdgeInsets.all(320),
                    minScale: 0.25,
                    maxScale: 6.0,
                    child: SizedBox(
                      width: 1280,
                      height: 800,
                      child: assetPath == null
                          ? Center(
                              child: Text(
                                'F$_activeFunction — En attente de capture',
                                style: const TextStyle(color: Colors.white70, fontSize: 22),
                              ),
                            )
                          : _ReferenceOverlayCanvas(
                              assetPath: assetPath,
                              isMixer: _activeFunction == 1,
                              alarmAcked: _alarmAcked,
                              showGuides: _showHotspotGuides,
                              onAck: () => setState(() => _alarmAcked = true),
                            ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 6,
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => setState(() => _showHotspotGuides = !_showHotspotGuides),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            margin: const EdgeInsets.only(right: 6),
                            color: Colors.black.withValues(alpha: 0.75),
                            child: Text(
                              _showHotspotGuides ? 'MAP: ON' : 'MAP: OFF',
                              style: const TextStyle(
                                color: Colors.cyanAccent,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: _resetZoom,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            color: Colors.black.withValues(alpha: 0.75),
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
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _buildFunctionBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    final title = _activeFunction == 1
        ? 'Mixer'
        : _activeFunction == 2
            ? 'RetourSable'
            : 'F$_activeFunction';
    return Container(
      height: 24,
      color: const Color(0xFFB5B5B5),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 14),
          const Text('003', style: TextStyle(color: Colors.black, fontSize: 11)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            color: _alarmAcked ? Colors.green[700] : Colors.red[700],
            child: Text(
              _alarmAcked ? 'OK' : 'A',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Text(
            'M   09:51:55   31.08.2026',
            style: TextStyle(color: Colors.black, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildFunctionBar() {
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
                    color: selected ? const Color(0xFF8FB8D8) : const Color(0xFFE6E6E6),
                    border: Border.all(
                      color: selected ? Colors.blue[900]! : Colors.grey[700]!,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'F$f',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        labels[f] ?? '',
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

class _ReferenceOverlayCanvas extends StatefulWidget {
  final String assetPath;
  final bool isMixer;
  final bool alarmAcked;
  final bool showGuides;
  final VoidCallback onAck;

  const _ReferenceOverlayCanvas({
    required this.assetPath,
    required this.isMixer,
    required this.alarmAcked,
    required this.showGuides,
    required this.onAck,
  });

  @override
  State<_ReferenceOverlayCanvas> createState() => _ReferenceOverlayCanvasState();
}

class _ReferenceOverlayCanvasState extends State<_ReferenceOverlayCanvas> {
  final List<bool> _mixerSwitches = [false, false, false];
  final List<bool> _snviSwitches = [false, false, false, false, false];

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          widget.assetPath,
          fit: BoxFit.fill,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFF103B42),
            alignment: Alignment.center,
            child: Text(
              'ضع الصورة المرجعية في ${widget.assetPath}',
              style: const TextStyle(color: Colors.amber, fontSize: 20),
            ),
          ),
        ),
        if (widget.isMixer) ..._buildMixerHotspots() else ..._buildRetourHotspots(),
      ],
    );
  }

  List<Widget> _buildMixerHotspots() {
    return [
      _PositionedAck(left: 256, top: 474, width: 46, height: 22, acked: widget.alarmAcked, showGuide: widget.showGuides, onTap: widget.onAck),
      _PositionedAck(left: 682, top: 474, width: 46, height: 22, acked: widget.alarmAcked, showGuide: widget.showGuides, onTap: widget.onAck),
      _PositionedAck(left: 1108, top: 474, width: 46, height: 22, acked: widget.alarmAcked, showGuide: widget.showGuides, onTap: widget.onAck),
      _PositionedAck(left: 848, top: 618, width: 46, height: 22, acked: widget.alarmAcked, showGuide: widget.showGuides, onTap: widget.onAck),
      for (int i = 0; i < 3; i++)
        _PositionedBitToggle(
          left: 186,
          top: 562 + (i * 22.0),
          isOn: _mixerSwitches[i],
          showGuide: widget.showGuides,
          onSet: (v) => setState(() => _mixerSwitches[i] = v),
        ),
      for (int i = 0; i < 5; i++)
        _PositionedBitToggle(
          left: 1152,
          top: 564 + (i * 19.0),
          isOn: _snviSwitches[i],
          showGuide: widget.showGuides,
          onSet: (v) => setState(() => _snviSwitches[i] = v),
        ),
    ];
  }

  List<Widget> _buildRetourHotspots() {
    return [
      _PositionedAck(
        left: 66,
        top: 454,
        width: 58,
        height: 24,
        acked: widget.alarmAcked,
        showGuide: widget.showGuides,
        onTap: widget.onAck,
      ),
      for (int i = 0; i < 5; i++)
        _PositionedBitToggle(
          left: 188,
          top: 284 + (i * 22.0),
          isOn: _snviSwitches[i],
          showGuide: widget.showGuides,
          onSet: (v) => setState(() => _snviSwitches[i] = v),
        ),
    ];
  }
}

class _PositionedAck extends StatelessWidget {
  final double left;
  final double top;
  final double width;
  final double height;
  final bool acked;
  final bool showGuide;
  final VoidCallback onTap;

  const _PositionedAck({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.acked,
    required this.showGuide,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: acked
                  ? Colors.green.withValues(alpha: 0.72)
                  : (showGuide ? Colors.red.withValues(alpha: 0.25) : Colors.transparent),
              border: showGuide ? Border.all(color: Colors.amber, width: 1.2) : null,
            ),
            child: acked
                ? const Text(
                    'OK',
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _PositionedBitToggle extends StatelessWidget {
  final double left;
  final double top;
  final bool isOn;
  final bool showGuide;
  final ValueChanged<bool> onSet;

  const _PositionedBitToggle({
    required this.left,
    required this.top,
    required this.isOn,
    required this.showGuide,
    required this.onSet,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      width: 56,
      height: 18,
      child: Container(
        decoration: BoxDecoration(
          border: showGuide ? Border.all(color: Colors.cyanAccent.withValues(alpha: 0.7), width: 0.8) : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => onSet(false),
                child: Container(
                  alignment: Alignment.center,
                  color: !isOn ? Colors.red.withValues(alpha: 0.55) : Colors.transparent,
                  child: const Text('0', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: () => onSet(true),
                child: Container(
                  alignment: Alignment.center,
                  color: isOn ? Colors.green.withValues(alpha: 0.65) : Colors.transparent,
                  child: const Text('I', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
