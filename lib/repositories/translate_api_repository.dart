import 'package:http/http.dart' as http;
import 'package:lune/repositories/responses/translation_response.dart';
import 'package:lune/repositories/web_request.dart';

/// Google Translate. Free and needs no key, but unofficial.
class TranslateApiRepository {
  const TranslateApiRepository(this._client);
  final http.Client _client;

  Future<TranslationResponse> translate(
    String text,
    String targetLanguage, {
    String sourceLanguage = 'auto',
  }) async {
    final answer = await requestJson(
      _client,
      Uri.https('translate.googleapis.com', '/translate_a/single', {
        'client': 'gtx',
        'sl': sourceLanguage,
        'tl': targetLanguage,
        'dt': 't',
      }),
      form: {'q': text},
    );
    // The answer is [[[translated, original, …], …], …, detected language, …].
    if (answer case [
      final List<dynamic>? sentences,
      _,
      final String? source,
      ...,
    ]) {
      final translated = [
        for (final sentence in sentences ?? const <dynamic>[])
          if (sentence case [final String part, ...]) part,
      ].join();
      return TranslationResponse(translated, source ?? sourceLanguage);
    }
    throw const FormatException('Unexpected answer from Google Translate');
  }
}
