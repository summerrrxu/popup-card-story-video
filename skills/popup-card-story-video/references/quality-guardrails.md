# Production Quality Guardrails

These rules encode real lessons learned from multi-scene production and
third-party Skill tests to prevent style drift, wasted credits, and broken
renders.

## 0. Anti-Drift Red Lines (Highest Priority)
- **Always visually load `resources/` first**: Before writing any prompt or
  generating any still, visually inspect `resources/ref_01_characters.jpg`,
  `resources/ref_02_scene_stage.jpg`, and `resources/ref_demo_video.mp4`, and
  read `references/visual-style-spec.md`.
- **Always attach bundled style references to image generation**: Pass
  `resources/ref_01_characters.jpg` (Stage 2), `resources/ref_02_scene_stage.jpg`
  (Stage 3 Scene 1), `resources/ref_03_globe_travel.jpg` (globe scene),
  `resources/ref_04_turning_start.jpg` / `resources/ref_05_turning_end.jpg`
  (turning-point keyframes), and `resources/ref_06_cover_16x9.jpg` (Stage 6) as
  **STYLE/LAYOUT ONLY** references alongside the user's own photos/character
  sheet.
- **NEVER draw scenes with SVG/HTML/Canvas/Python code**: If no AI image tool is
  installed, hand off the filled prompt + `resources/ref_*.jpg` path so the user
  can generate real artwork in an AI image tool before proceeding.
- **NEVER silently replace AI video with a 2D Ken Burns slideshow**: Always let
  the user explicitly choose between **Option 1** (AI Video Generation —
  paid/credits, best quality) and **Option 2** (Local Code-Generated Video —
  free, polished 2.5D layered multi-pose cutout stop-motion via
  `scripts/render_cutout_scene.swift` + 3D page flips, never horizontal pans or
  UI progress bars).
- **NEVER generate full-bleed travel posters or detailed painterly art**: Every
  scene MUST show a physical 90°-opened 3D cardstock pop-up card on a clean
  plain warm light-wood desk with sparse flat matte geometric paper cutouts and
  thick white die-cut borders.
- **NEVER add UI progress bars or route timelines**: Never draw or composite
  bottom timelines (`Place A -> Place B`), progress dots, or floating banners
  over the video.

## 1. Visual & Scale Consistency
- **Lock Scene 1 as the Global Scale Master**: Once Scene 1 passes the 6-Point
  Pre-Flight Self-Check (~35% character height, heads strictly below back-row
  roofs, ~90% opened 3D card, clean light-wood edge with no lamp/mug), pass
  **Scene 1 + Character Sheet** to every subsequent scene.
- **Never feed an oversized or drifted draft back into image generation**: It
  anchors the model to the wrong scale or style. Regenerate natively from
  Scene 1 (or `resources/ref_02_scene_stage.jpg`) + Character Sheet.
- **Never use rough rectangular pixel patching** to shrink characters or erase
  backgrounds — always produce clean native artwork.

## 2. Credit & Quota Protection
- **Still first, video second**: Iterate on likeness, eye size, props, and scale
  entirely at the still-image stage before calling any billable video API.
- **Draft at 720p first**: Never spend 1080p credits on an unverified scene
  layout or motion test.
- **Confirm before every billable run**: Show model, duration, resolution,
  aspect ratio, reference roles, and any per-second billing disclosures before
  submitting.
- **Handle API vs. Web credit splits gracefully**: Some video providers (such as
  Kling AI) separate paid/API credits from daily free web login credits. If MCP
  submission returns insufficient credits while the user has web credits, switch
  immediately to Channel B (hand over the local keyframe images + ready-to-paste
  prompt) and resume stitching once they return with the rendered `.mp4`.
- **Download remote outputs immediately**: Provider media URLs often expire in
  24 hours; save watermark-free `.mp4` clips locally as soon as each task finishes.

## 3. Text & Subtitle Rules
- **Do not bake Chinese subtitles into AI video**: AI-rendered Chinese captions
  and paper banners often grow oversized, flicker, or block characters. Generate
  100% text-free video and overlay clean subtitles in post if needed.
- **Short handwritten English labels only when integrated**: Keep globe-stop
  place names short (e.g. `Bali`, `Hawaii`, `Banff`, `Yunnan`, `Hokkaido` rather
  than very long multi-syllable names) and visually inspect spelling on output.
- **Inspect every cover image letter-by-letter** before sharing with the user.

## 4. Video Assembly & Audio Rules
- **Always re-encode during multi-clip concatenation**: Clips from different
  channels (e.g., MCP API vs. web export) can carry incompatible H.264 SPS/PPS
  headers; raw stream-copy splicing causes severe datamoshing/glitches. Always
  decode and re-encode to a uniform `1280x720`, `24fps` H.264 stream.
- **Visually inspect transitions & endings**: Always read back the final stitched
  `.mp4` to verify every 3D page-flip seam and the final scene rendered cleanly.
- **Match audio to user preference**: By default, keep each scene's lyric-free
  instrumental light music frame-synced with soft crossfade bridges across 3D
  page flips so sound effects (claps, globe pops, chimes) stay perfectly aligned
  without dead silence gaps.
