# Tested Prompt Templates

Always adapt placeholders (`{{...}}`) to the user's confirmed photos, traits,
outfits, and landmarks. **Always attach the specified bundled `resources/ref_*.jpg`
file as a STYLE/LAYOUT ONLY reference** so the model never drifts into detailed
travel posters, painterly scenery, or anime shading.

---

## 1. Character Sticker Reference Sheet (Stage 2)

**Required References to Attach:**
1. `resources/ref_01_characters.jpg` — **STYLE ONLY** (line weight, dot-eye
   simplicity, flat matte fills, ~2.5-head chibi proportions, thick white
   die-cut sticker border). **Do NOT copy these example people's identity.**
2. **User's Uploaded Photos** — **IDENTITY** (real hair, glasses, facial traits,
   outfits, and pets).

```text
Create a 16:9 minimalist flat 2D hand-drawn paper-cutout character illustration
matching the EXACT flat doodle style, line thickness, dot-eye simplicity, and
white die-cut paper sticker border of the attached style reference
(ref_01_characters.jpg), depicting ONLY the real people from the user's photos
standing full-body side by side facing forward on a plain warm cream paper
background.

CRITICAL STYLE RULES:
- Ultra-simple, naive-cute flat 2D children's storybook doodle / pop-up card
  paper-cutout style — NOT anime, NOT semi-realistic, NOT 3D rendered, NO
  painterly textures, NO gradients, NO glossy shading.
- Faces: tiny vertical oval black dot eyes (unless a person has signature big
  eyes: use slightly larger round dark cute eyes with a single tiny white
  sparkle dot), NO detailed eyebrows or nose, flat rosy pink oval cheeks, and a
  simple single-line U-shaped smile.
- Bodies: ~2.5-head chibi proportions, clean bold dark-brown ink outlines, flat
  unshaded matte pastel colors, simple rounded mitten hands (no detailed five
  fingers), simple dark legs and tiny shoes.
- Crisp, uniform thick white die-cut paper sticker border around each figure's
  outer silhouette.

CHARACTERS (from the user's photos ONLY — replace all example people):
- Left ({{Person A}}): {{hair silhouette & color}}, {{eye style / glasses}},
  {{outfit in flat matte colors}}.
- Right ({{Person B}}): {{hair silhouette & color}}, {{eye style / glasses}},
  {{outfit in flat matte colors}}.

Strictly NO text, NO letters, NO numbers, NO watermarks.
```

---

## 2. Scene 1 Pop-Up Card Master Still (Stage 3 — Sets Global Scale)

**Required References to Attach:**
1. `resources/ref_02_scene_stage.jpg` — **STAGE, STYLE & SCALE ONLY** (exact
   90°-opened 3D cardstock pop-up card filling ~90% of 16:9 frame on clean warm
   light-wood desk, sparse airy pastel sky, minimal 3–5 flat geometric cutouts,
   miniature ~35% character height). **Replace ALL landmarks and characters.**
2. **User's Approved Character Sheet (Stage 2)** — **IDENTITY**.

