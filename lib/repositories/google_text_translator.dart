import 'package:http/http.dart' as http;

import '../services/ports.dart';
import 'web_request.dart';

/// TextTranslator backed by Google Translate.
///
/// Free and needs no key, but unofficial: Google may change or limit it.
class GoogleTextTranslator implements TextTranslator {
  const GoogleTextTranslator(this._client);
  final http.Client _client;

  @override
  Future<TranslatedText> translate(String text, String targetLanguage) async {
    final answer = await requestJson(
      _client,
      Uri.https('translate.googleapis.com', '/translate_a/single', {
        'client': 'gtx',
        'sl': 'auto',
        'tl': targetLanguage,
        'dt': 't',
      }),
      form: {'q': text},
    );
    // The answer is [[[translated, original, …], …], …, detected language, …].
    if (answer case [
      final List<dynamic>? sentences,
      _,
      final String source,
      ...,
    ]) {
      final translated = [
        for (final sentence in sentences ?? const [])
          if (sentence case [final String part, ...]) part,
      ].join();
      return TranslatedText(translated, source);
    }
    throw const ServiceUnavailable('Unexpected answer from Google Translate');
  }
}
