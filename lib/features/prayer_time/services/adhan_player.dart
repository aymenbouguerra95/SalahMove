import 'package:audioplayers/audioplayers.dart';

class AdhanPlayer {
  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> play() async {
    await _audioPlayer.play(AssetSource('sounds/adhan.mp3'), volume: 1.0);
  }

  Future<void> stop() async {
    await _audioPlayer.stop();
  }
}
