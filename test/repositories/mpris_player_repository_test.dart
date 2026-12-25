import 'package:dbus/dbus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/repositories/mpris_player_repository.dart';

void main() {
  test('reads the artist from the list Spotify sends', () {
    final track = trackFromMetadata({
      'mpris:trackid': const DBusString('/com/spotify/track/invented'),
      'xesam:artist': DBusArray.string(['Invented Artist']),
    });
    expect(track?.artist, 'Invented Artist');
  });
}
