# The compositor, timeline and score

## Files

| File | Edit? | Role |
|---|---|---|
| `brand.js` | yes, once | Fonts, colours, gradients, wipes, logo, illustrations, caption style, cursor |
| `timeline.js` | yes | Scenes, camera keys, captions, sound cues — the film's one clock |
| `demo.html` | rarely | `render(t)`; builds the scenes from brand.js + timeline.js |
| `audio.html` | the MUSIC block | Music bed + sound effects placed from timeline.js |
| `clips.js` | generated | Takes' frames, cursor logs, marks (`node gen-clips.mjs`) |

## Why frame-by-frame

`render(t)` sets every element's style from the film time `t`; `render.mjs` calls it for each of
`END × 60` frames and screenshots. The output is deterministic — no dropped frames, no timing
drift, any effect CSS can draw. Two rules follow:
- No CSS animations or transitions inside demo.html. Compute everything from `t` with `spring()`,
  `eOut`, `eIO`, `prog()`.
- Await image decode before the screenshot (`img.decode()`), or frames flash blank.

## timeline.js

- `SCENES`: `{ id, kind: 'hook' | 'clip' | 'end', at, ... }`. `at` is where the scene's wipe starts.
  Each scene stays visible until the next one's wipe has covered it (`next.at + 0.6`).
- Clip scenes: `take`, `off`, `speed` map scene time → take time: `src = off + l * speed`. Negative
  `off` holds the first frame briefly while the window rises in. `bg` picks a background,
  `noCursor` hides the cursor, `wipeFrom: [x, y]` sets where the rings open, `cam` are camera keys.
- Use marks, not magic numbers: `const d = M('dream')` then `d.open + 0.55`. Re-recording a take
  then re-syncs the camera, captions and sounds automatically.
- `film(sceneId, takeSec)` turns a take moment into film time (for captions and cues).
- `aim(take, takeSec)` gives the cursor position as camera focus.
- `CAPTIONS`: `[from, to, html, sprite?]` with `<mk>word</mk>` for the underlined word.
- `CUES`: extra sounds on product moments (see audio below).
- Hook timings (`words`, `mark`, `subAt`, `exit`) and end-card timings are derived at the bottom so
  picture and sound agree.

## demo.html at a glance

- 1920×1080 stage. Clip scenes: brand background (+ grain), the window (1600×900 at 160,36,
  radius from brand), the camera layer inside it, the SVG cursor and press ripple.
- Window rises in with `spring(l - 0.05, 150, 16)`; background scales 1.10 → 1.04 over 4 s.
- Camera: eased between keys, clamped so it never shows past the frame's edges.
- Wipes: three ring layers per cut, below the incoming scene's z-index; the scene itself is
  revealed through a growing `clip-path: circle()`.
- Hook: words split from `lines`, each springs up; `.mk > i` highlighter scales in from the left.
- End card: logo springs + wipes in (clip-path), tagline, small line, sprites orbit in on springs.
- Caption: one `#cap` element, styles from `BRAND.caption` (see storytelling.md §4).
- `window.cadence()` and `window.lint()` power the checks printed by stills.mjs / render.mjs.

Springs used (stiffness, damping) — these feel right at 60 fps:
- Words/headlines `210, 13`; sub-lines `210, 14`; window `150, 16`; logo `160, 12`;
  sprites `170–200, 11`.

## Extending

- New scene kind (a stat card, a split screen, a phone frame): add a branch in the build loop and
  in `render`, keyed on `kind`. Keep it a pure function of `t`.
- Several clips in one scene (before/after): give the scene `takes: [...]` and two windows. Keep the
  same camera/cursor helpers.
- Vertical (9:16) cut: change the stage to 1080×1920, the window to fit, re-capture at a 9:16 viewport.

## audio.html

OfflineAudioContext at 48 kHz, seeded noise, so the score is identical on every render. Normalised
to −1 dBFS and returned as a 16-bit WAV.

- **Music bed**: a four-chord loop (`MUSIC.chords`, MIDI) at `MUSIC.bpm`: detuned triangle pad
  through a low-pass, a sub on each downbeat, a plucked eighth-note arpeggio, off-beat shaker while
  the product is on screen. Fades in over 0.6 s; arpeggio stops at the end card; a rolled chord
  blooms under it. Choose chords for the brand's mood (major 7ths = warm/hopeful; minor 9ths =
  calm/serious; faster BPM + brighter = playful).
- **Sound effects**, all from timeline.js: a pop per hook word (rising), a sweep as the highlighter
  draws, a falling shimmer on the hook exit, a whoosh into every wipe, a click on every press in the
  takes, end-card boing + sweep + sprite pops + ding.
- **Cues** for product moments: `[t, 'ticks', n, gap]` for staggered entrances (cards dealt),
  `'boing'` for squash/spring interactions, `'run'` for a spin or shuffle, `'pop'`, `'ding'`,
  `'whoosh'`.
- Captions are silent by default (`BRAND.caption.sound`), so text doesn't call for attention.
- Keep effects small: ticks ~0.05, clicks ~0.32, whooshes ~0.28 peak. The music sits at 0.5.

## Encoding

`render.mjs` uses ffmpeg (libx264 CRF 16, yuv420p, BT.709, AAC 192k, faststart) when installed,
otherwise compiles `encode.swift` once (`swiftc -O`) and uses AVFoundation (H.264 High, BT.709,
~18 Mbps at 1080p, AAC). Either way: 1920×1080, 60 fps, a file X and LinkedIn take directly.