```text
Create a clean, native 16:9 landscape illustration of a LARGE physical opened 3D
minimalist pop-up greeting card matching the EXACT tabletop camera angle, ~90%
opened cardstock framing, crisp horizontal center crease, sparse airy layout,
flat unshaded paper-cutout simplicity, and miniature ~35% character scale of
ref_02_scene_stage.jpg.

PHYSICAL CARD & FRAMING (NON-NEGOTIABLE):
- Slightly elevated straight-on front view of a physical 90°-opened 3D paper
  pop-up card filling ~88%–92% of the 16:9 frame on a clean narrow plain warm
  light-wood tabletop edge.
- NO full-bleed 2D painting, NO desk lamp, NO coffee mug, NO desk props or hands
  outside the card.
- Upright back card panel: calm flat matte pastel sky cardstock with 50%–60%
  open airy space, ONLY 2–3 tiny simple white clouds and an optional tiny
  hand-drawn yellow sun with dashed rays in the upper right.
- Horizontal bottom card panel: wide clean warm cream matte cardstock floor with
  subtle soft shadows beneath the standing paper cutouts.

SPARSE BACKGROUND CUTOUTS (along the center crease — flat matte geometric 2D
paper cutouts with bold dark-brown outlines and crisp thick white die-cut
borders; NO detailed painterly mountains, NO realistic foliage, NO shading):
- Center-back: {{1 main tall simple geometric landmark rising into the sky}}.
- Flanking sides: {{2–4 ultra-simple cute pastel geometric buildings / trees}}.
- Mid-ground movable props: {{1–2 cute flat paper-cutout props like vehicles/pet}}.

FOREGROUND CHARACTERS (CRITICAL ~35% SCALE — MATCH ref_02_scene_stage.jpg):
- Preserve the EXACT minimalist faces, hair, glasses, and eye sizes from the
  user's approved Character Sheet.
- Each character occupies ONLY ~35% of the total image height, standing neatly
  on the lower cream floor with their heads strictly BELOW the rooftops of the
  buildings behind them and wide open space between them.
- Left: {{Person A in Scene 1 outfit}}.
- Right: {{Person B in Scene 1 outfit}}.

100% pure flat matte 2D paper-cutout pop-up card style. Strictly NO text, NO
subtitles, NO UI progress bars, NO route timelines, NO watermarks.
```

---

## 3. Subsequent Scene Stills (Scenes 2–N — Locked to Scene 1 Scale)

**Required References to Attach:**
1. **User's Approved Scene 1 Master** — **PRIMARY STAGE, STYLE & SCALE MASTER**.
2. **User's Approved Character Sheet** — **IDENTITY**.
Never attach an oversized or style-drifted draft.

```text
Create a clean, native 16:9 landscape illustration of Scene {{N}} ({{Scene Title}})
in the EXACT opened 3D minimalist pop-up card stage, flat unshaded paper-cutout
simplicity, and EXACT miniature ~35% character scale of Scene 1.

REFERENCES:
1. Scene 1 Master: replicate the EXACT camera distance, ~90% opened 3D cardstock
   book size, narrow plain warm light-wood edge (NO lamp/mug), crisp horizontal
   center crease, airy 50%+ open pastel sky, sparse 3–5 simple flat geometric
   cutouts, and SMALL ~35% character height (heads strictly below back-row
   roofs!).
2. Character Sheet: preserve all protagonists' faces identically (including eye
   size, hair, and glasses).

SCENE {{N}} CONTENT:
- Back card & weather: {{flat matte pastel sky color, 2–3 simple clouds / paper
  snowflakes / tiny sun}}.
- Back-row geometric cutouts along the fold (ONLY 3–5 simple elements):
  {{iconic simple landmarks, taller than characters}}.
- Foreground characters (~35% height): {{outfits, poses, props, pet if any}}.

100% pure flat matte 2D paper-cutout style with bold dark-brown outlines and
crisp thick white borders. NO detailed painterly scenery, NO gradients, NO text,
NO subtitles, NO UI progress bars, NO watermarks.
```

---

## 4. Spinning Earth Globe Travel Scene Still (Multi-Destination Highlight)

**Required References to Attach:**
1. `resources/ref_03_globe_travel.jpg` — **GLOBE LAYOUT & STYLE ONLY** (huge
   curved half-Earth cutout spanning card base, minimalist landmarks around the
   rim, tiny waving couple heads in a paper airplane, single short handwritten
   English stop label).
2. **User's Approved Scene 1 Master** — **CARD FRAMING**.
3. **User's Approved Character Sheet** — **IDENTITY**.

```text
Create a clean 16:9 minimalist flat 2D opened 3D pop-up greeting card still
matching ref_03_globe_travel.jpg's composition and Scene 1's ~90% card framing
on a clean plain light-wood edge (NO lamp/mug):
- NO standing characters on the bottom cream floor.
- CENTER-BOTTOM: A LARGE curved pastel half-Earth globe paper cutout (flat
  pastel blue ocean, sage-green continents, bold dark-brown outline, crisp thick
  white sticker border) spanning almost the entire width of the card base.
- Along the curved top arc of the Earth globe: {{4–6}} distinct minimalist
  flat white-bordered miniature landmark cutouts, with the first stop slightly
  enlarged at the top center and a single cute white-bordered dark-brown
  handwritten English label `{{Stop 1}}` beside it.
- TOP-CENTER: A tiny cute white-bordered open-top cartoon airplane trailing a
  white dashed curve, with ONLY the protagonists' adorable cartoon heads from
  the user's Character Sheet riding on top (add sunglasses or accessories as
  requested) and cute little raised mitten hands waving cheerfully!
- ONLY the single handwritten word `{{Stop 1}}` — NO bottom progress bar, NO
  route timeline, NO other text, NO watermarks.
```

