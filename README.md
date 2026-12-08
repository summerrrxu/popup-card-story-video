<div align="center">

<img src="assets/logo.svg" width="76" alt="Pop-Up Card Story Video Logo" />

# 📖 Pop-Up Card Story Video

**Turn 1–3 personal photos and a few story answers into a cute handmade 3D pop-up book memory video — with real 3D page-flips, warm light music, and matching covers.**

**上传 1～3 张照片、聊几句你们的故事，AI 带你一键做出「会翻页、会动的极简豆豆眼 3D 立体书回忆视频」+ 3 套不同比例封面图。**

<p>
  <a href="https://github.com/summerrrxu/popup-card-story-video/releases/tag/v3.0.0">
    <img src="https://img.shields.io/badge/Release-v3.0.0-E87D6A?style=for-the-badge" alt="Release v3.0.0" />
  </a>
  <img src="https://img.shields.io/badge/License-MIT-7FB685?style=for-the-badge" alt="MIT License" />
  <img src="https://img.shields.io/badge/Agents-Antigravity%20%7C%20Claude%20Code%20%7C%20Cursor%20%7C%20Codex-4A6FA5?style=for-the-badge" alt="Universal Agent Skill" />
  <img src="https://img.shields.io/badge/OS-macOS%20%7C%20Windows%20%7C%20Linux-555555?style=for-the-badge" alt="Cross-Platform" />
</p>

<p>
  <a href="https://github.com/summerrrxu/popup-card-story-video/releases/latest"><b>📦 Download Ready-to-Use Zip / 一键下载安装包</b></a>
  &nbsp;·&nbsp;
  <a href="#-3-step-quick-start--3-步极速上手"><b>🚀 Quick Start / 快速上手</b></a>
  &nbsp;·&nbsp;
  <a href="#-installation--全平台安装"><b>⚙️ Install / 安装指南</b></a>
</p>

<br />

<img src="assets/demo_preview.gif" width="84%" alt="3D Pop-Up Card Story Video Demo with 3D Page Flip" />

<sub>
  ✨ Real output preview: London 3D pop-up card → tactile 3D horizontal-hinge page flip → Snowy Shenyang with puppy.<br />
  🎬 <a href="skills/popup-card-story-video/resources/ref_demo_video.mp4">Watch full 12s HD demo with light music / 查看 12 秒高清带配乐原版视频</a>
</sub>

</div>

---

## ✨ What Can You Make? / 适合用来做什么？

No drawing skills, no video editing, no prompt engineering needed — just chat with your AI agent like telling a story to a friend:
不用会画画、不用学剪辑、不用啃提示词——像跟朋友聊天一样传几张照片、回答 4 个小问题，就能送出一份超走心的礼物：

- 💑 **Couples & Anniversaries / 情侣周年 & 婚礼暖场**：从初遇城市、一起打拼、环游世界到风雨后见彩虹，做成你们的专属立体回忆录。
- 🐶 **Pets & Family / 萌宠 & 宝宝成长**：把家里毛孩子或小朋友的可爱瞬间，变成会动的治愈系手工立体手账。
- ✈️ **Travel Highlights / 旅行地球仪漫游**：大号半地球仪旋转 + 两人戴墨镜坐纸飞机挥手，一口气串起所有去过的远方。
- 🎁 **Gifts & Encouragement / 生日祝福 & 异地打气**：自带 `16:9`、`4:3`、`3:4` 三套现成现代风大头贴封面，发朋友圈 / 小红书 / 抖音 / B 站直接出片。

---

## 🎨 Locked Aesthetic Showcase / 招牌画风预览

<p align="center">
  <img src="skills/popup-card-story-video/resources/ref_02_scene_stage.jpg" width="48%" alt="Canonical 3D Pop-Up Card Stage" />
  <img src="skills/popup-card-story-video/resources/ref_06_cover_16x9.jpg" width="48%" alt="Modern Graphic Video Cover" />
</p>
<p align="center">
  <img src="skills/popup-card-story-video/resources/ref_03_globe_travel.jpg" width="31%" alt="Spinning Earth Globe Travel Scene" />
  <img src="skills/popup-card-story-video/resources/ref_04_turning_start.jpg" width="31%" alt="Rainy Umbrella Start Keyframe" />
  <img src="skills/popup-card-story-video/resources/ref_05_turning_end.jpg" width="31%" alt="Rainbow & Flowers End Keyframe" />
