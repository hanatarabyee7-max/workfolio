import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workfolio/data/login_dance_audio.dart';
import 'package:workfolio/screens/login_screen.dart';

class _RecordingAudio implements DanceAudio {
  int plays = 0;
  int stops = 0;
  @override
  void play() => plays++;
  @override
  void stop() => stops++;
  @override
  void dispose() {}
}

void main() {
  testWidgets(
    'dance loops until a non-shape tap and does not restart on another shape',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final audio = _RecordingAudio();
      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(onAuthenticated: () {}, danceAudio: audio),
        ),
      );
      await tester.pump(const Duration(seconds: 11));
      expect(audio.plays, 0);
      final first = find.byKey(const ValueKey('login-dance-character-0'));
      final second = find.byKey(const ValueKey('login-dance-character-1'));
      await tester.tap(first);
      await tester.pump();
      expect(audio.plays, 1);
      final initial = tester.getCenter(
        find
            .descendant(of: first, matching: find.byType(AnimatedContainer))
            .first,
      );
      await tester.pump(const Duration(milliseconds: 12500));
      await tester.pump(const Duration(milliseconds: 250));
      final moved = tester.getCenter(
        find
            .descendant(of: first, matching: find.byType(AnimatedContainer))
            .first,
      );
      expect(moved, isNot(initial));
      expect(audio.stops, 0);
      await tester.tap(second);
      await tester.pump();
      expect(audio.plays, 1);
      expect(audio.stops, 0);
      await tester.tap(find.byType(TextFormField).first);
      await tester.pump();
      expect(audio.stops, 1);
      await tester.tap(first);
      expect(audio.plays, 2);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
