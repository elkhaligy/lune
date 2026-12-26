---
name: animation-essence
description: The essence of animation and how to debug it. Use when adding, changing or reviewing motion, or when motion stutters, jumps, wobbles or feels stiff.
---

# The essence of animation

**A number over time, shaped by a curve, turned into a look.** State says what is true now. The widget decides how to get there.

`docs/design/motion.md` holds this app's principles, motions and traps. Read it first.

## Before building

Answer each in a sentence:

1. What moves, and what does the movement explain?
2. What starts it? It must be an event, never every frame.
3. What happens if it is started again halfway?
4. What else changes size or position meanwhile?
5. How is it drawn while moving and at rest? A switch between the two must give identical pixels.

Then mock it (see `design-ui`) and let the user pick by feel.

## When it looks wrong

Numbers can be right while the picture is wrong. Narrow it in this order, and stop when the fault shows.

1. **Name the fault**: which part, and when (start, middle, last 200 ms).
2. **Trace the value** frame by frame in a widget test. Look for stalls, overshoot and late steps. A test that only waits for the end proves nothing.
3. **Capture the real renderer** frame by frame (`RepaintBoundary.toImage` in a release build). Widget tests don't show how Impeller rounds or smooths.
4. **Switch one effect off at a time** to find the cause.
5. **Record the real screen** if captures show nothing: captures redraw the picture and can miss what only the screen does.
6. **Time the frames** (`addTimingsCallback`) on a real song. Late frames look like jumps.

Delete the temporary harness afterwards.

## Done

- A test samples the motion on the way, not only its end.
- Reduced motion turns it off.
- Frames stay on time.
- Say what was not watched. Only the user can judge how it feels.
- A new trap goes into `docs/design/motion.md`.
