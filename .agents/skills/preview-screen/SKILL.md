---
name: preview-screen
description: Render the Paroles window, or an animation frame by frame, with a widget test. Use after building or restyling a screen, or when the user says "show me".
---

# Preview without running the app

1. `flutter test test/screenshot_test.dart` writes `build/preview_{narrow,wide,large}.png` with an invented song and cover.
2. For a state it doesn't cover, add a temporary test beside it, and delete it afterwards.
3. For motion, write a temporary test that renders the widget at several values of its clock, stacked in one picture.
4. **Look at every picture**: clipping, hard edges on glows and shadows, contrast.
5. Say it was a widget test. It cannot show smoothness, the real window or the real player.