---

## 5. Dramatic Turning Point — Paired Start & End Keyframes

**Required References to Attach:**
1. `resources/ref_04_turning_start.jpg` (for Start Frame) &
   `resources/ref_05_turning_end.jpg` (for End Frame) — **MOOD & TRANSFORMATION
   LAYOUT ONLY**.
2. **User's Approved Scene 1 Master** — **CARD FRAMING & ~35% SCALE**.
3. **User's Approved Character Sheet** — **IDENTITY**.

Generate TWO 16:9 images sharing the exact same background stage (e.g., simple
park bench + two flat geometric trees + same casual outfits + exact ~35%
character scale on the opened 3D pop-up card):

- **Start Keyframe**: Muted rainy grey-blue matte cardstock sky, flat paper grey
  raincloud with simple paper raindrops, one protagonist looking downcast (`∩`
  frown) while the other smiles warmly and holds a big bright warm-yellow
  umbrella sheltering both of them, plus a closed flower bud on the meadow.
- **End Keyframe**: Identical opened card, bench, trees, outfits, and scale —
  rainclouds and umbrella gone; bright sunny pastel sky, glowing dashed-ray sun,
  a 6-color flat pastel paper rainbow popping up behind the bench, a red paper
  heart floating above them, blooming sunflowers/four-leaf clovers/red flowers
  across the meadow, and both protagonists raising their arms with huge joyful
  smiles.

---

## 6. Real AI Video Motion Prompt Blueprint (Stage 4 — Match `resources/ref_demo_video.mp4`)

Follow motion-first order for `6s` (standard) or `8s` (travel globe) at `720p`.
**Must be run on a real AI video model (Channel A MCP/API or Channel B Web) —
NEVER simulated with 2D Ken Burns pan/zoom!**

```text
16:9横屏，{{6或8}}秒连贯单镜头，极简可爱平涂2D手绘立体贺卡定格微动画风格，严格保持图片1的浅木桌大号立体贺卡构图、白边纸片质感与~35%小巧人物比例。
1. 立体书展开：镜头平稳微俯视浅木色桌面上的大号打开的立体贺卡（绝不做大范围左右横移或PPT平移缩放），立面页与底面页稳定展开，背景纸片地标与云朵/太阳/雪花依次弹起或微动。
2. 环境动态：{{具体可动元素，如纸片车辆错车驶过、钟表指针转动、纸片雪花持续飘落、大地球仪持续逆时针转动}}。
3. 人物互动：{{具体动作，如白边纸片人物从画面左右两侧一蹦一跳跑到中央相遇/击掌、纸片小狗在雪地撒欢玩雪、坐小飞机挥手打招呼、或首尾帧从雨中撑伞拨开乌云过渡到彩虹花开}}。
4. 镜头与红线约束：镜头整体保持平稳微俯视木桌立体书视角，木桌边缘干净无台灯水杯；严格保持极简平涂2D白边纸片风与人物面部特征不变，无多余人物。严格要求纯净无字画面：禁止出现任何字幕、底部进度条、路线时间轴、乱码文字或水印（仅转动地球幕按节拍在对应地标旁显示指定短英文手写地名）。
```

---

## 7. Modern Graphic Video Cover (`16:9`, `4:3`, and `3:4` — Stage 6)

**Required References to Attach:**
1. `resources/ref_06_cover_16x9.jpg` — **LAYOUT & GRAPHIC STYLE ONLY** (cream
   background, pastel organic blobs, pink scalloped cloud-flower, minimalist
   doodles, bold rounded typography + big white-bordered close-up portrait).
