
import 'dart:async';
import 'package:flutter/foundation.dart';

enum _CycleStage {
  waterFirst,
  waterSecond,
  powderFirst,
  powderSecond,
  sand,
  mixer1,
  transferToMixer2,
  complete,
}

enum SandDestination {
  none,
  pp1,
  pp2,
  pm3,
  gp4,
}

class MixerSimulation extends ChangeNotifier {
  bool _powerOn = false;
  bool _running = false;
  bool _valveOpen = false;
  bool _acknowledged = false;

  double _sandWeight = 0;
  double _waterPercent = 0;
  double _waterLiters = 0;
  double _whitePowderWeight = 0;

  double _mixerTemperature = 38.7;
  double _mixerSpeed = 0;
  double _motorCurrent = 0;

  double _mixer1LoadKg = 0;
  double _mixer1LevelPercent = 0;
  double _mixer2WeightKg = 0;

  // كمية الرمل التي وصلت إلى الصومعة.
  double _siloSandKg = 0;

  // منظومة نقل الرمل.
  bool _sandDischargeOpen = false;
  bool _smallConveyorRunning = false;
  bool _conveyor4Running = false;
  bool _longConveyorRunning = false;
  bool _conveyorEmergencyStopped = false;

  SandDestination _sandDestination = SandDestination.none;

  _CycleStage _stage = _CycleStage.waterFirst;
  Timer? _timer;

  bool get powerOn => _powerOn;
  bool get running => _running;
  bool get valveOpen => _valveOpen;
  bool get acknowledged => _acknowledged;

  double get sandWeight => _sandWeight;
  double get waterPercent => _waterPercent;
  double get waterLiters => _waterLiters;
  double get whitePowderWeight => _whitePowderWeight;

  double get mixerTemperature => _mixerTemperature;
  double get mixerSpeed => _mixerSpeed;
  double get motorCurrent => _motorCurrent;

  double get mixer1LoadKg => _mixer1LoadKg;
  double get mixer1LevelPercent => _mixer1LevelPercent;
  double get mixer2WeightKg => _mixer2WeightKg;

  double get siloSandKg => _siloSandKg;

  bool get siloHasSand => _siloSandKg > 0;

  bool get sandDischargeOpen => _sandDischargeOpen;
  bool get smallConveyorRunning => _smallConveyorRunning;
  bool get conveyor4Running => _conveyor4Running;
  bool get longConveyorRunning => _longConveyorRunning;

  bool get conveyorEmergencyStopped => _conveyorEmergencyStopped;

  SandDestination get sandDestination => _sandDestination;

  bool get cycleComplete => _stage == _CycleStage.complete;

  bool get hasSandDestination =>
      _sandDestination != SandDestination.none;

  bool get sandMovingOnLongConveyor {
    return !_conveyorEmergencyStopped &&
        _siloSandKg > 0 &&
        _sandDischargeOpen &&
        _smallConveyorRunning &&
        _conveyor4Running &&
        _longConveyorRunning &&
        hasSandDestination;
  }

  String get cycleStage {
    switch (_stage) {
      case _CycleStage.waterFirst:
        return 'WATER 1';
      case _CycleStage.waterSecond:
        return 'WATER 2';
      case _CycleStage.powderFirst:
        return 'POWDER 1';
      case _CycleStage.powderSecond:
        return 'POWDER 2';
      case _CycleStage.sand:
        return 'SAND';
      case _CycleStage.mixer1:
        return 'MIXER 1';
      case _CycleStage.transferToMixer2:
        return 'TRANSFER TO MIXER 2';
      case _CycleStage.complete:
        return 'CYCLE COMPLETE';
    }
  }

  // زر M يبدأ الدورة أو يوقفها.
  void toggleRun() {
    if (!_powerOn) return;

    if (_stage == _CycleStage.complete) {
      if (_siloSandKg > 0) return;
      _resetCycle();
    }

    _running = !_running;

    if (_running) {
      _startTimer();
    } else {
      _mixerSpeed = 0;
      _motorCurrent = 0;
      _updateTimer();
    }

    notifyListeners();
  }

  void togglePower() {
    _powerOn = !_powerOn;

    if (!_powerOn) {
      _running = false;
      _mixerSpeed = 0;
      _motorCurrent = 0;
      _updateTimer();
    }

    notifyListeners();
  }

  void toggleValve() {
    if (!_powerOn) return;

    _valveOpen = !_valveOpen;
    _updateTimer();
    notifyListeners();
  }

  // لا تفتح الصومعة قبل وصول الرمل إليها.
  void toggleSandDischarge() {
    if (_conveyorEmergencyStopped) return;
    if (_siloSandKg <= 0) return;

    _sandDischargeOpen = !_sandDischargeOpen;
    notifyListeners();
  }

  void toggleSmallConveyor() {
    if (_conveyorEmergencyStopped) return;
    if (_siloSandKg <= 0 || !_sandDischargeOpen) return;

    _smallConveyorRunning = !_smallConveyorRunning;
    notifyListeners();
  }

