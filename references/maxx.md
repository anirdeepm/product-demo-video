# Maxx mode

Maxx makes the film curated and art-directed: grounded in real launch films, every choice made on
purpose, and unmistakably this product's. It runs the normal workflow with these additions. Spend
tokens on judgement (references, direction, review), not on re-reading engine code or re-rendering.

Read once: this file, `direction.md`, `storytelling.md`. Read `compositor.md` and `capture.md` only
when you hand-tune those parts.

## M1. Curate references (after the scan, before the storyboard)
**Launchscene** is a library of ~8k tech launch films, cut into scenes and annotated. Each scene has
a role (hook, feature_reveal, demo, cta, outro), a technique (kinetic_type, ui_zoom, cursor_demo,
masking, split_screen, 3d_mockup, light_sweep…), its pace (cuts/min) and its BPM.

**With the Launchscene MCP** (tool names containing `launchscene`):
1. `search_videos`: 2–3 launches in the category or with the same personality. Check `get_brand` for direct competitors.
2. `search_scenes`: one plain-language query per planned beat.
3. `reference_brief`: on the best one or two only.
4. `find_similar_soundtrack`: on the strongest one, for tempo and energy.

**Without it:** say in one line that connecting it (`https://launchscene.app/api/mcp` as a custom
connector, free account) gives better references, then fetch:
- `launchscene.app/search?q=<beat>`
- `/scenes?role=hook|feature_reveal|demo|cta`
- `/explore?tech=<technique>`
- `/brands/<competitor>`
- `/v/<slug>` for the style breakdown (pace, BPM, palette)

**Curate; don't collect.**
- Shortlist from the text annotations first, then look at the key frames of only the final 3–4
  (images cost the most).
- Choose references that contrast with each other: one for structure, one for motion and one for sound.
  Don't pick three of the same kind.
- Take structure and technique only, never footage, music, copy or brand assets.
- Numbers marked "only annotated by AI" are estimates; sanity-check them.

## M2. Art direction → `DIRECTION.md` (one page, replaces separate storyboard/reference docs)
1. **Personality**: three words, plus what it must NOT feel like. Cite which reference proves the point.
2. **References**: a table of link · role · technique · what we take · what we don't.
3. **Visual language**:
   - Framing per scene (`window` for clarity, `tilt` for a hero reveal, `bleed` for immersion when no
     key UI sits in the bottom 12%).
   - A colour script: which brand background behind which scene, building to the differentiator.
     Default arc: dark brand ground for the hook (light type) → deep grounds through the middle → one
     bright brand flash on the reward beat → paper end card (storytelling.md §10). Use the brand kit's
     own backgrounds as `ground` on hook/end cards, not only behind clips.
   - The type of the hook (`style`, alignment, size).
4. **Camera language**: how this film moves. For example, "slow deliberate pushes, one pan to the payoff,
   wide only for the layout reveal". Every scene's camera must follow it.
5. **Rhythm** (set it independently of colour; §10): scene lengths from the references' pace (cuts/min → s/scene), within storytelling.md
   limits. Include one deliberate change of rhythm: a held beat before the differentiator, or a harder,
   faster wipe (`wipeD`) into it.
6. **Sound**:
   - Archetype plus overrides from the references (`music.bpmFixed` ±8 of the reference, `mode`,
     `kick`/`hat` density).
   - A signature cue on the differentiator, and a cue on every product moment.
7. **Hook options**: two hooks and two scene orders. Pick one of each and give a one-line reason.

## M3. Build from the first draft, then hand-tune
- Write `storyboard.json` with `"mode": "maxx"`, which captures at dpr 3. Give the differentiator a spare
  alternative take (a second scene id you can swap in).
- `init.mjs` gives a working first draft. Then hand-tune `timeline.js` to the camera language and
  rhythm: camera keys per beat, `off`/`speed`/`len`, per-scene `wipe`/`wipeD`/`bgMotion`/`frame`,
  caption timing to marks, and `CUES` for every product moment in the score's key.
- Use the product's own illustrations as `BRAND.sprites` (the scan lists candidates), placed on the hook and end card.
- Custom touches are welcome when the brand calls for them: a brand-shaped wipe, the product's own
  easing, a mascot reaction. Write them as pure functions of `t` in demo.html, and grep for the
  section you need rather than reading the whole file.

## M4. Review like a director
- **Pass 1**: the `stills.mjs stills` full sheet. Run the whole `review-checklist.md`.
- **Pass 2**: per scene (`--scene <id> --n 6`), placed side by side against that beat's reference frame.
  Ask four questions, and fix whatever reads weaker:
  - Does the payoff land as clearly?
  - Is the camera as decisive?
  - Is the type as confident?
  - Does the cut hit the beat?
- **Stop** when both passes are clean. Don't loop. If the Launchscene `launchscene-check-render` /
  `launchscene-timing-check` skills are installed, run them on the MP4.

## M5. Hand-over extras
Give `DIRECTION.md` (personality → references → choices) and, for social, which beats to reframe for 9:16.