</p>

> 🔒 **Privacy-First / 零隐私泄露**：All bundled reference assets are generic minimalist cartoon style anchors — **zero real personal photos included**. Every protagonist's face, hair, glasses, outfits, and pets are freshly drawn from *your* uploaded photos.
> 所有内置参考素材均为高度抽象的豆豆眼卡通母版，**不含任何真人隐私照片**；实际生成时只借用立体书结构与画风，人物特征 100% 按你上传的照片重新定制。

---

## 🛡️ Why It Never Drifts Like Generic Prompts / 为什么它不会一用就跑偏？

Text-only prompts ("make a cute pop-up card video") frequently drift into detailed travel posters, inconsistent character sizes, or cheap PPT pan-and-zoom slideshows. **This Skill fixes that at the architecture level:**
光靠文字提示词极易跑偏成“厚涂风景海报 + PPT 横移 + 底部进度条”，本 Skill 从底层彻底锁死品质：

| Pain Point / 常见翻车点 | How This Skill Solves It / 本 Skill 的解决方案 |
| :--- | :--- |
| 🎨 Style drifts across scenes<br/>画风飘忽、变厚涂海报 | Bundles **6 style-anchor stills + 12s demo video** in `resources/` and mandates **Stage 0 visual inspection** + passing style references directly into image generation.<br/>内置 **6 张母版图 + 12 秒参考视频**，强制先看参考再出图，并直接喂图锁死画风。 |
| 📏 Characters shrink/grow randomly<br/>人物忽大忽小比例崩坏 | Locks **Scene 1 as the Global Scale Master** (~35% miniature height, heads strictly below back-row roofs, ~90% opened card on plain light-wood desk).<br/>以第 1 幕为全局比例尺母版（人物恒占 ~35%、头顶低于屋顶、无多余台灯水杯）。 |
| 💸 Burning credits on bad drafts<br/>上来就生视频白白烧积分 | **Still-first workflow** + **720p drafts** + paired Start/End keyframes for dramatic weather/emotion turns (e.g., rain → rainbow).<br/>先画静帧逐幕确认，确认满意再生成视频；大转折幕自动配对首尾双关键帧。 |
| 🎞️ Mixed clips glitch on splice<br/>不同渠道拼接花屏卡顿 | Built-in **macOS zero-dependency Swift 3D page-flip stitcher** + cross-platform `ffmpeg` stitcher with uniform `1280×720 24fps` re-encoding & smooth audio crossfades.<br/>内置零依赖原生 3D 翻页合剪脚本，统一重编码，帧级同步平滑衔接轻音乐。 |

---

## 🎬 Two Clear Video Modes / 丰俭由人：两种出片方案二选一

Stages 1–3 produce the **exact same approved 3D pop-up card stills** for everyone. At Stage 4, you transparently choose how to animate them:
前 3 步统一出完审核通过的 3D 立体卡片静帧，进入动画环节由你明确二选一（绝不偷偷降级）：

| Mode / 方案 | Cost & Tools / 费用与门槛 | Motion Quality / 动效质感 |
| :--- | :--- | :--- |
| **Option 1: AI Video Generation**<br/>**方案一：AI 视频生成（推荐）** | Paid credits or free daily web credits (Kling AI MCP/Web, Jimeng, Vidu, Runway)<br/>需付费积分或使用网页版每日免费积分 | ⭐⭐⭐⭐⭐ Organic 3D book unfolding, fluid living paper cutouts, native light music<br/>立体书真实展开、人物动作生动自然、原生配乐贴合 |
| **Option 2: Local Code-Generated Video**<br/>**方案二：本地代码生成（零费用）** | **$0 · Zero external video tools**<br/>0 费用 · 无需任何外部视频软件 | ⭐⭐⭐ Built-in `render_cutout_scene.swift` extracts `#00FF00` white-bordered multi-pose cutouts for 10fps 2.5D stop-motion + real 3D page flips<br/>内置 2.5D 多姿势纸片 10fps 定格引擎 + 真 3D 立体翻页 |

---

## 🚀 3-Step Quick Start / 3 步极速上手

