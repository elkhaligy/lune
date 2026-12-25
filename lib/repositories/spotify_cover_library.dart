import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

import '../services/ports.dart';
import 'web_request.dart';

/// CoverLibrary that downloads covers from Spotify and keeps them in a folder.
class SpotifyCoverLibrary implements CoverLibrary {
  const SpotifyCoverLibrary(this._client, this._folder);
  final http.Client _client;
  final Directory _folder;

  @override
  Future<Uint8List> load(String coverUrl) async {
    if (!coverUrl.startsWith('https://')) {
      throw const ServiceUnavailable('Not a web address');
    }
    final file = File(
      path.join(_folder.path, '${sha256.convert(utf8.encode(coverUrl))}'),
    );
    try {
      return await file.readAsBytes();
    } on IOException {
      final bytes = (await requestBytes(_client, Uri.parse(coverUrl)))!;
      try {
        await _folder.create(recursive: true);
        await File('${file.path}.tmp').writeAsBytes(bytes);
        await File('${file.path}.tmp').rename(file.path);
      } on IOException catch (error) {
        debugPrint('Could not save cover: $error');
      }
      return bytes;
    }
  }
}
