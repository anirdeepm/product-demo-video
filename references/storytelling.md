# Story, pacing, captions, camera

Everything here came from real reviews of real demo films: what made people keep watching,
and what a frame-by-frame critique flagged as unreadable, slow, or off-brand.

## Contents
1. Shape of the film
2. Choosing what to show
3. Pacing rules
4. Captions
5. Camera
6. Cursor and clicks
7. Transitions
8. Hook and end card
9. Brand fidelity
10. Colour and pace are separate dials

## 1. Shape of the film

20–30 s for X / LinkedIn autoplay. Past ~32 s, cut a scene rather than speed everything up.

| Beat | Length | What it does |
|---|---|---|
| Hook | 2–2.5 s | One bold line (≤6 words) with one highlighted word, on the brand's darkest ground (or paper for a quiet brand; see §10). Brand illustrations bob in. Text on screen within 0.2 s. |
| 3–5 product scenes | 3–6 s each | One journey or effect each. Real footage in the framed window on a brand gradient. One or two captions each. |
| End card | 3–4 s | Logo lands, tagline with one highlighted word, a small line (URL, "live now", or "Built with …"). Illustrations orbit in. |

The film follows a story spine. "Same dreams. Now they move." → show the moves → "Motion with
meaning." works because the hook asks a question the scenes answer and the end card names it.

## 2. Choosing what to show

- Make a list of every journey/effect, then rank by: how visual it is, how different it is from
  competitors, and how fast it reads. Lead with the most surprising one; keep the
  differentiating moment for the middle and give it the most time.
- One idea per scene. If a scene needs two captions to explain, it's probably two scenes or one
  idea too many.
- Show cause and effect in one frame at least once: the click and the result together (a wide-ish
  shot at ~1.25×), then push in.
- Use the product's real copy and states. Never invent UI labels, statuses or tickers the product
  doesn't have — reviewers spot them, and they misrepresent the product.
- Seed realistic, plentiful data: enough rows to scroll, varied content, real-sounding text. No
  lorem ipsum, no "Test 1". Several takes may need different seed states.

## 3. Pacing rules

- The product is on screen by ~2.5 s and the first real interaction lands by ~7 s at the latest.
  Three title cards in a row before any product is the classic drop-off.
- The user's own feedback on an earlier film: "slow it a tad down, emphasise the key interaction
  more." Snappy means no dead air between beats, not rushed motion. Keep take speed 1.0–1.25×;
  past ~1.3× the UI's own animation looks wrong.
- Let each payoff land: hold ≥0.8–1.2 s on a result before moving the camera or cutting.
- Every scene ends on the result settling, not mid-motion, before the wipe.
- Don't let the final interaction in a take run into a half-finished state (e.g. a page mid-entrance
  under the last wipe) — trim the take or cut sooner.

## 4. Captions

**Quiet by default.** The user does not want loud captions: no black/dark pill, no big shadowed
slab, no bouncing mascot, no pop sound per caption. Captions should be readable and then get out
of the way. The template does this:

- They sit in the gradient band *under* the product window (centre y ≈ 1008 of 1080), so they never
  cover the UI. (A bottom-centre caption over the UI covered axis labels, rows and values in every
  review.)
- A soft frosted-light chip (white ~72% + backdrop blur, hairline edge, faint shadow), dark ink text
  at weight 500, ~40 px. `style: 'plain'` drops the chip when the background is calm.
- The key word gets a thin underline in the product's accent that draws in, not a highlighter block.
- In: 0.32 s fade + 12 px rise + blur clearing. Out: 0.22 s fade. No springs, no scale.

Writing:
- ≤6 words. One `<mk>` word: the verb or the payoff ("Titles <mk>rise</mk> into place.").
- Describe what the viewer is seeing, in plain words. Not feature names ("explore any range") —
  outcomes ("Any day, against the S&P").
- Consistent punctuation across all captions (all end with a full stop, or none do). Curly quotes
  and apostrophes (’) to match the product.
- The product's name is spelled the way the product spells it.

Timing:
- Hold ≥2.2 s for ≤4 words, ≥2.8 s for 5–6 words, at full opacity.
- Start ≥0.4 s after a wipe; end ≥0.1 s before the next wipe. Leave 0.2 s between captions.
- `lint()` (printed by stills.mjs and render.mjs) checks all of the above.

## 5. Camera

Keys are `[takeSec, scale, focusX, focusY]`, eased in-out, clamped to the window's edges.

**Cropping (user feedback: "the cropping is quite improper").** Every crop is a frame around a
whole subject, never an arbitrary window:
- Measure, don't guess: in the take, `await a.frame('subject', sel1, sel2, …)` records the union box
  of everything the viewer must see: the control pressed, the readout, *and* where the result lands.
  Fit to it: `TL.frameOn(spot)` → `[zoom, fx, fy]` for the camera, or a tile `spot` in a custom
  compositor (contain-fit + 5–8% pad).
- No frame edge may cut through text, a row of controls, a component's outline or the moving payoff.
  If the tile/zoom can't hold the subject, widen the subject to the next whole component (the whole
  deck, not half of it) or change the tile's shape: portrait for vertical motion, wide for rows.
- Match the tile's aspect to the subject's; don't let a wide tile pad a tall subject with half-cut UI.
- A subject must sit fully inside the capture frame. If zooming the app for a detail take, solve the
  transform origin so the subject is centred and inside 0–1 with a margin; recapture if it isn't.
