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
3. Open the PR using this exact structure. Write for **10-second skimming** without dropping technical facts: **no long sentences** (max ~15 words per line, no semicolon-packed paragraphs), structured `**Label:** short phrase` bullets, compact flow diagram, and a tight testing table:

```markdown
## What
One short sentence — what changed for the user.

## Why
One short sentence — the problem and chosen approach.

## How
- **API / Storage**
  - Short structured bullet (≤15 words)
  - Short structured bullet (≤15 words)
- **Logic**
  - Short structured bullet
- **UI**
  - Short structured bullet

## Flow
(Mermaid `flowchart LR` matching the real code path; omit for trivial copy/style tweaks)

## Screens
(Screenshots — before/after when changing UI — plus video/GIF proof. Invented songs only.)

## Testing
| Check | Result |
| --- | --- |
| `dart format lib test` & `make test` | passed (counts) |
| Preview / frame checks | short result |
| Narrow / wide / large, RTL & reduced motion | checked / not checked |

**Not verified:** short list, or "none".
```
