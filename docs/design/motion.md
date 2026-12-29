# Motion

**A number over time, shaped by a curve, turned into a look.** Motion lives in widgets, never in a bloc.

## Principles

1. **Starts fast, settles softly.** No ease-in on arrival and no visible bounce or overshoot.
2. **Nothing jumps.** What changes moves, fills or fades from old to new.
3. **One change, one movement**, on one clock.
4. **Motion explains.** It shows where the voice is or where a thing came from.
5. **Reduced motion turns it off.**

## What moves

| Change | How |
|---|---|
| Following the song | A wave: each line sets off a moment after the one ahead of it, keeps its speed when interrupted, and lands softly: lines travel as pictures, which can sit between pixels |
| Mouse wheel | A stiffer spring toward the summed steps |
| Sung words | A soft edge sliding pixel by pixel in the line's reading direction (LTR or RTL), with one glow travelling on it |
| A line becomes current | Scales and sharpens; other lines keep their places |
| Cover, play and pause | Shrinks a little while paused, leans toward the pointer |
| My words | Pours out of the star button and goes back into it, the player blurring behind |
| Play and pause | The button is a moon: it glows while playing, a shadow leaves a crescent while paused, and one symbol grows out of the other |
| A translation arriving | Its line makes room and it fades in, the current line staying in view |
| Skipping a song | The shadow crosses the button toward the side pressed |
| The background, always | Four fields of the cover's colours, each on its own path, looping without a jump |
| New song | The background cross-fades, the new cover comes forward as the old steps back, and the logo's moon turns once, as it does under the pointer |
| The logo, always | A slow glow, painted apart so nothing else repaints |

## Traps

| Symptom | Cause |
|---|---|
| A glow swells from letter to letter | It was drawn per letter. Draw one light and move it |
| A glow or shadow ends in a hard edge | Something clips it. Let it fade out by itself |
| A drawn shape has jagged edges on Linux | Impeller does not smooth paths. Use a glyph, a circle or a rounded box |
| A line hops or stops dead as it lands | Text moves in whole pixels. Move a picture of it, and switch to text once still, on a whole pixel |
| Letters are spaced unevenly or crawl in scaled text | Glyphs are rounded to pixels one by one. Scale a picture of the text (`ScaledPicture`) |
| The fill jitters once a second | The player's report snapped the clock. Ease small differences |
| RTL fill or glow runs backwards or shifts left | `TextPainter.layout` omitted `minWidth: maxWidth` (so single lines sit at `x = 0`), or the mask/glow painted from `0` instead of mirroring around `row.left + row.width` |
| Arabic letters disconnect in display text | Non-zero `letterSpacing` breaks HarfBuzz cursive joining. Use `0` for Arabic |

## Check

Still pictures hide motion faults. Render frames with `preview-screen` and look at each one.