  void toggleConveyor4() {
    if (_conveyorEmergencyStopped) return;
    if (!_smallConveyorRunning) return;

    _conveyor4Running = !_conveyor4Running;
    notifyListeners();
  }

  void toggleLongConveyor() {
    if (_conveyorEmergencyStopped) return;
    if (!_conveyor4Running) return;

    _longConveyorRunning = !_longConveyorRunning;
    notifyListeners();
  }

  void selectSandDestination(SandDestination destination) {
    if (_conveyorEmergencyStopped) return;

    if (_sandDestination == destination) {
      _sandDestination = SandDestination.none;
    } else {
      _sandDestination = destination;
    }

    notifyListeners();
  }

  void stopAllConveyors() {
    _conveyorEmergencyStopped = true;
    _sandDischargeOpen = false;
    _smallConveyorRunning = false;
    _conveyor4Running = false;
    _longConveyorRunning = false;
    _sandDestination = SandDestination.none;

    notifyListeners();
  }

  void releaseConveyorStop() {
    _conveyorEmergencyStopped = false;
    notifyListeners();
  }

  void acknowledge() {
    _acknowledged = true;
    notifyListeners();
  }

  void resetAlarm() {
    _acknowledged = false;
    notifyListeners();
  }

  void setWaterPercent(double value) {
    _waterPercent = value.clamp(0, 100).toDouble();
    _waterLiters = _waterPercent;
    notifyListeners();
  }

  void setSandWeight(double value) {
    _sandWeight = value.clamp(0, 2870).toDouble();
    notifyListeners();
  }

  void setTemperature(double value) {
    _mixerTemperature = value.clamp(-20, 150).toDouble();
    notifyListeners();
  }

  void _resetCycle() {
    _stage = _CycleStage.waterFirst;

    _waterLiters = 0;
    _waterPercent = 0;
    _whitePowderWeight = 0;
    _sandWeight = 0;

    _mixer1LoadKg = 0;
    _mixer1LevelPercent = 0;
    _mixer2WeightKg = 0;

    _mixerSpeed = 0;
    _motorCurrent = 0;
  }

  void _startTimer() {
    if (_timer != null) return;

    _timer = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => _simulate(),
    );
  }

  void _updateTimer() {
    if (_running) {
      _startTimer();
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _simulate() {
    if (!_running || !_powerOn) return;

    const double step = 0.5;

    _mixerSpeed = 1450;
    _motorCurrent = 12.5;
    _mixerTemperature += 0.15 * step;

    switch (_stage) {
      case _CycleStage.waterFirst:
        _waterLiters += 5.0 * step;

        if (_waterLiters >= 50) {
          _waterLiters = 50;
          _stage = _CycleStage.waterSecond;
        }
        break;

      case _CycleStage.waterSecond:
        _waterLiters += 5.0 * step;

        if (_waterLiters >= 100) {
          _waterLiters = 100;
          _stage = _CycleStage.powderFirst;
        }
        break;

      case _CycleStage.powderFirst:
        _whitePowderWeight += 1.5 * step;

        if (_whitePowderWeight >= 15) {
          _whitePowderWeight = 15;
          _stage = _CycleStage.powderSecond;
        }
        break;

      case _CycleStage.powderSecond:
        _whitePowderWeight += 1.5 * step;

        if (_whitePowderWeight >= 30) {
          _whitePowderWeight = 30;
          _stage = _CycleStage.sand;
        }
        break;

      case _CycleStage.sand:
        _sandWeight += 100.0 * step;

        if (_sandWeight >= 2870) {
          _sandWeight = 2870;
          _stage = _CycleStage.mixer1;
        }
        break;

      case _CycleStage.mixer1:
        _mixer1LoadKg += 100.0 * step;

        if (_mixer1LoadKg >= 3000) {
          _mixer1LoadKg = 3000;
          _mixer1LevelPercent = 50;
          _stage = _CycleStage.transferToMixer2;
        } else {
          _mixer1LevelPercent = (_mixer1LoadKg / 3000) * 50;
        }
        break;

      case _CycleStage.transferToMixer2:
        _mixer2WeightKg += 100.0 * step;
        _mixer1LoadKg -= 100.0 * step;

        if (_mixer2WeightKg >= 3000) {
          _mixer2WeightKg = 3000;
          _mixer1LoadKg = 0;
          _mixer1LevelPercent = 0;

          // بعد اكتمال النقل تصل الحمولة إلى الصومعة.
          _siloSandKg = 3000;

          _stage = _CycleStage.complete;
          _running = false;
          _mixerSpeed = 0;
          _motorCurrent = 0;
          _updateTimer();
        } else {
          _mixer1LoadKg =
              _mixer1LoadKg.clamp(0, 3000).toDouble();
        }
        break;

      case _CycleStage.complete:
        _running = false;
        _mixerSpeed = 0;
        _motorCurrent = 0;
        _updateTimer();
        break;
    }

    _waterPercent = _waterLiters.clamp(0, 100).toDouble();

    _mixerTemperature =
        _mixerTemperature.clamp(-20, 150).toDouble();

    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
