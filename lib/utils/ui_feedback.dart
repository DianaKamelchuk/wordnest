import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import '../data/app_settings.dart';

class UiFeedback {
  static final AudioPlayer _player = AudioPlayer()
    ..setPlayerMode(PlayerMode.lowLatency);

  static Future<void> tap() async {
    final s = AppSettings.instance;
    if (s.soundOn) {
      try {
        await _player.stop();
        await _player.play(AssetSource('sounds/tap.wav'), volume: 0.6);
      } catch (_) {}
    }
    if (s.vibrationOn) {
      try {
        final has = await Vibration.hasVibrator();
        if (has == true) {
          Vibration.vibrate(duration: 18, amplitude: 120);
        }
      } catch (_) {}
    }
  }
}