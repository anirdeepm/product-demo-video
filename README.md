# product-demo-video

A Claude Code skill that turns a running web app into a short, on-brand demo film: 1080p60 MP4,
with music and sound effects, ready for X or LinkedIn.

It records real footage of your app with Playwright, composites it frame by frame into a branded
edit, scores it, and encodes it. You describe what to show; Claude writes the takes, the edit and
the score, then reviews preview frames before rendering.

## Two modes

- **normal** (default): lean on tokens. Claude scans the running app for brand values and controls,
  writes a short `storyboard.json`, and a generator produces the first cut. It's on-brand, with a
  personality archetype setting the music and motion.
- **maxx** (say "maxx"): reference-led and art-directed. Claude curates real launch-film references from
  [Launchscene](https://launchscene.app) (its MCP if connected), writes a one-page art direction, and
  hand-tunes camera, rhythm, framing and sound, then reviews each scene against the references.

## What the films look like

- A hook line with one highlighted word, then 3–5 short scenes of the real product, then an end card
- The app in a rounded window on your brand gradient (or tilted, or full-bleed), with grain
- Camera push-ins that follow the cursor to the action, then pan to where the result appears
- A drawn cursor with click ripples
- Brand-colour wipes between scenes (circle, slide, diagonal or drop, by personality)
- Quiet captions under the window: a soft frosted chip with a thin accent underline on one word
- A synthesized music bed (key, tempo, progression and rhythm vary per product) plus UI sounds synced to the picture
- UI and interaction sounds from [Bencho](https://bencho.dev/sounds) when you connect the Bencho MCP
  (Bencho Pro), adapted into the score at the exact frames; built-in synth sounds otherwise
- Smooth motion: takes are recorded in 2× slow motion, then played back at normal speed

## Install

Copy the folder into your Claude Code skills directory:

```bash
git clone https://github.com/anirdeepm/product-demo-video ~/.claude/skills/product-demo-video
```

Then ask Claude Code for a demo, for example: "make a 25-second launch video of this app for X".

## Optional: Bencho sounds

Connect the [Bencho MCP](https://bencho.dev/mcp) with your own Bencho Pro key and the skill fetches
UI sounds (clicks, swooshes, ticks, chimes) for each film:

```bash
claude mcp add --transport http bencho "https://bencho.dev/api/mcp?key=YOUR_KEY"
```

The sounds are fetched into each project's `sfx/` folder under your own Bencho licence. This
repository contains no Bencho sounds. Without the MCP, the 30 free sounds on bencho.dev (MIT) can be
pasted in by hand, or the built-in synthesized effects are used.

## Requirements

- Node 18+
- Google Chrome (or Chromium)
- `playwright-core`, found automatically; if it's missing, run `npm i -D playwright-core`
- An encoder: `ffmpeg` if installed, otherwise the bundled AVFoundation encoder on macOS
  (compiled on first use with `swiftc`, part of Xcode Command Line Tools)

## What's inside

| Path | Contents |
|---|---|
| `SKILL.md` | The workflow Claude follows and the rules that matter most |
| `references/storytelling.md` | Pacing, captions, camera, cursor, transitions, brand fidelity |
| `references/capture.md` | Recording takes in slow motion; seeding data; gotchas |
| `references/compositor.md` | The timeline, compositor, score and encoding |
| `references/review-checklist.md` | What to check before and after rendering |
| `references/direction.md` | Personality → archetype → music and motion |
| `references/maxx.md` | Maxx mode: references, art direction, hand-tuning, director's review |
| `scripts/` | Copied into each project: scan, init, capture, timeline, brand, direction, compositor, score, stills, render |

## Using the scripts by hand

```bash
cp ~/.claude/skills/product-demo-video/scripts/* my-demo/ && cd my-demo
node scan.mjs http://localhost:5173/ --src ..   # brand values + clickable controls
# write storyboard.json (schema in SKILL.md)
node init.mjs                                    # → brand.js, capture.mjs, timeline.js
APP_URL=http://localhost:5173/ node capture.mjs frames && node gen-clips.mjs
node stills.mjs stills --quick                   # contact sheet + checks with exact fixes
node render.mjs demo.mp4
```

## License

MIT — see [LICENSE](LICENSE).
