# Stage 1 Intake Interview Guide

Ask these concise questions in one friendly turn before generating any images.
Never invent personal traits, outfits, or story beats the user did not confirm.

## Essential Questions

1. **Photos & Recognizable Traits**
   - Ask for 1–3 clear front-facing or half-body photos of the people (and pets,
     if included).
   - Ask: *"Are there signature traits you definitely want preserved—such as big
     bright eyes, specific glasses shape, hairstyle, dimples, favorite hat, or a
     pet?"*

2. **Relationship, Occasion & Tone**
   - Who are the protagonists? (Couple, spouse, family, best friends, parent &
     child)
   - What is the video for? (Anniversary, birthday, gratitude & encouragement,
     travel memory, daily keepsake)
   - Emotional arc: sweet & lighthearted throughout, or a touching turning point
     (e.g., overcoming hardship together)?

3. **Scene Plan (Recommended: 3–5 Scenes, 20–35s Total)**
   - Ask for each scene's **place + outfit + key action/prop**.
   - Helpful starter arc if the user is unsure:
     - *Scene 1*: How we met (signature city landmark + entering from both sides
       to meet in the center)
     - *Scene 2*: Starting daily life together (cozy season/home + pet)
     - *Scene 3*: Working hard side-by-side (city skyline + funny energetic
       hustle + high-five)
     - *Scene 4*: Traveling together (spinning Earth globe + tiny airplane with
       couple heads waving + 4–6 short English landmark pop-ups)
     - *Scene 5*: Warm finale (rain under a yellow umbrella → clouds clearing to
       sunshine, rainbow, and blooming flowers)

4. **Video Generation Mode (2 Clear Options)**
   Present both paths honestly so the user knows the cost vs. motion trade-off
   upfront:
   - **Option 1 — AI Video Generation *(Best Quality, Paid / Video Credits)***:
     Uses a real AI video model (e.g., Kling AI MCP or web tools like Kling Web,
     Jimeng, Vidu, Runway). Produces natural 3D pop-up unfolding, fluid
     character animation, and native light music.
   - **Option 2 — Local Code-Generated Video *(Free, No External Video Tool)***:
     Renders 100% locally from AI-generated 3D pop-up card stills & layered
     multi-pose cutout stickers (`render_cutout_scene.swift` + 3D page-flip
     stitching). Zero video cost, playful 2.5D stop-motion animation (simpler
     than AI video).

5. **Audio, Subtitles & Transitions**
   - **Aspect Ratio**: Default `16:9` landscape (classic pop-up book stage).
   - **Music**: Keep each scene's lyric-free light instrumental music with
     smooth crossfades *(recommended for Option 1)*, supply a custom BGM file
     *(recommended for Option 2)*, or export silent.
   - **Subtitles**: Keep AI video clean & text-free and add subtitles in post
     *(except short handwritten English place names on a spinning globe scene)*.
   - **Transitions**: Unified 3D horizontal-hinge pop-up book page flip
     *(recommended)* or clean direct cuts.
