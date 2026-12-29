---
name: plan-feature
description: Plan a Lune feature, screen, or UX flow before writing app code. Audit existing components for reuse, optionally rethink an existing flow with click counts, preview options before coding, and write a bottom-up implementation plan following AGENTS.md. Use when asked to plan, design, or rethink a screen or feature.
---

# Plan a feature

Write no app code (`lib/`) in this skill. Execute steps in order and stop at approval gates.

## 1. Reuse audit

Search before designing, and open matches to confirm they fit:
- `lib/ui/shared/` (`theme/`, `widgets/`)
- Closest existing widgets and blocs in `lib/ui/pages/`
- `lib/services/` (`thin_models/`, helpers) and `lib/repositories/` (`responses/`)

Output a short table: **Need | Existing path | Reuse / Extend / New (with reason)**. Note any outside API or platform limitation upfront.

## 2. Rethink flow (when simplifying or redesigning an existing screen)

Skip this step for a brand-new flow with no current screen.

1. Read the current screen, its popups/overlays, and backing services.
2. List the user's jobs (most frequent first), with today's steps and clicks.
3. For each step, ask in order: Can it go away? Can the app default/infer it? Can it merge into the current screen? Can the user start from the actionable item? What happens on error, empty state, or slow load?
4. Compare **Job | Clicks today | Clicks proposed**. If the new flow is not clearly better, say so and keep the current one.

## 3. Propose the design

1. Read `docs/rules/ui-design-system.md`, and `docs/design/motion.md` when anything moves. Follow `design-ui` (and `animation-essence` for motion). `AGENTS.md` and `docs/rules/` always win on architecture, accessibility, and tokens.
2. Render 1–2 visual options before coding in `lib/`:
   - For real Flutter widgets: use `preview-screen` (`test/tmp_preview_test.dart` using app tokens and widgets; delete after).
   - For new screens or motion comparisons: build an HTML mock and render/inspect it before writing Flutter code.
3. Cover stress cases too: narrow, normal and large windows; colourful, white and black-and-white covers; long wrapped lines; RTL (Arabic) and LTR lyrics; reduced motion. Use invented songs only.
4. Inspect every rendered image yourself, then present the options with your recommendation and one line of rationale.

**Stop.** Wait for the user to approve or iterate on the design.

## 4. Write the implementation plan

Read `docs/rules/bloc-and-layers.md` and `docs/rules/errors-and-logging.md`. Keep the plan **short and scannable without losing key details**—the **flow is the most important part**:

1. **Flow first**: show the end-to-end event/data flow across layers in a few crisp lines or a compact diagram (trigger → bloc → service/repository/API/storage → emitted state → UI, including error/edge branches).
2. **Bottom-up file & type list** (1–2 tight bullets per layer; omit unchanged layers):
   - Core helpers (`lib/core/`)
   - Repositories and responses (`lib/repositories/`)
   - Services and thin models (`lib/services/`, `lib/services/thin_models/`): rules, mapping, `guardRequest`
   - Blocs (`_bloc`, `_event`, `_state`, `_screen_data`, `_form_input`, `_ui_state`)
   - Screen and section widgets (`lib/ui/pages/`), plus `lib/app/service_locator.dart`
   - Service, bloc, and widget tests (`test/`) plus visual/motion verification cases
3. **Guardrails**: brief notes on rules at risk (and how the plan meets them), any intentional deviation (requiring a docs update in the same PR), out-of-scope items, and open questions.

**Stop.** Wait for approval, then build with `implement-feature`.