1. **Install the Skill** (or simply drop [`popup-card-story-video.zip`](https://github.com/summerrrxu/popup-card-story-video/releases/latest) straight into your AI agent chat).
   安装技能包（或者直接把压缩包发给你的 AI Agent 对话）。
2. **Upload 1–3 clear photos** and send one sentence / 上传 1～3 张清晰照片，发一句：
   - **English**: *"Use `popup-card-story-video` to turn our photos into a 3D pop-up card story video — let's plan the scenes first."*
   - **中文**：*“用 `popup-card-story-video` 帮我用这些照片做一个极简豆豆眼 3D 立体卡片回忆视频，先一起沟通分镜内容。”*
3. **Approve stills → Pick Option 1 or Option 2 → Receive your final 3D page-flip video + `16:9 / 4:3 / 3:4` covers!**
   逐幕确认静帧 → 任选 AI 视频或本地代码生成 → 自动合剪 3D 翻页完整成片 + 附赠 3 套封面！

---

## ⚙️ Installation / 全平台安装

Compatible with **Antigravity Plugin** and the universal **`SKILL.md` Agent Skill** format:
同时兼容 **Antigravity 插件** 与通用 **`SKILL.md` Agent Skill** 标准：

### 1. Google Antigravity (Recommended / 推荐)
```bash
git clone https://github.com/summerrrxu/popup-card-story-video.git \
  ~/.gemini/config/plugins/popup-card-story-video
```
*(Takes effect immediately in a new conversation — no restart required / 无需重启，新开对话立即生效)*

### 2. Claude Code
```bash
git clone https://github.com/summerrrxu/popup-card-story-video.git /tmp/popup-skill
mkdir -p ~/.claude/skills
cp -r /tmp/popup-skill/skills/popup-card-story-video ~/.claude/skills/
```

### 3. Cursor / Codex / Gemini CLI / Project `.agents/skills`
```bash
git clone https://github.com/summerrrxu/popup-card-story-video.git /tmp/popup-skill
mkdir -p .agents/skills
cp -r /tmp/popup-skill/skills/popup-card-story-video .agents/skills/
```
*(Or copy `skills/popup-card-story-video/` into `.cursor/skills/`, `.codex/skills/`, or `.gemini/skills/`.)*

---

<details>
<summary><b>🛠️ Standalone Script Reference (3D Page-Flip Stitcher & Local 2.5D Stop-Motion Engine) / 附带脚本独立命令参考</b></summary>

### 1. Unified 3D Horizontal-Hinge Page-Flip Stitcher (macOS Zero-Dependency)
```bash
swift skills/popup-card-story-video/scripts/stitch_popup_book.swift \
  --output final_story.mp4 \
  --audio-mode original \
  --transition flip \
  --clip scene1.mp4 \
  --clip scene2.mp4:0.75 \
  --clip scene3.mp4 \
  --clip scene4.mp4 \
  --clip scene5.mp4
```
- `--clip file.mp4:0.75` trims the first `0.75s`; `--still image.jpg:4.0` inserts a still page for `4.0s`.
- `--audio-mode`: `original` (frame-synced scene audio + soft crossfades), `bgm` (with `--bgm track.mp3`), or `silent`.

### 2. Local 2.5D Multi-Pose Cutout Stop-Motion Engine (Option 2, macOS)
```bash
# Multi-pose layered cutout animation
swift skills/popup-card-story-video/scripts/render_cutout_scene.swift \
  --mode multipose \
  --stage scene1_empty_stage.jpg \
  --poses-sheet scene1_poses_chroma.jpg \
  --props-sheet scene1_props_chroma.jpg \
  --duration 6.0 \
  --output scene1_code.mp4

# Paired before -> after dissolve (e.g. rain -> rainbow)
swift skills/popup-card-story-video/scripts/render_cutout_scene.swift \
  --mode dissolve \
  --stage scene5_rain_start.jpg \
  --end-stage scene5_rainbow_end.jpg \
  --duration 5.8 \
  --output scene5_code.mp4
```

### 3. Cross-Platform Stitcher (Windows / Linux / macOS via `ffmpeg`)
```bash
python3 skills/popup-card-story-video/scripts/stitch_ffmpeg.py \
  --output final_story.mp4 \
  --audio-mode original \
  --transition flip \
  --clip scene1.mp4 \
  --clip scene2.mp4:0.75 \
  --clip scene3.mp4
```

</details>

---

<div align="center">

If this Skill helped you make a sweet memory video for someone you love, consider giving it a ⭐ **Star**!<br/>
如果这个 Skill 帮你做出了送给重要之人的立体回忆视频，欢迎点一颗 ⭐ **Star** 支持一下！

**MIT License** · Made with ❤️

</div>