- Check on the stills sheet at full size: any edge touching text is a fail.

- UI at 1× is unreadable on a phone. Push in to 1.3–1.7× for anything the viewer must read.
- Go wide (1×) at most once or twice in the film: for a layout reveal or a cause-and-effect beat.
  Don't oscillate in and out — 9 camera moves in 13 s read as nervous.
- One move per beat. Pan at a constant zoom between two points of interest rather than out-and-in.
- Arrive *before* the action: the camera should settle ~0.4–0.6 s before the click, then hold.
  `aim(take, sec)` in timeline.js returns the cursor's position at a moment, for focus keys.
- Don't crop the subject: keep the whole highlighted row/number in frame, including its label.
- Capture at deviceScaleFactor 2 for zooms up to ~1.7×; past that, capture at 3 or the UI text goes
  soft next to the crisp captions (lint warns).
- A page-load scene: start pushed in on the headline (~1.4× at the top-left where the greeting is),
  then pull back to 1× as the rest of the page deals in. Hide the cursor (`noCursor: true`).

## 6. Cursor and clicks

- The screencast has no OS cursor; the compositor draws an SVG cursor from the take's cursor log,
  counter-scaled so it stays the same size whatever the zoom, plus a ripple in the brand marker
  colour on each press.
- Aim clicks at an icon, chevron or the edge of a control (`a.to(target, ms, dx, dy)` with dx ≈ 0.2
  or 0.85), so the cursor doesn't sit on the words being clicked.
- Glide with an ease-in-out over 300–650 ms; wait 120–250 ms before pressing so the eye catches up.
- Match the cursor to the brand (fill/stroke in brand.js); don't make it a glossy third logo.

## 7. Transitions

- Brand-coloured circular wipes (three concentric rings in brand colours, 60 ms apart, 0.36 s each)
  between scenes, opening from near where the next action happens (`wipeFrom`).
- Avoid crossfades between UI scenes: they double-expose text on text and muddy the colours.
- The incoming product window rises in on a spring under the wipe; the background drifts slowly.

## 8. Hook and end card

- Hook: words spring up one by one (~0.18 s apart), the highlighter sweeps under the key word, a
  short muted sub-line follows. Exit with a blur dissolve, or for brands about memory, echoes or
  colour, `hookExit: 'ghost'` (the headline splits into brand-coloured echoes).
- If the product has a number or result that is the story ("−$9,674 today"), lead with that.
- End card: logo (the real asset) springs and wipes in, tagline with one highlight, a small line.
  For a launch, the small line is a call to action ("Live now · product.com"). For a build log or
  challenge post, "Built with …" works.
- End card is the brand mark alone at the last frame — no extra glyphs stacked on the wordmark.

## 9. Brand fidelity

- Pull every value from the product's source: colours, fonts and weights, radii, shadows, accent.
  Don't approximate a brand element in the film — reviewers compare it to the real UI frame by frame.
- Use the product's own illustrations/mascots for personality (hook, end card, optional caption
  sprite). Don't draw new ones in a different style.
- Gradient backgrounds come from the brand's own gradient. Add grain to stop banding in the encode.
- Neutral blacks and paper colours match the app's, not a generic #000 / navy.
- Only use weights the product uses. Light (300) text on gradients fails contrast.

## 10. Colour and pace are separate dials

From a side-by-side review of two cuts of the same film (Chessplain, Dec 2026). The user's verdict:
the **intense cut had the better colour**, and the **calm cut had the better pacing**. Treat them as
independent choices. A request for "more intense / dramatic" changes colour, type and sound. It does
not change the edit.

**Colour (what the intense cut got right)**
- Put the hook on the brand's darkest ground (a night/ink background from the brand kit) with light
  type (`ink: paper`) and the accent as the highlighter. Lime on near-black pops far harder than on cream.
- Use a colour script, not a cycle: dark grounds (night → the brand's deep gradient) build through
  the middle. Then one **bright brand flash** (e.g. the lime gradient) marks the reward beat, and the
  end card returns to paper as the release. Light → dark → bright → paper reads as a story arc.
- Echo/ghost hook exits glow on dark (`screen` blend) and look flat on paper (`multiply`).
- Wipes in deep brand colours plus one accent ring. Avoid pastel-on-pastel.
- The product window stays true-colour. Never grade or tint the UI to "match" a dark film.

**Pace (what the calm cut got right)**
- About 120–126 BPM, with scenes of 3.3–6 s and the differentiator the longest (~5.5–6 s), total ~23 s.
  Cuts on the beat, but not on every beat.
- Keep the differentiator **one continuous shot**. Splitting it into two hard-cut shots for drama
  breaks the cause → effect the viewer needs, and reads as rushed. To tighten a long payoff, use a
  time remap (`remap`: fast through still holds, ≤1.15× through motion) instead of a cut.
- Push-ins ease over ~0.6 s and arrive before the moment. Fast 0.3 s "punches" on every scene read as
  nervous. Use at most one punch in the film, on the single most dramatic payoff.
- Hard, very short wipes (≤0.15 s) only between beats of the same idea. Between ideas, use ~0.26–0.36 s.
- Intensity on a calm edit comes from: a darker key or mode, a deeper sub, kick/hat density (which can
  lift only on the differentiator), lower-pitched impact cues, and the colour script above.
