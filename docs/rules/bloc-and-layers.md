# Layers and Bloc

## Layers

| Folder in `lib` | Holds | May import |
|---|---|---|
| `core` | `Result`, `AppFailure`, logging | `core` |
| `repositories` | One class per outside source. No logic | `core` |
| `services` | Business logic and the thin models the app shows | `repositories`, `core` |
| `ui/**/blocs` | Events into screen state | `services`, `core` |
| the rest of `ui` | Widgets and all user-facing text | blocs, `services/thin_models`, `core` |
| `app` | Creates and connects everything | everything |

## Repositories

- Takes its client by constructor, returns a response or raw value, and lets a failed call throw.
- Names and formats of the outside service stop at the response class.
- Local repositories never fail: something unreadable is simply not stored.
- The player is the only interface (`PlayerRepository`), because it differs per system.

## Services

- An **operation** talks to repositories and returns `Result<T>`.
- A **calculation** takes what the caller already holds, cannot fail, and returns its value directly.
- Only a service maps responses to thin models.
- A service never calls another service. Helpers that several need are plain classes or functions beside it.
- Thin models are `Equatable`, `final`, one per file, in `services/thin_models/`, named `XThinModel`.

## Blocs

- A folder per bloc: `_bloc`, `_event`, `_state`, `_screen_data`, `_form_input`, `_ui_state`.
- State has three parts: `XScreenData` (what services returned), `XFormInput` (what the user typed or picked) and `XUiState` (status, failures, progress). A bloc with nothing typed or picked has no `XFormInput`.
- Events carry primitives only.
- One named method per event, `on<XEvent>(_onX)`, never a lambda.
- Events that load the same data share one `restartable()` handler, so a slow old answer never wins.
- Blocs don't know each other. Each listens to the service it needs.
- What changes every frame (position, sung words) rebuilds only the widgets that show it.

## Screens

- `XScreen` provides the blocs, private `_XScreenBody` builds.
- A screen's `build` is short; each section is its own widget file.
- Widgets under `widgets/` that only draw get plain data and callbacks.

## Tests

- Services and blocs are tested; tests never use the network or the real Spotify.
- A bug fix starts with a test that fails.
