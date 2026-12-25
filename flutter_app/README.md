# Paroles (Flutter)

A rewrite of Paroles with an immersive design built around the album cover. It lives beside the GTK app, which is unchanged.

## Run

Linux needs the Flutter SDK, `cmake`, `ninja-build` and `libgtk-3-dev`.

```bash
flutter run -d linux --release
flutter test
```

`flutter test test/screenshot_test.dart` renders the window, with an invented song, to `build/preview_*.png`.

Only the Linux player is written. The Windows and macOS projects build the window, but show "Spotify is closed".

Lyrics, translations and covers are saved in `~/.cache/paroles-flutter`.
