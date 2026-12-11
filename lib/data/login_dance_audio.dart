import 'login_dance_audio_stub.dart'
    if (dart.library.js_interop) 'login_dance_audio_web.dart'
    as platform;

abstract interface class DanceAudio {
  void play();
  void stop();
  void dispose();
}

DanceAudio createDanceAudio() => platform.createDanceAudio();
