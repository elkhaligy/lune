---
name: implement-feature
description: Implement, review and open a PR for a Paroles feature. Use whenever building, adding or changing a feature or UI.
---

# Implement a feature

1. **Branch** from up-to-date `main`. Search for the feature's nouns and list: what exists, what is missing, what you will reuse.
2. **Read** the rules your change touches (see `AGENTS.md`) and write down the ones at risk.
3. **Build bottom up**: repository and response, service and thin model, bloc, widgets, then `app/service_locator.dart`.
4. **Test** services and blocs.
5. **Review** your whole diff against step 2, then run the verification block in `AGENTS.md`.
6. **Look** at it: `preview-screen`, then the running app.
7. **Open a PR** saying what the user can now do, why, what you checked and what you did not. UI changes carry screenshots, animations a frame strip or video. Use invented songs only.
