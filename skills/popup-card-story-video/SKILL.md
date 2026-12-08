---
name: popup-card-story-video
description: >-
  Guides users from personal photos and short story answers to a complete
  multi-scene minimalist dot-eye 3D pop-up card story video with unified 3D
  page-flip transitions, smooth light-music audio, and matching 16:9 / 4:3 / 3:4
  video covers. Includes bundled visual reference images, a 12s demo video,
  strict anti-drift guardrails, and two clear video generation paths: Option 1
  (AI Video Generation — best quality, paid/credits) or Option 2 (Local
  Code-Generated 2.5D Multi-Pose Cutout Stop-Motion — free, no external video
  tools). Use when a user wants to create a cute handmade pop-up card /
  paper-cutout cartoon memory video from photos (e.g. couples, family, friends,
  anniversaries, travel, gratitude).
---

# Pop-Up Card Story Video Studio

Turn 1–3 personal photos and a short story interview into a cohesive multi-scene
**minimalist flat 2D dot-eye paper-cutout 3D pop-up card video** with unified
3D page-flip transitions, smooth light-music audio, and matching multi-ratio
covers.

> **CRITICAL ANTI-DRIFT MANDATE (READ FIRST)**
> This Skill ships with **real visual & video style anchors** in `resources/`.
> 1. **ALWAYS visually inspect** `resources/ref_01_characters.jpg`,
>    `resources/ref_02_scene_stage.jpg`, and `resources/ref_demo_video.mp4` plus
>    [references/visual-style-spec.md](references/visual-style-spec.md) BEFORE
>    generating anything.
> 2. **ALWAYS attach the bundled `resources/ref_*.jpg` images as STYLE/LAYOUT
>    ONLY reference inputs** when generating the Character Sheet (Stage 2),
>    Scene 1 (Stage 3), and Covers (Stage 6) — while taking the protagonists'
>    faces, hair, glasses, outfits, and pets strictly from the **user's**
>    uploaded photos. **NEVER draw scenes with SVG/HTML/Canvas/Python code**; if
>    no AI image tool is available, hand off the prompt + `resources/ref_*.jpg`
>    to the user to generate in an AI image tool.
> 3. **ALWAYS let the user choose explicitly between the 2 Video Generation
>    Options** (Option 1: AI Video Generation — paid/credits, best quality;
>    Option 2: Local Code-Generated Video — free, 2.5D multi-pose cutout
>    stop-motion + 3D page flips). **NEVER silently substitute a cheap 2D Ken
>    Burns horizontal pan**, full-bleed travel poster, or bottom UI progress bar
>    (`City A -> City B`).

## Signature Aesthetic (Locked to `resources/`)

Always match [references/visual-style-spec.md](references/visual-style-spec.md)
and the bundled reference files:

- **Stage** ([resources/ref_02_scene_stage.jpg](resources/ref_02_scene_stage.jpg)):
  One physical opened 90° 3D handmade pop-up greeting card filling **~88%–92%**
  of a 16:9 frame on a clean, plain warm light-wood tabletop edge, with a crisp
  horizontal center crease. **No desk lamps, mugs, hands, or full-bleed 2D
  landscapes.**
- **Style**: Ultra-simple, naive-cute flat 2D children's storybook doodle /
  paper-cutout illustration — sparse airy pastel sky (50%–60% open space), only
  3–5 simple flat geometric buildings/trees, flat unshaded matte pastel fills,
  bold even dark-brown outlines, and a crisp uniform thick white die-cut sticker
  border around every figure, prop, and landmark. **Never painterly, never
  detailed travel-poster art, never photorealistic or glossy anime.**
- **Characters** ([resources/ref_01_characters.jpg](resources/ref_01_characters.jpg)):
  ~2.5-head chibi standees with minimalist vertical black dot eyes (or slightly
  larger round sparkly dark eyes if the user notes big eyes), flat pink oval
  cheeks, simple single-line U-smiles, mitten-like rounded hands, and instantly
  recognizable hair/glasses/pets from the user's real photos.
- **Scale Lock**: Characters stay miniature (**~35% of frame height**, heads
  strictly below back-row building roofs) across **every** scene.
- **Transitions & Audio** ([resources/ref_demo_video.mp4](resources/ref_demo_video.mp4)):
  Tactile 3D horizontal-hinge pop-up book page flips + cheerful lyric-free light
  instrumental music.

## Workflow (Stage 0 + 6 Production Stages)

Follow these stages in order. Never skip visual inspection or user approval
before spending billable video-generation credits.

### Stage 0 — MANDATORY: Load Visual & Motion Style Anchors

Before generating any prompt or image:
1. Read [references/visual-style-spec.md](references/visual-style-spec.md).
2. Visually inspect (using your file/media viewer tool):
   - [resources/ref_01_characters.jpg](resources/ref_01_characters.jpg) (character cutout style)
   - [resources/ref_02_scene_stage.jpg](resources/ref_02_scene_stage.jpg) (3D opened pop-up card stage & ~35% scale)
   - [resources/ref_demo_video.mp4](resources/ref_demo_video.mp4) (reference motion, 3D page-flip transition & light-music vibe)
