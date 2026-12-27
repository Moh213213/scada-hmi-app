
import 'dart:async';
import 'package:flutter/foundation.dart';

class MixerSimulation extends ChangeNotifier {
  bool _running = false;
  bool _valveOpen = false;
  bool _acknowledged = false;

  double _sandWeight = 0.0;
  double _whitePowderWeight = 0.0;
  double _waterPercent = 4.0;
  double _mixerTemperature = 38.7;

  double _mixerSpeed = 0.0;
  double _motorCurrent = 0.0;

  Timer? _timer;

  bool get running => _running;
  bool get valveOpen => _valveOpen;
  bool get acknowledged => _acknowledged;

  double get sandWeight => _sandWeight;
  double get whitePowderWeight => _whitePowderWeight;
  double get waterPercent => _waterPercent;
  double get mixerTemperature => _mixerTemperature;

  double get mixerSpeed => _mixerSpeed;
  double get motorCurrent => _motorCurrent;

  void toggleRun() {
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

  void toggleValve() {
    _valveOpen = !_valveOpen;
    _updateTimer();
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
    notifyListeners();
  }

  void setSandWeight(double value) {
    _sandWeight = value.clamp(0, 9999).toDouble();
    notifyListeners();
  }

  void setWhitePowderWeight(double value) {
    _whitePowderWeight = value.clamp(0, 9999).toDouble();
    notifyListeners();
  }

  void setTemperature(double value) {
    _mixerTemperature = value.clamp(-20, 150).toDouble();
    notifyListeners();
  }

  void _startTimer() {
    if (_timer != null) return;

    _timer = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => _simulate(),
    );
  }

  void _updateTimer() {
    if (_running || _valveOpen) {
      _startTimer();
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _simulate() {
    const double step = 0.5;

    if (_running) {
      // Simulated sand feeding.
      if (_sandWeight < 500) {
        _sandWeight += 2.5 * step;
      }

      // Simulated white powder feeding.
      if (_whitePowderWeight < 100) {
        _whitePowderWeight += 1.0 * step;
      }

      // Simulated mixer motor.
      _mixerSpeed = 1450;
      _motorCurrent = 12.5;

      // Temperature rises during operation.
      _mixerTemperature += 0.15 * step;
    } else {
      // Motor stops and temperature gradually decreases.
      _mixerSpeed = 0;
      _motorCurrent = 0;

      if (_mixerTemperature > 25) {
        _mixerTemperature -= 0.08 * step;
      }
    }

    if (_valveOpen) {
      // Simulated water dosing.
      if (_waterPercent < 15) {
        _waterPercent += 0.8 * step;
      }
    }

    _sandWeight = _sandWeight.clamp(0, 9999).toDouble();
    _whitePowderWeight =
        _whitePowderWeight.clamp(0, 9999).toDouble();
    _waterPercent = _waterPercent.clamp(0, 100).toDouble();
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
