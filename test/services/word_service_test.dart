import 'package:flutter_test/flutter_test.dart';
import 'package:lune/core/result.dart';
import 'package:lune/repositories/responses/translation_response.dart';
import 'package:lune/services/word_service.dart';

import '../fakes.dart';

void main() {
  late FakeTranslateApiRepository translator;
  late WordService service;

  setUp(() {
    translator = FakeTranslateApiRepository(
      null,
      (text, target, source) => TranslationResponse('[$source] $text', source),
    );
    service = WordService(
      translator,
      FakeSavedWordsLocalRepository(),
      FakeExportLocalRepository(),
    );
  });

  test('cleans French, Russian and Arabic words', () {
    expect(service.buildWord('L’été,'), 'été');
    expect(service.buildWord('«Привет»,'), 'привет');
    expect(service.buildWord('حبـيـبي،'), 'حبيبي');
    expect(service.buildWord('قَلْبِي؟'), 'قَلْبِي');
  });

  test(
    'uses the song language for French, Russian and Arabic lookups',
    () async {
      final fr = await service.lookUpWord('feu', sourceLanguage: 'fr');
      expect((fr as Success<String>).data, '[fr] feu');

      final ru = await service.lookUpWord('небо', sourceLanguage: 'ru');
      expect((ru as Success<String>).data, '[ru] небо');

      final ar = await service.lookUpWord('حبيبي', sourceLanguage: 'ar');
      expect((ar as Success<String>).data, '[ar] حبيبي');
    },
  );

  test('does not force French onto Arabic or Russian words when song language differs', () async {
    final ar = await service.lookUpWord('حبيبي', sourceLanguage: 'fr');
    expect((ar as Success<String>).data, '[ar] حبيبي');

    final ru = await service.lookUpWord('небо', sourceLanguage: 'fr');
    expect((ru as Success<String>).data, '[auto] небо');

    final arNoHint = await service.lookUpWord('حبيبي');
    expect((arNoHint as Success<String>).data, '[ar] حبيبي');
  });
}