3. Keep all Hard Prohibitions from `references/visual-style-spec.md` active
   throughout the session.

### Stage 1 — Story Interview, Photo Intake & Video Path Choice

1. Read [references/interview-guide.md](references/interview-guide.md) and ask
   the user the concise intake questions in one friendly message.
2. Collect:
   - Clear reference photos of the protagonists (and pets, if any).
   - Notable facial/visual traits to preserve (e.g., big eyes, glasses shape,
     hairstyle, beanie, freckles).
   - Relationship, theme/mood, and a 3–5 scene outline (place, outfit, key
     action per scene).
   - **Video Generation Path (2 Clear Options — explain transparently!)**:
     - **Option 1 — AI Video Generation (Recommended for Best Quality)**:
       Uses a real AI video model (e.g. Kling AI MCP/Web, Jimeng, Vidu, Runway).
       May require paid credits (though several web tools also offer daily free
       login credits), and produces the most organic, lively 3D pop-up book
       animation.
     - **Option 2 — Local Code-Generated Video (Free, No External Video Tool)**:
       100% local rendering using AI-generated 3D pop-up stills + chroma-key
       multi-pose white-bordered cutout sheets (`render_cutout_scene.swift`) +
       real 3D page-flip stitching. Free and fast, with playful 2.5D stop-motion
       cutout animation (clearly note that motion is simpler than AI video).
   - Audio & subtitle preferences (default: lyric-free light instrumental music;
     text-free video except short handwritten English labels on travel globes).
3. Propose a concise scene-by-scene storyboard table (`6s` per standard scene,
   `8s` for multi-stop travel scenes) and confirm before drawing.

### Stage 2 — Character Sticker Sheet (AI Image Only — Still First)

1. Read [references/prompt-templates.md](references/prompt-templates.md)
   (Template 1) and [references/quality-guardrails.md](references/quality-guardrails.md).
2. Generate one 16:9 minimalist paper-cutout character reference sheet on a
   plain warm cream backdrop showing all protagonists side by side:
   - **Pass `resources/ref_01_characters.jpg` as STYLE ONLY reference** (line
     weight, dot-eye simplicity, flat matte colors, white die-cut border).
   - **Pass the user's real photos as IDENTITY reference** (hair, glasses,
     facial traits, outfits, pets — NEVER copy the example people's identity!).
   - *No AI image tool available?* NEVER draw characters via SVG/HTML/Python
     code. Hand off Template 1 + `resources/ref_01_characters.jpg` for the user
     to render in an AI image generator.
3. Visually inspect the generated image against `resources/ref_01_characters.jpg`
   and share it inline with the user until approved.

### Stage 3 — Scene 1 Master Anchor & All Scene Stills

1. **Generate Scene 1 first**, attaching:
   - **`resources/ref_02_scene_stage.jpg` as STAGE, STYLE & SCALE ONLY reference**
     (~90% opened 3D card on plain light-wood desk, sparse sky, flat geometric
     cutouts, ~35% miniature character height).
   - **The user's approved Character Sheet** (Stage 2) as character identity.
2. Visually run the **6-Point Pre-Flight Self-Check** in
   [references/visual-style-spec.md](references/visual-style-spec.md) on Scene 1.
3. Once approved, lock Scene 1 as the **Global Scale & Layout Master**.
4. For **Scenes 2–N**, always pass **Scene 1 (Global Scale & Layout Master) +
   the user's approved Character Sheet** as references. Never feed an oversized
   or drifted draft back into image generation, and never use rough pixel
   copy-paste to patch backgrounds.
   - **Multi-destination travel globe scene**: Reference
     [resources/ref_03_globe_travel.jpg](resources/ref_03_globe_travel.jpg)
     (Template 4).
   - **Dramatic emotional / weather turning-point scene**: Reference
     [resources/ref_04_turning_start.jpg](resources/ref_04_turning_start.jpg)
     and [resources/ref_05_turning_end.jpg](resources/ref_05_turning_end.jpg)
     (Template 5) to produce **two matched keyframes** (Start Frame + End Frame)
     with identical scenery, outfits, and scale.
5. Share all approved stills inline and confirm the user's chosen Stage 4 path
   (Option 1 vs. Option 2).

### Stage 4 — Generate Scene Videos (2 Clear User-Chosen Options)

#### Option 1 — AI Video Generation (Best Quality, Paid / Credits)
1. Always default to **720p** (`6s` standard, `8s` travel globe). Keep prompts
   **text-free** unless short handwritten English landmark labels are integrated
   on a spinning travel globe.
2. **If a Video MCP / API is installed (e.g. Kling AI MCP)**:
   - Check available models and remaining credits first.
   - Present the exact tool, model, duration, resolution, aspect ratio,
     reference roles, and billing disclosures; wait for explicit user approval.
   - Use single-reference image-to-video / omni-ref for standard scenes, and
     first+tail keyframe mode (`first_image` + `tail_image`) for paired
     before-and-after turning-point scenes.
   - Download every completed watermark-free `.mp4` locally immediately (hosted
     URLs typically expire within 24 hours).
