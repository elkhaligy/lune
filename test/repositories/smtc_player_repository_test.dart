import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lune/repositories/smtc_player_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('lune/spotify');

  late Map<String, Object?>? state;
  late List<String> calls;
  late Duration now;
  late SmtcPlayerRepository repository;

  Map<String, Object?> playing({
    String title = 'Les Fenêtres',
    double position = 10,
    int stamp = 1,
    int coverVersion = 0,
  }) => {
    'title': title,
    'artist': 'Invented song',
    'album': 'Invented album',
    'isPlaying': true,
    'durationSeconds': 200.0,
    'positionSeconds': position,
    'positionAgeSeconds': 2.0,
    'reportStamp': stamp,
    'coverVersion': coverVersion,
    'volume': .5,
  };

  Future<void> read([int times = 1]) async {
    for (var time = 0; time < times; time++) {
      await repository.refresh();
    }
  }

  setUp(() {
    state = playing();
    calls = [];
    now = Duration.zero;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          return switch (call.method) {
            'read' => state,
            'cover' => Uint8List.fromList([1, 2, 3]),
            _ => null,
          };
        });
    repository = SmtcPlayerRepository(pollInterval: null, elapsed: () => now);
  });

  tearDown(() => repository.dispose());

  test('takes a song once it has held still', () async {
    await read(2);
    expect(repository.currentTrack, isNull);
    await read();
    expect(repository.currentTrack!.title, 'Les Fenêtres');
    expect(repository.positionSeconds, closeTo(12, .2));
    expect(repository.volume, .5);
  });

  test('gives each song its own id, in any alphabet', () async {
    state = playing(title: 'أغنية');
    await read(3);
    final first = repository.currentTrack!.id;
    state = playing(title: 'نشيد', stamp: 2);
    await read(3);
    expect(repository.currentTrack!.id, isNot(first));
  });

  test('keeps a seek while Windows still reports the old place', () async {
    await read(3);
    repository.playFrom(60);
    await read();
    now = const Duration(seconds: 2);
    await read();
    expect(repository.positionSeconds, closeTo(60, .2));
    expect(calls, contains('seek'));
  });

  test('keeps a pause until Windows catches up', () async {
    await read(3);
    repository.togglePlayback();
    await read();
    expect(repository.isPlaying, isFalse);
  });

  test('holds the cover the player sends', () async {
    state = playing(coverVersion: 1);
    await read(3);
    final url = repository.currentTrack!.coverUrl;
    expect(url, startsWith('player:'));
    expect(await repository.readCover(url), [1, 2, 3]);
  });

  test('knows an advertisement', () async {
    state = playing(title: 'Advertisement')..['album'] = '';
    await read(3);
    expect(repository.currentTrack!.isAdvertisement, isTrue);
  });

  test('forgets the player when Spotify closes', () async {
    await read(3);
    state = null;
    await read();
    expect(repository.isRunning, isFalse);
    expect(repository.currentTrack, isNull);
  });
}
