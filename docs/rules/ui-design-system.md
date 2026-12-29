# Design System

- **The window is painted from the cover.** Its colours drift slowly behind everything, darkened at the sides, so anything on top is white or see-through white.
- **No other accent colours** inside the window. The eclipse's colours belong to the app icon only.
- **One winner**: the line being sung. Everything else is smaller and quieter.
- **Glass, not boxes**: a control group sits in a capsule of faint white. No cards, lines or borders for their own sake.
- **One solid button**: play or pause, a moon eclipsed to a crescent while paused.
- **Type**: Plus Jakarta Sans (`Jakarta`), with IBM Plex Sans Arabic fallback for Arabic text. Lyrics and titles are its heavy face (`display`). Arabic lines use zero letter-spacing so cursive letters join, and align right.
- **Colours, durations, curves, springs** come from `lib/ui/shared/theme/`.
- **Sizes**: cover and type grow with a large window; nothing moves other lines when the current one changes.
- **Accessibility**: every icon button has a name for screen readers, and a tooltip unless its symbol is as known as play or skip, text scales, reduced motion turns movement off, and nothing is said by colour alone.
- **Check** a narrow, a normal and a large window, LTR and RTL (Arabic) lyrics, with a colourful, a white and a black-and-white cover.