3. **If no Video MCP is installed or API paid credits are insufficient**:
   - Output for every scene: exact local file paths to the approved still(s), a
     **ready-to-copy motion prompt** (Template 6), and recommended settings
     (`16:9`, `5s–6s` or `8s`, `720p`, Start/End frame slots) so the user can
     render on a video site (e.g. Kling Web, Jimeng, Vidu, Runway) and drop the
     `.mp4` clips back in for Stage 5 stitching.

#### Option 2 — Local Code-Generated Video (Free, Polished 2.5D Cutout Stop-Motion)
Use **only** when the user chooses Option 2. Keep the exact approved 3D pop-up
card art style — NEVER replace it with a travel poster, horizontal Ken Burns
pan, or bottom UI progress bar!

1. **Best Polished Local Mode — Layered Multi-Pose Cutout Stop-Motion** (macOS,
   using [scripts/render_cutout_scene.swift](scripts/render_cutout_scene.swift)):
   - For active character scenes, use Template 8 in
     [references/prompt-templates.md](references/prompt-templates.md) to
     generate:
     - A clean **empty 3D pop-up card stage** (anchored to the approved scene
       still, with foreground characters/vehicles removed),
     - A `#00FF00` chroma-key **multi-pose character sticker sheet** (2 rows:
       Person A top, Person B bottom; standing / hopping / cheering poses),
     - An optional `#00FF00` chroma-key **2×2 props sheet** (2 movable props +
       red heart + yellow sparkle star).
   - Render each scene into a crisp `1280x720` `24fps` clip (with `10fps`
     stop-motion cadence, 3D spring stand-up, multi-pose hopping & cheering,
     soft floor shadows, and popping hearts/stars):

     ```bash
     swift scripts/render_cutout_scene.swift \
       --mode multipose \
       --stage scene1_empty_stage.jpg \
       --poses-sheet scene1_poses_chroma.jpg \
       --props-sheet scene1_props_chroma.jpg \
       --duration 6.0 \
       --output scene1_code.mp4
     ```

   - For **paired before→after turning-point scenes** (e.g. Rain → Rainbow), use
     `--mode dissolve`:

     ```bash
     swift scripts/render_cutout_scene.swift \
       --mode dissolve \
       --stage scene5_rain_start.jpg \
       --end-stage scene5_rainbow_end.jpg \
       --duration 5.8 \
       --output scene5_code.mp4
     ```

2. **Fast / Cross-Platform Local Mode** (Windows/Linux, or scenes without
   separate cutout sheets such as travel globes):
   - Feed the approved full-composition scene still directly into Stage 5 using
     `--still <scene.jpg>:4.0` (gentle centered 3.5% breathing + real 3D page
     flips).

### Stage 5 — Unified Assembly, 3D Page-Flip & Audio Mix

Always visually inspect every source clip before stitching (trim brief off-angle
opening frames if needed, e.g., `0.75s`). Always re-encode into a single uniform
`1280x720` `24fps` H.264 stream so clips from mixed sources never glitch.

- **macOS (Zero-Dependency Native 3D Pop-Up Book Page-Flip — Preferred)**:
  Run [scripts/stitch_popup_book.swift](scripts/stitch_popup_book.swift):

  ```bash
  # Option 1 (AI video clips + original light music)
  swift scripts/stitch_popup_book.swift \
    --output final_popup_story.mp4 \
    --audio-mode original \
    --transition flip \
    --flip-frames 22 \
    --clip scene1.mp4 \
    --clip scene2.mp4:0.75 \
    --clip scene3.mp4 \
    --clip scene4.mp4 \
    --clip scene5.mp4

  # Option 2 (local code-generated clips & stills + BGM)
  swift scripts/stitch_popup_book.swift \
    --output final_popup_story_code.mp4 \
    --audio-mode bgm --bgm light_music.mp3 \
    --transition flip \
    --clip scene1_code.mp4 \
    --still scene2.jpg:4.0 \
    --clip scene5_code.mp4
  ```

- **Windows / Linux / Cross-Platform (`ffmpeg`)**:
  Run [scripts/stitch_ffmpeg.py](scripts/stitch_ffmpeg.py) with `--clip` and/or
  `--still`.

Visually inspect the assembled video (especially every 3D page-flip seam and the
final scene) before delivering to the user.

### Stage 6 — Matching Multi-Ratio Video Covers

1. Visually inspect [resources/ref_06_cover_16x9.jpg](resources/ref_06_cover_16x9.jpg)
   and use Template 7 in [references/prompt-templates.md](references/prompt-templates.md).
2. Pass `resources/ref_06_cover_16x9.jpg` (**Layout & Graphic Style ONLY**) +
   the user's approved Character Sheet (**Identity**).
3. Propose 3–5 concise title options tailored to the user's story. Once
   approved, generate `16:9` and offer `4:3` and `3:4` matching adaptations.
   Inspect every cover letter-by-letter for 100% exact spelling before delivery.