2. **User's Approved Character Sheet** — **IDENTITY**.

```text
Create a modern, playful {{16:9 / 4:3 / 3:4}} video cover thumbnail matching
the exact flat graphic layout and charm of ref_06_cover_16x9.jpg, featuring the
protagonists from the user's approved Character Sheet:
- Background: Clean, bright warm cream (`#FFFBF5`) — NO buildings or landmarks.
- Graphic accents: Flat organic pastel blobs (soft yellow, periwinkle-purple,
  coral-pink) peeking from the edges, a big cheerful pastel-pink scalloped
  cloud-flower shape behind the couple, plus minimalist black & yellow
  hand-drawn doodles (botanical flower sprig, small ring, yellow sunburst
  squiggle, tiny pink mini-flower next to the headline).
- Portrait (right half for 16:9 & 4:3; lower half centered for 3:4): Large
  close-up chest-up white-bordered sticker portrait of the EXACT minimalist
  cartoon protagonists from the user's Character Sheet leaning happily
  shoulder-to-shoulder.
- Typography (left half for 16:9 & 4:3; upper half centered for 3:4): Bold
  playful rounded deep-purple headline `{{Headline}}` with a crisp coral/dark
  accented subtitle `{{Subtitle}}` directly underneath.
- Spell ONLY those exact words with 100% accuracy. Strictly NO extra dates, UI
  arrows, or watermarks.
```

---

## 8. Option 2 (Local Code-Generated Video): Layered Stage & `#00FF00` Chroma-Key Cutout Sheets

Only generate these when the user chooses **Option 2 (Local Code-Generated
Video)** and wants multi-pose 2.5D cutout stop-motion via
`scripts/render_cutout_scene.swift`:

### 8A. Empty 3D Pop-Up Card Stage (attach the approved Scene Still)

```text
Use the attached approved Scene {{N}} still as the EXACT reference image.
Recreate this EXACT 16:9 opened 3D minimalist pop-up greeting card on the clean
plain warm light-wood tabletop — keeping the EXACT same framing, horizontal
center crease, sky panel, clouds/sun, and back-row landmarks — EXCEPT COMPLETELY
REMOVE the foreground people, movable vehicles/pets, and their shadows. Leave
the horizontal cream cardstock floor completely clean and blank. Strictly NO
text or watermarks.
```

### 8B. Multi-Pose Character Sticker Sheet on `#00FF00` Chroma Green (attach Approved Scene Still + Character Sheet)

```text
Create a 16:9 cutout sprite sheet on a 100% flat, uniform, solid bright neon
green chroma-key background (#00FF00) with ZERO gradients, ZERO shadows, ZERO
grid lines, and ZERO texture.

Arrange widely-spaced, non-overlapping full-body minimalist paper-cutout
character stickers matching the EXACT faces, hair, glasses, outfits, bold
dark-brown outlines, flat matte colors, and thick crisp uniform WHITE die-cut
sticker borders from the attached references:

- TOP ROW ({{Person A}}): left = standing smiling pose; middle = playful
  hopping/arms-wide pose; right = joyful arms-raised cheering jump pose.
- BOTTOM ROW ({{Person B}}): left = standing smiling pose; middle = playful
  hopping/arms-wide pose; right = joyful arms-raised cheering jump pose.

Strictly NO text, NO numbers, NO shadows on the green background, NO watermarks.
```

### 8C. Optional 2×2 Props Sticker Sheet on `#00FF00` Chroma Green

```text
Create a 16:9 prop sticker sheet on a 100% flat, uniform, solid bright neon
green chroma-key background (#00FF00) with ZERO shadows or grid lines, showing 4
widely-spaced flat paper-cutout items with bold dark-brown outlines and thick
crisp uniform WHITE sticker borders in a 2x2 layout:
- Top-left: {{movable prop 1, e.g. red bus facing left}}
- Top-right: {{movable prop 2, e.g. black cab facing right}}
- Bottom-left: Plump flat red cartoon heart cutout
- Bottom-right: Simple warm-yellow 4-point sparkle star cutout
Strictly NO text, NO shadows, NO watermarks.
```
