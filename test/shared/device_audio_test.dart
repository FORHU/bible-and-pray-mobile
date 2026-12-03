import 'package:biblenprayer/shared/audio/device_audio.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('microphone level', () {
    test('silence is flat, a loud voice is full height', () {
      expect(levelFromDbfs(-160), 0);
      expect(levelFromDbfs(-50), 0);
      expect(levelFromDbfs(-25), closeTo(.5, .001));
      expect(levelFromDbfs(0), 1);
      expect(levelFromDbfs(6), 1);
    });
  });

  group('what to play', () {
    const base = PlaybackItem(key: 'k', label: 'Genesis 1:1', subtitle: '', text: 'In the beginning');

    test('a streamed voice-over plays from its URL', () {
      const item = PlaybackItem(key: 'k', label: 'l', subtitle: '', text: 't', url: 'https://api.example/api/v1/voice-overs/1/audio');
      expect(audioSourceOf(item, web: false), (AudioSourceKind.url, 'https://api.example/api/v1/voice-overs/1/audio'));
    });

    test('your take plays from its file on a phone and from its blob URL on the web', () {
      const phone = PlaybackItem(key: 'k', label: 'l', subtitle: '', text: 't', localPath: '/data/tmp/verse.wav');
      const web = PlaybackItem(key: 'k', label: 'l', subtitle: '', text: 't', localPath: 'blob:http://localhost/123');
      expect(audioSourceOf(phone, web: false), (AudioSourceKind.file, '/data/tmp/verse.wav'));
      expect(audioSourceOf(web, web: true), (AudioSourceKind.url, 'blob:http://localhost/123'));
    });

    test('example recordings without audio are simulated', () {
      expect(audioSourceOf(base, web: false), isNull);
    });
  });
}
