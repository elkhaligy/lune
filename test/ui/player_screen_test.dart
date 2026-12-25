import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paroles/app/paroles_app.dart';
import 'package:paroles/app/service_locator.dart';
import 'package:paroles/ui/pages/player_screen/blocs/lyrics/lyrics_event.dart';
import 'package:paroles/ui/pages/player_screen/blocs/playback/playback_event.dart';

import '../fakes.dart';

class _EventCounter extends BlocObserver {
  final counts = <Type, int>{};

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    counts.update(event.runtimeType, (count) => count + 1, ifAbsent: () => 1);
  }
}

void main() {
  testWidgets('only the glow follows every frame', (tester) async {
    final counter = _EventCounter();
    final previous = Bloc.observer;
    Bloc.observer = counter;
    addTearDown(() => Bloc.observer = previous);
    await getIt.reset();
    setupServiceLocator(
      playerRepository: FakePlayerRepository(),
      lrclibApiRepository: FakeLrclibApiRepository(),
      translateApiRepository: FakeTranslateApiRepository(),
      lyricsLocalRepository: FakeLyricsLocalRepository(storedLyrics),
      coverApiRepository: FakeCoverApiRepository(),
      coverLocalRepository: FakeCoverLocalRepository(),
      savedWordsLocalRepository: FakeSavedWordsLocalRepository(),
      exportLocalRepository: FakeExportLocalRepository(),
    );
    await tester.pumpWidget(const ParolesApp());
    await tester.pump();
    counter.counts.clear();

    const frame = Duration(milliseconds: 16);
    for (var index = 0; index < 60; index++) {
      await tester.pump(frame);
    }

    expect(counter.counts[LyricsGlowTicked], greaterThan(50));
    expect(counter.counts[LyricsPositionTicked], inInclusiveRange(8, 11));
    expect(counter.counts[PlaybackPositionTicked], inInclusiveRange(8, 11));
    await tester.pumpWidget(const SizedBox());
  });
}
