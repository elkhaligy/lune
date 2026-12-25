# Paroles

A Linux desktop app (Flutter) that shows synced Spotify lyrics with English under each line, for people learning a language from songs.

## Commands

- `make run`: start from this folder
- `make test`: analyze and run all tests. Run it before every commit.
- `make build`: release build
- `make install PREFIX="$HOME/.local"`: update the copy in the app menu. Run `make uninstall` with the same prefix before renaming or removing installed files.

## Architecture

Dependencies point inward. `test/layers_test.dart` checks the imports; if it fails, fix the code, don't loosen the test.

| Folder in `lib` | Its one responsibility | May import, besides its own files |
| --- | --- | --- |
| `domain` | Songs, lyrics, which lyrics belong to a song, and word timing | nothing |
| `services` | The steps the app takes, and the interfaces it needs (`ports.dart`) | `domain` |
| `blocs` | Turns events into the state of the screen | `services`, `domain` |
| `repositories` | One class per outside provider, fulfilling an interface from `ports.dart` | `services`, `domain` |
| `ui` | What the user sees and clicks, and all user-facing text | `blocs`, `domain` |
| `main.dart` | Chooses the repositories, creates the blocs and connects everything | everything |

- `domain` and `services` never use Flutter, the network or the disk.
- Names and formats from an outside service (LRCLIB fields, MPRIS keys, LRC text) stay in its file in `repositories`.
- Repositories turn their failures into `ServiceUnavailable`. Storage never fails, it only has nothing stored.
- Results for a song that is no longer playing are dropped.
- Widgets in `ui/components` get plain data and callbacks, never a bloc.
- What changes every frame (position, sung words) rebuilds only the widgets that show it.

## Code

- Ask before adding a dependency.
- Comments explain why, not what.
- Name numbers that have a meaning, and put units in names.
- Durations and curves come from `AppMotion` in `ui/theme.dart`. Reduced motion turns movement off.

## Tests

- Tests never use the network or the real Spotify. Use the fakes in `test/fakes.dart`.
- A bug fix starts with a test that fails.
- `test/screenshot_test.dart` renders the window to `build/preview_*.png` with an invented song. Check UI changes there and in the running app.

## Repository

- The repo is public. Never commit real song lyrics, personal details, keys or local paths. Use invented lyrics in tests and screenshots.
- Commit with the GitHub noreply address already set in this repo.
- Do not create a release or push a `v*` tag unless asked.
- The version lives in `pubspec.yaml`. Add the same version to the metainfo file when releasing.
- `docs/` is the website, served by GitHub Pages from `main`. It loads nothing from other sites. Its demo lyrics are invented. Keep its install commands the same as in `README.md`.
