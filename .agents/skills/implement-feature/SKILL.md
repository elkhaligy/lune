---
name: implement-feature
description: Implement, review and open a PR for a Lune feature. Use whenever building, adding or changing a feature or UI.
---

# Implement a feature

Follow the steps in order. Do not skip verification or media checks.

## 1. Explore & branch

1. Branch from up-to-date `main` (`feat/…`, `fix/…`, `chore/…`), unless already on the feature branch.
2. Search for the feature's nouns and list in a few lines: **What exists / What is missing / What I will reuse**.

## 2. Load applicable rules

Check the routing table in `AGENTS.md` and read every `docs/rules/*.md` or `docs/design/*.md` file your change touches. Write down the rules at risk for step 4. If a change must deviate from a rule, state why and update the doc in the same PR.

## 3. Build bottom up

1. Core helpers (`lib/core/`)
2. Repositories and responses (`lib/repositories/`)
3. Services and thin models (`lib/services/`, `lib/services/thin_models/`)
4. Blocs (`_bloc`, `_event`, `_state`, `_screen_data`, `_form_input`, `_ui_state`)
5. Widgets (`lib/ui/`) and `lib/app/service_locator.dart`
6. Tests for services, blocs, and affected UI/motion (`test/`)

## 4. Review & verify

1. Review your whole diff (`git diff main`) against step 2: layer boundaries, theme tokens only, `package:` imports, one class per file, `guardRequest` error handling, no real lyrics or secrets.
2. Run the verification block in `AGENTS.md`:
   ```bash
   dart format lib test
   make test
   ```

## 5. Visual & motion proof

- Use `preview-screen` to verify narrow, wide, and large windows, plus RTL/Arabic and reduced motion when touched.
- Capture **screenshots** (before and after when changing existing UI or fixing a visual bug) and a **video recording** (`.mp4` or `.gif`) proving the bug fix, flow, or animation, using invented songs only.
- Inspect every screenshot and video yourself before opening the PR.

## 6. Commit & open PR

1. Commit using Conventional Commits (max 72 chars) with the repo's GitHub noreply email, and push the branch.
2. Commit media assets to an orphan/asset branch (`pr-assets/<short-name>`, never merged into `main`) and embed screenshots with `https://github.com/<owner>/<repo>/blob/<commit>/<path>?raw=true` (and link/embed videos).
3. Open the PR using this exact structure. Keep every section **short to medium length**—easy to scan and comment on quickly while keeping the facts and decisions needed to review (1–2 sentences for `What`/`Why`, tight bullets for `How`, compact `Flow` and `Testing` table; no walls of text or file-by-file dumps):

```markdown
## What
One or two sentences describing what the user can do now or what was fixed.

## Why
The problem or requirement solved and the design decision taken.

## How
- **Data / API:** repositories, responses, storage format
- **Logic:** services, calculations, thin models
- **UI:** screens, widgets, motion, typography
- **Notes:** any doc/skill updates or migration details

## Flow
(Mermaid `flowchart LR` matching the real code path; omit for trivial copy/style tweaks)

## Screens
(Required for UI changes, new features, and bug fixes: screenshots — before/after where applicable — plus video recording proving the fix or feature. Invented songs only.)

## Testing
| Check | Result |
| --- | --- |
| `dart format lib test` & `make test` | passed (counts) |
| Preview / frame checks | what was observed |
| Narrow / wide / large, RTL & reduced motion | checked / not checked |

**Not verified:** list anything not run (e.g. real Spotify player, Windows/macOS), or "none".
```
