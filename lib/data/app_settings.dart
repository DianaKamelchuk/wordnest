import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  bool soundOn = true;
  bool vibrationOn = true;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    soundOn = p.getBool('sound_on') ?? true;
    vibrationOn = p.getBool('vibration_on') ?? true;
    notifyListeners();
  }

  Future<void> setSound(bool v) async {
    soundOn = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool('sound_on', v);
  }

  Future<void> setVibration(bool v) async {
    vibrationOn = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool('vibration_on', v);
  }
}