# Lune: Agent Instructions

Canonical rules for any AI agent working here. `CLAUDE.md` symlinks to this file.

**Editing these docs**: keep rules tight. Edit a rule before adding one. If a change must deviate from a rule, say why and update the rule in the same PR.

**Readability and logical flow come first.** Name everything for what it is, and lay out code, files and docs top to bottom in execution order.

## Project

A desktop app (Flutter) that shows synced Spotify lyrics with English under each line, for people learning a language from songs. Translations and word lookup follow each song's language, with RTL support for Arabic lyrics. Linux and Windows have players; macOS does not yet; there is also a web app. The app's own text is English.

`docs/` also holds the website (`index.html`, `style.css`, `page.js`, `moon.js`, libraries in `vendor/`), served by GitHub Pages from `main`.

## Invariants

1. **One-way dependencies**: `ui → services → repositories`, and `core` for all. Blocs never import repositories. `test/layers_test.dart` checks this; fix the code, don't loosen the test.
2. **Services** never throw from an operation (`guardRequest` → `Result<T>`), never call another service, and never return a repository's response.
3. **Blocs** hold no business logic: they call services, store what comes back and emit.
4. **Tokens**: colours, durations, curves and springs live only in `lib/ui/shared/theme/`.
5. **Code**: `package:` imports only. One class per file (private `_` helpers and `sealed` hierarchies excepted). Names say what a thing is, units included. Comments explain why, not what. Ask before adding a dependency.

## Read before acting

| When your task touches | Read first |
|---|---|
| Blocs, services, repositories, a new screen | `docs/rules/bloc-and-layers.md` |
| `Result`, `AppFailure`, error messages, logging | `docs/rules/errors-and-logging.md` |
| Layout, colour, type, accessibility | `docs/rules/ui-design-system.md` |
| Animation of any kind | `docs/design/motion.md` |

### Procedural skills

| When the task is | Load skill |
|---|---|
| Planning or rethinking a feature or screen | `plan-feature` |
| Building or changing a feature | `implement-feature` |
| Fixing a bug | `fix-bug` |
| Seeing a screen without running the app | `preview-screen` |
| Designing, restyling or animating | `design-ui` |
| Judging or debugging how something moves | `animation-essence` |
| Creating, naming, or reviewing GitHub workflows | `github-workflows` |

## Verification (every change)

```bash
dart format lib test
make test            # agent docs, analyze and all tests
```

## Git

- Branch from up-to-date `main` (`feat/…`, `fix/…`, `chore/…`). Conventional Commits, max 72 characters.
- The repo is public. Never commit real song lyrics, personal details, keys or local paths. The exceptions are the README's demo pictures, `docs/screenshot.png` and `docs/demo.gif`.
- Commit with the GitHub noreply address set in this repo. No tags or releases unless asked.
- PRs follow the structured format in `implement-feature` (`What`, `Why`, `How`, `Flow`, `Screens`, `Testing`) and carry screenshot and video proof on a `pr-assets/<name>` branch for UI changes, features and bug fixes.

## Commands

- `make run`, `make test`, `make build`
- `make install PREFIX="$HOME/.local"` updates the copy in the app menu. Run `make uninstall` with the same prefix before renaming installed files.
- The version lives in `pubspec.yaml`; add it to the metainfo file when releasing.
