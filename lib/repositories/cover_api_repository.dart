import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:paroles/repositories/web_request.dart';

/// Spotify's image server.
class CoverApiRepository {
  const CoverApiRepository(this._client);
  final http.Client _client;

  Future<Uint8List> download(String coverUrl) async =>
      (await requestBytes(_client, Uri.parse(coverUrl)))!;
}
