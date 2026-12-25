import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/repositories/mpris_player_repository.dart';

/// Spotify on a bus of its own, which takes its time to report a new state.
class SlowSpotify extends DBusObject {
  SlowSpotify() : super(DBusObjectPath('/org/mpris/MediaPlayer2'));

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall call) async =>
      DBusMethodSuccessResponse();

  @override
  Future<DBusMethodResponse> getAllProperties(String interface) async =>
      DBusGetAllPropertiesResponse({
        'PlaybackStatus': const DBusString('Playing'),
      });
}

void main() {
  test('pauses at once, without waiting for Spotify to say so', () async {
    final folder = Directory.systemTemp.createTempSync();
    final server = DBusServer();
    final address = await server.listenAddress(DBusAddress.unix(dir: folder));
    final spotify = DBusClient(address);
    await spotify.registerObject(SlowSpotify());
    await spotify.requestName('org.mpris.MediaPlayer2.spotify');
    final player = MprisPlayerRepository(client: DBusClient(address));
    await player.changes.first;

    var changes = 0;
    player.changes.listen((_) => changes++);
    player.togglePlayback();
    expect(player.isPlaying, isFalse);
    final stopped = player.positionSeconds;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(player.positionSeconds, stopped);
    expect(changes, 1);

    await player.dispose();
    await spotify.close();
    await server.close();
    folder.deleteSync(recursive: true);
  });

  test('reads the artist from the list Spotify sends', () {
    final track = trackFromMetadata({
      'mpris:trackid': const DBusString('/com/spotify/track/invented'),
      'xesam:artist': DBusArray.string(['Invented Artist']),
    });
    expect(track?.artist, 'Invented Artist');
  });
}
