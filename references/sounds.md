# UI and interaction sounds from Bencho

[Bencho](https://bencho.dev/sounds) has ~180 hand-shaped UI sounds (clicks, swooshes, ticks,
chimes, bounces). They're synthesised with Web Audio rather than recorded, which is the same
technique the score uses, so they drop straight into `audio.html` and stay sample-accurate.

Use them whenever they're available. They sound more polished than the built-in synth effects.
When they aren't available, the built-in effects stay in place and nothing else changes.

## Licence: read before fetching

From bencho.dev/licence:

- **Free-plan sounds (30)** and the code the site's Code pane gives for them are **MIT**. Anyone may
  use them, account or not; keep the MIT notice with substantial copies of the code.
- **Pro sounds** are licensed to **the person whose account holds Bencho Pro**. They may be used in
  anything that person makes (a demo film included), commercially, with no credit needed. They may
  **not** be passed on as themselves: no sound packs or libraries, nothing that hands them to other
  people, and no training datasets. Each person needs their own Pro.

So:
- Fetch sounds into the **project's** demo source folder (`sfx/`), never into this skill. The skill's
  `.gitignore` excludes `sfx/`, and the skill must never ship Bencho code.
- If the project repo is public, add `sfx/` to its `.gitignore` too. The rendered MP4 is the thing
  you made and can go anywhere; the sound code itself doesn't.
- Never scrape bencho.dev or its scripts for sounds. Use the routes below.

## Route 1: the Bencho MCP (Pro)

Check whether Bencho tools are available (`ToolSearch` for "bencho"). If they aren't, and the user
has Pro, tell them how to connect it, once:

```bash
claude mcp add --transport http bencho "https://bencho.dev/api/mcp?key=<their key>"
```

They make the key in the account menu on bencho.dev. It is shown once and is private, so they
paste it themselves; never ask for the key in chat. Then restart Claude Code.

The MCP has a tool that **finds sounds** by name, feel or use ("soft click", "success", "toggle
off"), optionally inside one family, and one that **hands over a sound** as a small Web Audio
player (no audio file, no packages).

For each role the film uses, search and take one sound. Pick by feel, matched to the archetype:
`playful` likes rounder, bouncier sounds, `precise` and `noir` like short, dry ones, and `calm` likes
soft, airy ones.

| Role (in audio.html) | Where the film uses it | Search for | Bencho names to try |
|---|---|---|---|
| `click` | every press in a take | soft click, tap | Tap, Snick, Keycap, Pat, Check |
| `whoosh` | every scene wipe | swoosh, transition | Swoop, Swipe, Gust, Glide, Sweep |
| `sweep` | the highlighter drawing on hook / end card | quick swipe | Whisk, Skim, Swipe |
| `pop` | hook words, end-card sprites | pop, bubble | Plop, Bop, Pip, Plink |
| `tick` | staggered entrances (`ticks` cue), quiet captions | tick, notch | Tick, Notch, Detent, Tink |
| `boing` | squash/bounce moments, the logo landing | bounce | Boing, Bump |
| `run` | spins, shuffles, anything rising | rising, sparkle | Ascend, Climb, Twinkle, Glitter |
| `ding` | the end card, success moments | chime, success | Chime, Bell, Landed, Peal |

Six to eight sounds is plenty. Skip roles the film doesn't use.

## Route 2: free sounds, by hand (no Pro)

The 30 free sounds can be played on bencho.dev/sounds, and their Code pane gives the player code
under MIT. If the user wants Bencho sounds without Pro, ask them to paste the Code-pane code for the
sounds they like; then adapt it as below and keep the MIT notice at the top of `sfx/sfx.js`.

## Adapting a sound: `sfx/sfx.js`

`audio.html` loads `sfx/sfx.js` if it exists. Each role it defines on `window.SFX` replaces the
built-in synth everywhere that role is used. A role is a function that schedules the sound into
the score's `OfflineAudioContext`:

```js
// sfx/sfx.js: sounds for this film. Bencho Pro sounds, licensed to <account holder>; not for redistribution.
window.SFX = {
  // (ctx, out, t, ...args): build the nodes on ctx, start them at time t (seconds), connect to out.
  click: (ctx, out, t) => {
    const g = ctx.createGain(); g.gain.value = 0.8; g.connect(out) // per-role level
    // ...the Bencho player's synthesis, with ctx in place of `new AudioContext()`,
    //    every `ctx.currentTime` replaced by `t`, and the final `.connect(ctx.destination)`
    //    replaced by `.connect(g)`.
  },
}
```

To adapt a Bencho player:
1. Find its synthesis: the oscillators, noise buffers, filters, gains and envelope ramps.
2. Don't create a context; use the `ctx` argument. Remove any `resume()`, user-gesture or
   play-once guards.
3. Offset every scheduled time by `t` (`ctx.currentTime + x` becomes `t + x`).
4. Connect the output to a per-role gain node, and connect that node to `out`, not to `ctx.destination`.
5. Create fresh nodes on every call. The same role fires many times per film (every click, every wipe).
6. Extra args are the built-in's (pitch, peak, notes) and can be ignored. For `run`, a single
   rising sound is fine.

Levels: start at the built-in's peaks (`click` ≈0.3, `whoosh` ≈0.28, `tick` ≈0.05, `pop` ≈0.2,
`ding` ≈0.14) relative to a music bed at 0.5, then adjust by ear. The score is normalised to −1 dBFS
afterwards, so judge the balance, not the loudness.

## Check

`node render.mjs` prints `sfx: project sounds for click, whoosh, …`, and `score error (check
sfx/sfx.js)` if an adapted sound throws. For a fast listen without re-rendering frames, open
`audio.html`, run `build()` in its console, and play the returned WAV. Listen once: clicks land on
the ripple, whooshes on the wipes, and nothing pokes out above the music.
