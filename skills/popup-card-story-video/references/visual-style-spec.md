# Visual & Motion Style Specification (Anti-Drift Anchor)

This Skill bundles **real visual & video style references** inside `resources/`.
**Text adjectives alone ("cute minimalist pop-up card") are NOT enough** — without
visually grounding every generation against these files, AI agents drift into
full-bleed travel posters, detailed painterly scenery, or 2D Ken Burns pan/zoom
slideshows.

---

## 1. Bundled Reference Asset Map (`resources/`)

Always read/inspect these files before generating, and pass the relevant `.jpg`
as a **STYLE & LAYOUT ONLY** reference image whenever your image tool accepts
reference images (**never** copy the example people's identity — always replace
the people, hair, glasses, outfits, pets, and landmarks with the user's own):

| File | Role | When to Inspect & Attach |
| :--- | :--- | :--- |
| [../resources/ref_01_characters.jpg](../resources/ref_01_characters.jpg) | **Character Sticker Sheet Style Anchor** — flat 2D dot-eye / big-eye chibi proportions, uniform bold dark-brown outlines, flat matte fills, thick white die-cut paper sticker border on warm cream paper | **Stage 0 & Stage 2**: Inspect + attach as **Style Reference** alongside the user's real photos |
| [../resources/ref_02_scene_stage.jpg](../resources/ref_02_scene_stage.jpg) | **Canonical 3D Pop-Up Card Stage & ~35% Scale Master** — ~90% opened 3D card on a clean warm light-wood desk, crisp horizontal center crease, sparse airy pastel sky, 3–5 flat geometric landmarks, miniature ~35% characters standing below rooftops | **Stage 0 & Stage 3 (Scene 1)**: Inspect + attach as **Stage/Style/Scale Reference** alongside the user's approved Character Sheet |
| [../resources/ref_03_globe_travel.jpg](../resources/ref_03_globe_travel.jpg) | **Multi-Destination Travel Globe Anchor** — huge curved pastel half-Earth cutout spanning the card base, 5–6 minimalist white-bordered landmarks along the rim, tiny waving couple heads in a paper airplane, single short handwritten English stop label | **Stage 3 (Travel Globe scene)**, if the story includes a multi-stop travel montage |
| [../resources/ref_04_turning_start.jpg](../resources/ref_04_turning_start.jpg) & [../resources/ref_05_turning_end.jpg](../resources/ref_05_turning_end.jpg) | **Paired Turning-Point Keyframes Anchor** — identical stage/bench/trees/outfits/scale; Start = grey rainy sky + yellow umbrella + downcast frown + closed bud; End = bright sky + 6-color paper rainbow + floating heart + blooming flowers + joyful raised arms | **Stage 3 (Turning-Point scene)**, when a scene transitions from hardship to joy |
| [../resources/ref_06_cover_16x9.jpg](../resources/ref_06_cover_16x9.jpg) | **Modern Graphic Big-Headshot Cover Anchor** — bright warm cream `#FFFBF5`, flat organic pastel blobs + pink scalloped cloud-flower, minimalist line-art doodles, bold rounded deep-purple title on left, large white-bordered sticker portrait on right | **Stage 6 (Covers)** — inspect + attach as **Layout/Style Reference** alongside the user's approved Character Sheet |
| [../resources/ref_demo_video.mp4](../resources/ref_demo_video.mp4) | **Canonical Motion, 3D Page-Flip & Audio Demo (12.2s)** — shows Scene 1 pop-up card opening + moving cutout vehicles + hopping characters → **3D horizontal-hinge page flip** → Scene 2 snowy pop-up card with falling snow & running puppy + smooth lyric-free light music | **Stage 0, Stage 4 & Stage 5**: Inspect before writing video prompts or stitching clips |

---

## 2. Exact Visual DNA (Must Match 100%)

### A. Physical Stage & Camera Geometry
- **Object**: One large, physical **opened 90° 3D paper pop-up greeting card / storybook** sitting on a **plain, clean warm light-wood tabletop** (`resources/ref_02_scene_stage.jpg`).
- **Framing**: Fixed, slightly elevated straight-on front view. The opened card fills **~88%–92%** of the 16:9 frame, leaving only a thin clean border of warm wood grain around the left, right, top-back, and front edge.
- **Center Fold**: A clearly visible crisp horizontal center crease sits ~55%–60% down from the top, separating the **upright pastel cardstock back panel** from the **flat warm-cream (or snowy-white) cardstock bottom floor**.
- **Zero Desk Clutter**: **NO** desk lamps, coffee mugs, pens, hands, notebooks, or room backgrounds outside the card.

### B. Ultra-Simple Flat Paper-Cutout Art Style
- **Sparse & Airy Composition**: At least **50%–60%** of the upright back card panel must remain calm open pastel sky with only 2–3 tiny puffy white clouds (and an optional tiny dashed-ray sun or simple paper snowflakes). Never crowd the sky or horizon.
- **Minimal Geometric Props**: Use **only 3–5 ultra-simple flat 2D geometric paper cutouts** along the center fold (e.g., 1 taller central landmark + 2–4 simple triangular-roof pastel houses or flat geometric pine trees).
- **Flat Matte Fills Only**: Every building, tree, prop, and character uses **solid flat unshaded matte pastel colors** with **bold, even dark-brown ink outlines** (`#3B281E`-ish) and a **crisp uniform thick white die-cut paper sticker border** around its silhouette.
- **Subtle Physical Shadows**: Soft, faint cast shadows on the cardstock floor directly beneath standing cutouts and along the center fold to sell the handmade 3D paper-craft feel — **no** dramatic cinematic lighting, **no** painterly brush textures, **no** glossy gradients, **no** 3D CGI rendering.

### C. Character Proportions & Scale Lock
- **Chibi Standee Design** (`resources/ref_01_characters.jpg`): ~2.5-head proportions, rounded simplified mitten hands (no detailed five fingers), simple dark legs and tiny shoes.
- **Minimalist Faces**: Tiny vertical oval black dot eyes (or slightly larger round dark cute eyes with a single tiny white highlight dot if a person specifically has signature big eyes), **no detailed nose or complex eyebrows**, flat rosy pink oval blush cheeks, simple single-line U-smile.
- **Miniature ~35% Height Lock**: In **every** scene still, each standing character occupies **only ~30%–38% of the total 16:9 frame height**, standing on the lower card floor with their heads **strictly below** the rooftops of the back-row buildings behind them and generous open card floor around them.

### D. True AI Video Motion & Transitions (`resources/ref_demo_video.mp4`)
- **Stationary Tabletop, Living Cutouts**: The camera stays nearly still (fixed or ultra-subtle gentle drift) while the **paper-cutout characters and props genuinely animate** via an AI video model — characters hop/walk across the card floor, wave, hug, or play with a pet; cars drive past; snow/rain falls; a half-Earth globe rotates smoothly; a raincloud parts into a popping rainbow and blooming flowers.
- **3D Horizontal-Hinge Page Flips**: Scenes transition using a tactile **3D pop-up book page flip** along the center horizontal crease (`scripts/stitch_popup_book.swift` on macOS or `scripts/stitch_ffmpeg.py` cross-platform), with each scene's cheerful lyric-free light instrumental audio crossfading smoothly across the flip.

---

## 3. HARD PROHIBITIONS (Anti-Drift Red Lines)

Never produce any of the following failure modes — if a draft exhibits ANY of
them, **discard and regenerate immediately**:

1. **FORBIDDEN — Silent Code Downgrades or Cheap Ken Burns Slideshows**:
   - **NEVER** draw characters or pop-up scenes with SVG, HTML/Canvas, or Python
     code when an AI image generator is missing — hand off the filled prompt +
     `resources/ref_*.jpg` to the user to generate in an AI image tool.
   - **NEVER** silently replace AI video generation with a horizontal-pan 2D Ken
     Burns slideshow (`ffmpeg zoompan` pan, Python/PIL/MoviePy pan, or HTML/CSS
     pan) pretending to be AI animation.
   - Always let the user explicitly choose between **Option 1 (AI Video
     Generation — paid/credits, best quality)** and **Option 2 (Local
     Code-Generated Video — free, polished 2.5D layered multi-pose cutout
     stop-motion via `render_cutout_scene.swift` + 3D page-flip stitching)**!
2. **FORBIDDEN — Full-Bleed Travel Posters or Detailed Painterly Art**:
   - **NEVER** draw a full-bleed 2D landscape filling the whole 16:9 frame without an opened 3D cardstock pop-up card on a wooden tabletop.
   - **NEVER** draw hyper-detailed mountains, realistic foliage, watercolor/oil textures, anime shading, atmospheric fog, or busy tourist-poster scenery.
3. **FORBIDDEN — UI Overlays, Route Timelines, or Map Progress Bars**:
   - **NEVER** draw or composite bottom progress bars, route timelines (`City A -> City B`), arrow trackers, map pins, or floating Chinese caption boxes onto the video.
   - The **only** permitted in-scene text is a single short white-bordered handwritten English stop label (e.g., `Bali`, `Banff`) inside a spinning Earth globe scene when requested.
4. **FORBIDDEN — Oversized Characters or Cluttered Desks**:
   - **NEVER** let characters grow taller than ~40% of frame height or cover the background landmarks.
   - **NEVER** add desk lamps, coffee cups, pencils, or hands around the card.

---

## 4. Mandatory 6-Point Pre-Flight Self-Check

Before showing ANY generated still or final video to the user, visually inspect
the output side-by-side against `resources/ref_02_scene_stage.jpg` and
`resources/ref_demo_video.mp4` and verify **all 6 answers are YES**:

1. **Opened 3D Card on Wood Desk?** Is there clearly a physical 90°-opened cardstock pop-up card (~90% of frame) resting on a clean plain light-wood tabletop with zero desk props?
2. **Ultra-Simple Flat Cutouts?** Are all landmarks and characters flat unshaded matte pastel cutouts with bold dark-brown outlines, crisp white sticker borders, and 50%+ open airy sky (NOT a detailed painting)?
3. **~35% Miniature Scale?** Are the standing characters ~35% of frame height with heads below the back-row building roofs?
4. **User's Own Identity?** Do the characters' hair, glasses, eyes, outfits, and pets match the **user's** uploaded photos (NOT the example couple from `resources/ref_01_characters.jpg`)?
5. **Clean Frame?** Are there ZERO unwanted subtitles, ZERO UI progress bars/timelines, and ZERO watermarks?
6. **Authorized Motion Mode (for Video)?** Either genuine AI-animated living cutouts (Option 1) OR the explicitly user-chosen Option 2 local code-generated 2.5D layered cutout stop-motion / 3D flipbook (`render_cutout_scene.swift` / `--still` on approved 3D pop-up stills, NO horizontal pan), joined by 3D page-flip transitions?
