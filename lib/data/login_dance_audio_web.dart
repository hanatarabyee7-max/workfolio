import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'login_dance_audio.dart';

DanceAudio createDanceAudio() => _WebDanceAudio();

class _WebDanceAudio implements DanceAudio {
  final _audio = web.HTMLAudioElement()
    ..src = Uri.base.resolve('audio/login_dance.m4a').toString()
    ..loop = true
    ..preload = 'none';

  @override
  void play() {
    // Call synchronously from the tap so browser playback is user-initiated.
    _audio.play().toDart.then<void>((_) {}, onError: (Object _) {});
  }

  @override
  void stop() {
    _audio.pause();
    _audio.currentTime = 0;
  }

  @override
  void dispose() {
    stop();
    _audio.removeAttribute('src');
    _audio.load();
  }
}
