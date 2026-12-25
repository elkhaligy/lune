import 'package:http/http.dart' as http;
import 'package:paroles/repositories/responses/lrclib_record_response.dart';
import 'package:paroles/repositories/web_request.dart';

const _notFoundCodes = {400, 404};

/// LRCLIB, a free online lyrics library.
class LrclibApiRepository {
  const LrclibApiRepository(this._client);
  final http.Client _client;

  Future<LrclibRecordResponse?> findExact({
    required String title,
    required String artist,
    required String album,
    required int durationSeconds,
  }) async {
    final record = await requestJson(
      _client,
      Uri.https('lrclib.net', '/api/get', {
        'track_name': title,
        'artist_name': artist,
        'album_name': album,
        'duration': '$durationSeconds',
      }),
      notFoundCodes: _notFoundCodes,
    );
    return record is Map<String, dynamic>
        ? LrclibRecordResponse.fromJson(record)
        : null;
  }

  Future<List<LrclibRecordResponse>> search({
    required String title,
    required String artist,
  }) async {
    final records = await requestJson(
      _client,
      Uri.https('lrclib.net', '/api/search', {
        'track_name': title,
        'artist_name': artist,
      }),
      notFoundCodes: _notFoundCodes,
    );
    if (records is! List) return const [];
    return [
      for (final record in records.whereType<Map<String, dynamic>>())
        LrclibRecordResponse.fromJson(record),
    ];
  }
}
