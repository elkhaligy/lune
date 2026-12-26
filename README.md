<div align="center">

<img src="data/io.github.elkhaligy.Lune.svg" width="96" alt="">

# Lune

*Lune*, French for moon. Lyrics in any language, with English under them.

**Learn a language from the songs you love.**

Lune shows the lyrics of the song playing in Spotify, in time with the music, with an English translation under each line.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Platform: Linux](https://img.shields.io/badge/platform-Linux%20%7C%20Windows-lightgrey.svg)
![Flutter](https://img.shields.io/badge/Flutter-desktop-02569B.svg)

[Website](https://elkhaligy.github.io/lune/) · [Install](#install) · [Use](#use) · [Questions](#questions) · [Privacy](#privacy) · [Development](#development)

<img src="docs/screenshot.png" width="720" alt="Lune showing an album cover beside French lyrics with English under each line">

</div>

## Features

- **Moves smoothly.** The lyrics flow from line to line in a soft wave.
- **Lights up the words.** Each word glows as it is sung, using word timing where the lyrics have it.
- **Translates every line.** Keep the English visible, or hide it and guess first.
- **Repeats what you missed.** Loop a line, step between lines, or click one to hear it.
- **Takes its look from the song.** The window is painted from the album cover.
- **Remembers your songs.** Lyrics and translations you have seen load from your computer.
- **Needs no account.** There is no login and no API key.

## Coming features

- **Word history.** Looking up a word again keeps the songs it came from and counts how many times you clicked it.
- **Words in their own language.** Saved words are kept with the language they are in.
- **Highlighted saved words.** Words you saved stand out when they appear in other songs.
- **Song history.** See the songs you have played.
- **A progress bar in the music bar.**
- **More platforms.** A player for macOS.

## Install

### Linux

You need Linux and the [Spotify desktop app](https://www.spotify.com/download/linux/).

On Debian 13, Ubuntu 24.04 or newer, download the `.deb` from the [latest release](https://github.com/elkhaligy/lune/releases/latest), then:

```bash
sudo apt install ./lune_*_amd64.deb
```

On other distributions, unpack the `.tar.gz` from the same page and run `./lune`.

#### From source

You also need the [Flutter SDK](https://docs.flutter.dev/get-started/install/linux).

```bash
sudo apt install git make clang cmake ninja-build pkg-config libgtk-3-dev
git clone https://github.com/elkhaligy/lune.git
cd lune
make install PREFIX="$HOME/.local"
```

To update, run `git pull` and `make install` again. To remove it, run `make uninstall PREFIX="$HOME/.local"`.

### Windows

Windows support is new. You need Windows 10 (1809) or newer and the Spotify desktop app. Unzip `lune-*-windows-x64.zip` from the [latest release](https://github.com/elkhaligy/lune/releases/latest) and run `lune.exe`. The app is not signed, so Windows may warn you: choose **More info**, then **Run anyway**.

The volume on the cover moves Spotify's slider in the Windows volume mixer, not the one inside Spotify.

macOS project files exist, but the app can't see Spotify there yet.

## Use

Open Spotify, play a song, then open **Lune** from your app menu.

| To | Do this |
| --- | --- |
| Hear a line again | Click it |
| Repeat one line | Press the repeat button in the **Line** bar |
| Step a line back or forward | Press the arrows in the **Line** bar |
| Hide or show the English | Press the translate button. Hidden, it shows when you point at a line |
| Change song, pause | Use the large buttons |
| Change the volume | Scroll or drag up and down on the cover |
| See what a word means (French songs for now) | Click it in the line being sung, or right-click any word |
| See your saved words | Press the star in the title bar. **Export as a file** writes them to `~/Downloads` |
| Move in the song | Click the progress bar |
| Read ahead | Scroll, then press **Sync** to follow again |

## Questions

<details>
<summary><b>It says "No lyrics for this song"</b></summary>

Lyrics come from [LRCLIB](https://lrclib.net), a free library filled by its users, and it doesn't have every song. You can add missing lyrics there.

</details>

<details>
<summary><b>The words light up a little early or late</b></summary>

Many songs on LRCLIB time each line but not each word. Lune then estimates the words from their syllables.

</details>

<details>
<summary><b>The translation is missing or sounds wrong</b></summary>

Lune uses a free, unofficial Google Translate address. Google can limit it, so press "Try again" a little later. It translates slang and wordplay too literally, so treat the English as a hint.

</details>

<details>
<summary><b>It says "Spotify is closed", but Spotify is open</b></summary>

Lune only sees the Spotify desktop app on the same computer, not Spotify in a browser.

</details>

## Privacy

Lune has no accounts, no tracking and no server of its own.

| Service | What it receives | Why |
| --- | --- | --- |
| LRCLIB | The song's title, artist, album and length | To find the lyrics |
| Google Translate | The text of the lyrics, and words you click | To translate them |
| Spotify's image server | A request for the album cover | To show the cover |

Lyrics, translations and covers are saved in `~/.cache/lune`. You can delete that folder at any time. Words you save are kept in `~/.local/share/lune/saved_words.json`.

## Development

```bash
make run     # start it from this folder
make test    # analyze and test
make build   # release build
```

### Architecture

Each layer only knows the one to its right, and a test fails the build otherwise.

```mermaid
flowchart LR
    ui --> blocs --> services --> repositories --> outside["Spotify, LRCLIB,<br>Google, disk"]
```

| Folder in `lib` | What it does |
| --- | --- |
| `ui` | Draws the window and reports what you click |
| `ui/pages/*/blocs` | Turns events into the state of the screen: one bloc for playback, one for lyrics |
| `services` | All the logic: finding, translating and timing lyrics |
| `repositories` | Fetches and saves, nothing more |
| `core` | `Result`, `AppFailure` and logging, for every layer |
| `app` | Creates everything and connects it |

When a song starts:

```mermaid
flowchart LR
    spotify["Spotify changes song"] --> playback["Playback bloc<br>title and cover"]
    spotify --> lyrics["Lyrics bloc"]
    lyrics --> saved{"Saved?"}
    saved -- yes --> show["Show lyrics"]
    saved -- no --> find["Ask LRCLIB"] --> show --> translate["Add English"]
```

While it plays, every frame moves the glow and picks the current line. A slower timer, ten times a second, moves the progress bar and repeats a looped line.

The rules for the code are in [`AGENTS.md`](AGENTS.md).

### CI

| Workflow | Runs on | Job | Does |
| --- | --- | --- | --- |
| [`check.yml`](.github/workflows/check.yml) | Pull requests, pushes to `main` | `test` | Checks formatting, runs `make test`, uploads pictures of the window |
| | | `build` | Builds the Linux app |
| [`release.yml`](.github/workflows/release.yml) | A `v*` tag | `verify` | Checks the tag matches the version in `pubspec.yaml`, runs `make test` |
| | | `package` | Builds the `.deb` and `.tar.gz` |
| | | `publish` | Creates the GitHub release with both |

`main` is protected: changes arrive by pull request, and `test` and `build` must pass. The Windows app is built by the `windows` job (`check.yml`) and `package-windows` (`release.yml`).

CI uses the Flutter version in [`.flutter-version`](.flutter-version).

## Thanks

- [LRCLIB](https://lrclib.net) and the people who add lyrics to it
- [Flutter](https://flutter.dev)
- [Plus Jakarta Sans](https://github.com/tokotype/PlusJakartaSans), under the [OFL](assets/fonts/OFL-Jakarta.txt)

Lune is not affiliated with Spotify, LRCLIB or Google. Lyrics and album covers belong to their owners.

## License

[MIT](LICENSE)
