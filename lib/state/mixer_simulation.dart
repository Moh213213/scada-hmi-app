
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

  // كمية الرمل الموجودة داخل الصومعة أسفل الخلاط.
  double _siloSandKg = 0;

  // كميات الرمل في مراحل النقل.
  double _smallConveyorSandKg = 0;
  double _conveyor4SandKg = 0;
  double _longConveyorSandKg = 0;
  double _deliveredSandKg = 0;

  // منظومة نقل الرمل.
  bool _sandDischargeOpen = false;
  bool _smallConveyorRunning = false;
  bool _conveyor4Running = false;
  bool _longConveyorRunning = false;
  bool _conveyorEmergencyStopped = false;

  SandDestination _sandDestination = SandDestination.none;

  _CycleStage _stage = _CycleStage.waterFirst;

  Timer? _timer;
  Timer? _conveyorTimer;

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

  double get smallConveyorSandKg => _smallConveyorSandKg;
  double get conveyor4SandKg => _conveyor4SandKg;
  double get longConveyorSandKg => _longConveyorSandKg;
  double get deliveredSandKg => _deliveredSandKg;

  bool get sandDischargeOpen => _sandDischargeOpen;
  bool get smallConveyorRunning => _smallConveyorRunning;
  bool get conveyor4Running => _conveyor4Running;
  bool get longConveyorRunning => _longConveyorRunning;

  bool get conveyorEmergencyStopped => _conveyorEmergencyStopped;

  SandDestination get sandDestination => _sandDestination;

  bool get cycleComplete => _stage == _CycleStage.complete;

  bool get hasSandDestination =>
      _sandDestination != SandDestination.none;

  // حالة حركة الرمل في كل مرحلة.
  bool get sandMovingFromSilo {
    return !_conveyorEmergencyStopped &&
        _siloSandKg > 0 &&
        _sandDischargeOpen &&
        _smallConveyorRunning;
  }

  bool get sandMovingOnConveyor4 {
    return !_conveyorEmergencyStopped &&
        _conveyor4Running &&
        _smallConveyorRunning &&
        _sandDischargeOpen;
  }

  bool get sandMovingOnLongConveyor {
    return !_conveyorEmergencyStopped &&
        _longConveyorRunning &&
        _conveyor4Running &&
        _smallConveyorRunning &&
        _sandDischargeOpen &&
        _longConveyorSandKg > 0 &&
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
      if (_siloSandKg > 0 ||
          _smallConveyorSandKg > 0 ||
          _conveyor4SandKg > 0 ||
          _longConveyorSandKg > 0) {
        return;
      }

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

  // كهرباء مستقلة لكل خط.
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

  // فتح أو إغلاق مخرج الصومعة.
  void toggleSandDischarge() {
    if (_conveyorEmergencyStopped) return;
    if (_siloSandKg <= 0 && _smallConveyorSandKg <= 0) return;

    _sandDischargeOpen = !_sandDischargeOpen;
    _updateConveyorTimer();
    notifyListeners();
  }

  // تشغيل السير الصغير.
  void toggleSmallConveyor() {
    if (_conveyorEmergencyStopped) return;
    if (!_sandDischargeOpen &&
        _smallConveyorSandKg <= 0) {
      return;
    }

    _smallConveyorRunning = !_smallConveyorRunning;
    _updateConveyorTimer();
    notifyListeners();
  }

  // تشغيل السير رقم 4 بعد السير الصغير.
  void toggleConveyor4() {
    if (_conveyorEmergencyStopped) return;
    if (!_smallConveyorRunning) return;

    _conveyor4Running = !_conveyor4Running;
    _updateConveyorTimer();
    notifyListeners();
  }

  // تشغيل السير الطويل بعد السير رقم 4.
  void toggleLongConveyor() {
    if (_conveyorEmergencyStopped) return;
    if (!_conveyor4Running) return;

    _longConveyorRunning = !_longConveyorRunning;
    _updateConveyorTimer();
    notifyListeners();
  }

  // اختيار وجهة الرمل.
  void selectSandDestination(SandDestination destination) {
    if (_conveyorEmergencyStopped) return;

    if (_sandDestination == destination) {
      _sandDestination = SandDestination.none;
    } else {
      _sandDestination = destination;
    }

    _updateConveyorTimer();
    notifyListeners();
  }

  // إيقاف الطوارئ: توقف السيور مع الاحتفاظ بكميات الرمل.
  void stopAllConveyors() {
    _conveyorEmergencyStopped = true;

    _sandDischargeOpen = false;
    _smallConveyorRunning = false;
    _conveyor4Running = false;
    _longConveyorRunning = false;

    _sandDestination = SandDestination.none;

    _updateConveyorTimer();
    notifyListeners();
  }

  // تحرير إيقاف الطوارئ دون تشغيل تلقائي.
  void releaseConveyorStop() {
    _conveyorEmergencyStopped = false;
    notifyListeners();
  }

  // مؤقت مستقل لنقل الرمل بين مراحل السيور.
  void _updateConveyorTimer() {
    final shouldMove = !_conveyorEmergencyStopped &&
        (_siloSandKg > 0 ||
            _smallConveyorSandKg > 0 ||
            _conveyor4SandKg > 0 ||
            _longConveyorSandKg > 0) &&
        _sandDischargeOpen &&
        _smallConveyorRunning &&
        _conveyor4Running &&
        _longConveyorRunning &&
        hasSandDestination;

    if (shouldMove) {
      if (_conveyorTimer != null) return;

      _conveyorTimer = Timer.periodic(
        const Duration(milliseconds: 500),
        (_) => _moveSand(),
      );
    } else {
      _conveyorTimer?.cancel();
      _conveyorTimer = null;
    }
  }

  // نقل الرمل تدريجيًا من الصومعة إلى الوجهة.
  void _moveSand() {
    if (_conveyorEmergencyStopped ||
        !_sandDischargeOpen ||
        !_smallConveyorRunning ||
        !_conveyor4Running ||
        !_longConveyorRunning ||
        !hasSandDestination) {
      _updateConveyorTimer();
      return;
    }

    const double transferStep = 25;

    // المرحلة الأولى: الصومعة إلى السير الصغير.
    if (_siloSandKg > 0) {
      final amount = _siloSandKg < transferStep
          ? _siloSandKg
          : transferStep;

      _siloSandKg -= amount;
      _smallConveyorSandKg += amount;
    }

    // المرحلة الثانية: السير الصغير إلى السير رقم 4.
    if (_smallConveyorSandKg > 0) {
      final amount = _smallConveyorSandKg < transferStep
          ? _smallConveyorSandKg
          : transferStep;

      _smallConveyorSandKg -= amount;
      _conveyor4SandKg += amount;
    }

    // المرحلة الثالثة: السير رقم 4 إلى السير الطويل.
    if (_conveyor4SandKg > 0) {
      final amount = _conveyor4SandKg < transferStep
          ? _conveyor4SandKg
          : transferStep;

      _conveyor4SandKg -= amount;
      _longConveyorSandKg += amount;
    }

    // المرحلة الرابعة: السير الطويل إلى الوجهة المختارة.
    if (_longConveyorSandKg > 0) {
      final amount = _longConveyorSandKg < transferStep
          ? _longConveyorSandKg
          : transferStep;

      _longConveyorSandKg -= amount;
      _deliveredSandKg += amount;
    }

    // إيقاف المنظومة عندما تنتهي جميع الكميات.
    final totalRemaining = _siloSandKg +
        _smallConveyorSandKg +
        _conveyor4SandKg +
        _longConveyorSandKg;

    if (totalRemaining <= 0.001) {
      _siloSandKg = 0;
      _smallConveyorSandKg = 0;
      _conveyor4SandKg = 0;
      _longConveyorSandKg = 0;

      _sandDischargeOpen = false;
      _smallConveyorRunning = false;
      _conveyor4Running = false;
      _longConveyorRunning = false;
      _sandDestination = SandDestination.none;

      _updateConveyorTimer();
    }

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

          // تخزين الحمولة في الصومعة الموجودة أسفل الخلاط.
          _siloSandKg = 3000;

          // تصفير مسارات النقل السابقة.
          _smallConveyorSandKg = 0;
          _conveyor4SandKg = 0;
          _longConveyorSandKg = 0;
          _deliveredSandKg = 0;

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
    _conveyorTimer?.cancel();

    _timer = null;
    _conveyorTimer = null;

    super.dispose();
  }
}
