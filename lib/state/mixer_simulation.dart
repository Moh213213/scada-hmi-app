import 'package:flutter/foundation.dart';

class MixerSimulation extends ChangeNotifier {
  bool _running = false;
  bool _valveOpen = false;
  bool _acknowledged = false;
  double _sandWeight = 0.0;
  double _waterPercent = 4.0;
  double _mixerTemperature = 38.7;

  bool get running => _running;
  bool get valveOpen => _valveOpen;
  bool get acknowledged => _acknowledged;
  double get sandWeight => _sandWeight;
  double get waterPercent => _waterPercent;
  double get mixerTemperature => _mixerTemperature;

  void toggleRun() { _running = !_running; notifyListeners(); }
  void toggleValve() { _valveOpen = !_valveOpen; notifyListeners(); }
  void acknowledge() { _acknowledged = true; notifyListeners(); }
  void resetAlarm() { _acknowledged = false; notifyListeners(); }
  void setWaterPercent(double value) { _waterPercent = value.clamp(0, 100).toDouble(); notifyListeners(); }
  void setSandWeight(double value) { _sandWeight = value.clamp(0, 9999).toDouble(); notifyListeners(); }
  void setTemperature(double value) { _mixerTemperature = value.clamp(-20, 150).toDouble(); notifyListeners(); }
}
