import 'package:flutter_test/flutter_test.dart';
import 'package:lune/core/result.dart';
import 'package:lune/core/text_script.dart';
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

  test('uses the song language whenever the word script matches', () async {
    final fr = await service.lookUpWord('feu', sourceLanguage: 'fr');
    expect((fr as Success<String>).data, '[fr] feu');

    final ru = await service.lookUpWord('небо', sourceLanguage: 'ru');
    expect((ru as Success<String>).data, '[ru] небо');

    final ar = await service.lookUpWord('حبيبي', sourceLanguage: 'ar');
    expect((ar as Success<String>).data, '[ar] حبيبي');

    final fa = await service.lookUpWord('دوست', sourceLanguage: 'fa');
    expect((fa as Success<String>).data, '[fa] دوست');

    final he = await service.lookUpWord('שלום', sourceLanguage: 'he');
    expect((he as Success<String>).data, '[he] שלום');
  });

  test(
    'falls back to auto when song language is unknown or a different script',
    () async {
      final arFromFr = await service.lookUpWord('حبيبي', sourceLanguage: 'fr');
      expect((arFromFr as Success<String>).data, '[auto] حبيبي');

      final ruFromFr = await service.lookUpWord('небо', sourceLanguage: 'fr');
      expect((ruFromFr as Success<String>).data, '[auto] небо');

      final arNoHint = await service.lookUpWord('حبيبي');
      expect((arNoHint as Success<String>).data, '[auto] حبيبي');
    },
  );

  test('formats detected language names and hides English/auto', () {
    expect(languageDisplayName('ar'), 'Arabic');
    expect(languageDisplayName('fr'), 'French');
    expect(languageDisplayName('ru'), 'Russian');
    expect(languageDisplayName('fa'), 'Persian');
    expect(languageDisplayName('he'), 'Hebrew');
    expect(languageDisplayName('zh-CN'), 'Chinese');
    expect(languageDisplayName('en'), '');
    expect(languageDisplayName('auto'), '');
    expect(languageDisplayName(''), '');
  });
}
