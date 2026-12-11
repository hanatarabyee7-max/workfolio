import 'login_dance_audio.dart';

DanceAudio createDanceAudio() => _SilentDanceAudio();

class _SilentDanceAudio implements DanceAudio {
  @override
  void play() {}
  @override
  void stop() {}
  @override
  void dispose() {}
}
