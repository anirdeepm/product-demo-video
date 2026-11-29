# product-demo-video

A Claude Code skill that turns a running web app into a short, on-brand demo film: 1080p60 MP4,
with music and sound effects, ready for X or LinkedIn.

It records real footage of your app with Playwright, composites it frame by frame into a branded
edit, scores it, and encodes it. You describe what to show; Claude writes the takes, the edit and
the score, then reviews preview frames before rendering.

## What the films look like

- A hook line with one highlighted word, then 3–5 short scenes of the real product, then an end card
- The app in a rounded window on your brand gradient, with grain
- Camera push-ins that follow the cursor to the action
- A drawn cursor with click ripples
- Brand-colour circular wipes between scenes
- Quiet captions under the window: a soft frosted chip with a thin accent underline on one word
- A synthesized music bed plus UI sounds (clicks, whooshes, ticks) synced to the picture
- Smooth motion: takes are recorded in 2× slow motion, then played back at normal speed

## Install

Copy the folder into your Claude Code skills directory:

```bash
git clone https://github.com/anirdeepm/product-demo-video ~/.claude/skills/product-demo-video
```

Then ask Claude Code for a demo, for example: "make a 25-second launch video of this app for X".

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
| `scripts/` | Templates copied into each project: capture, timeline, brand, compositor, score, stills, render |

## Using the scripts by hand

```bash
cp ~/.claude/skills/product-demo-video/scripts/* my-demo/ && cd my-demo
# fill in brand.js, write takes in capture.mjs
APP_URL=http://localhost:5173/ node capture.mjs frames
node gen-clips.mjs
# edit timeline.js (scenes, camera, captions, sound cues)
node stills.mjs stills        # contact sheet + timing checks
node render.mjs demo.mp4
```

## License

MIT — see [LICENSE](LICENSE).
