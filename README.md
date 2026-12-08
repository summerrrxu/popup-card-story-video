# Pop-Up Card Story Video v3.0（极简豆豆眼立体卡片故事视频制作包）

一套**全平台 AI 工具通用**的 Agent Skill / Antigravity Plugin 安装包：只要上传 1～3 张照片、回答几个关于故事场景的小问题，AI 就会带你走完从**卡通人物定型 → 多幕 1:1 比例立体卡片静帧 → 动画生成（AI 视频 / 本地代码二选一）→ 3D 翻页合剪配乐 → 16:9 / 4:3 / 3:4 封面图**的完整视频制作流水线。

<p align="center">
  <img src="skills/popup-card-story-video/resources/ref_02_scene_stage.jpg" width="48%" alt="3D 立体卡片场景参考" />
  <img src="skills/popup-card-story-video/resources/ref_06_cover_16x9.jpg" width="48%" alt="极简现代视频封面参考" />
</p>
<p align="center">
  <img src="skills/popup-card-story-video/resources/ref_03_globe_travel.jpg" width="31%" alt="转动地球仪旅行幕参考" />
  <img src="skills/popup-card-story-video/resources/ref_04_turning_start.jpg" width="31%" alt="雨中撑伞首帧参考" />
  <img src="skills/popup-card-story-video/resources/ref_05_turning_end.jpg" width="31%" alt="彩虹花开尾帧参考" />
</p>

> 🎬 **内置 12 秒成片参考视频**：点击查看 [resources/ref_demo_video.mp4](skills/popup-card-story-video/resources/ref_demo_video.mp4)（展示纸片人物/车辆动态 + 沿折痕 3D 翻页转场 + 无歌词轻音乐衔接）。

---

## v3.0 核心亮点

### 1. 内置 6 张标准参考图 + 12 秒成片参考视频，彻底锁死画风
在 `skills/popup-card-story-video/resources/` 中直接内置视觉锚点，杜绝不同 AI 跑偏成「厚涂风景海报 + PPT 横移 + 底部进度条」：

| 内置参考素材 | 作用 |
| :--- | :--- |
| `resources/ref_01_characters.jpg` | **极简豆豆眼人物纸片定型母版**（白边贴纸描边、平涂哑光色、2.5 头身） |
| `resources/ref_02_scene_stage.jpg` | **立体卡片全局构图与 ~35% 小人比例尺母版**（浅木桌 + 90% 打开的立体卡 + 稀疏平涂地标） |
| `resources/ref_03_globe_travel.jpg` | **转动半地球仪 + 小飞机挥手旅行幕参考** |
| `resources/ref_04_turning_start.jpg` / `ref_05_turning_end.jpg` | **雨中撑伞 → 彩虹花开首尾帧大转折参考** |
| `resources/ref_06_cover_16x9.jpg` | **极简现代大头贴视频封面参考** |
| `resources/ref_demo_video.mp4` | **12 秒成片动态与 3D 翻页参考视频**（展示真实 AI 纸片人物/车辆动态 + 沿折痕 3D 翻页转场 + 轻音乐衔接） |

> 注：所有内置参考素材均为极简豆豆眼卡通示例，**不包含任何真人隐私照片**；AI 生成时只取其画风与立体书结构，人物五官、发型、眼镜、衣服与宠物全部按使用者上传的真实照片重新绘制。

### 2. 清晰透明的「视频生成二选一」（绝不偷换降级，也不卡死）
前 3 步统一生成审核通过的「极简豆豆眼 3D 立体卡片静帧」，进入视频制作时明确提供 **2 套方案供用户自选**：

- **方案一：AI 视频生成（效果最好，可能需要付费或使用视频平台积分）**
  - 调用真实 AI 视频大模型（已装可灵 MCP 自动调用；未装插件则一键输出每幕静帧路径 + 可复制提示词，去可灵网页版 / 即梦 AI / Vidu / Runway 生成后拖回对话即可无缝 3D 翻页合剪）。
  - 立体书自然展开、纸片人物灵动自然、原生配乐贴合，成片质感最高。
- **方案二：本地代码生成（0 费用、无需外部视频软件，尽量把本地动效做到最好）**
  - 内置 `scripts/render_cutout_scene.swift`（macOS 零依赖原生引擎）：自动抠取 `#00FF00` 绿幕白边多姿势贴纸，渲染 **2.5D 分层多姿势纸片 10fps 定格动画**（立体卡弹立 + 站立/张臂蹦跳/举手欢呼多姿势切帧 + 地面柔和投影 + 车辆错车 + 爱心星星弹出 + 雨转彩虹双帧溶变），再接真 **3D 沿折痕翻页转场**！
  - Windows / Linux 或极速出片时也支持 `--still` 立体卡片静帧 + 3D 翻页直接成片。

---

## 如何安装（兼容所有主流 AI 工具）

### 1. Google Antigravity（推荐，整包插件安装）
```bash
cp -r popup-card-story-video ~/.gemini/config/plugins/popup-card-story-video
```
无需重启，新开对话即可自动生效。

### 2. 项目级共享（Antigravity / 通用 `.agents` 规范）
```bash
mkdir -p .agents/skills
cp -r popup-card-story-video/skills/popup-card-story-video .agents/skills/
```

### 3. Claude Code
```bash
mkdir -p ~/.claude/skills
cp -r popup-card-story-video/skills/popup-card-story-video ~/.claude/skills/
```

### 4. Cursor / Codex / Gemini CLI / 其他支持 `SKILL.md` 的 AI 工具
将 `skills/popup-card-story-video/` 复制到对应工具的 `skills/` 目录，或直接把压缩包发给 Agent 并提示其先读 `skills/popup-card-story-video/SKILL.md` 和 `resources/` 参考素材即可。

---

## 附带脚本独立用法

### 1. 本地 2.5D 多姿势纸片定格渲染（方案二，macOS 零依赖）
```bash
# 多姿势分层定格场景
swift skills/popup-card-story-video/scripts/render_cutout_scene.swift \
  --mode multipose \
  --stage scene1_empty_stage.jpg \
  --poses-sheet scene1_poses_chroma.jpg \
  --props-sheet scene1_props_chroma.jpg \
  --duration 6.0 \
  --output scene1_code.mp4

# 首尾帧转折场景（如雨中撑伞 -> 彩虹花开）
swift skills/popup-card-story-video/scripts/render_cutout_scene.swift \
  --mode dissolve \
  --stage scene5_rain_start.jpg \
  --end-stage scene5_rainbow_end.jpg \
  --duration 5.8 \
  --output scene5_code.mp4
```

### 2. 统一 3D 翻页合剪与配乐
```bash
# macOS（零依赖，真 3D 水平折痕翻页，支持 --clip 与 --still 自由混剪）
swift skills/popup-card-story-video/scripts/stitch_popup_book.swift \
  --output final_story.mp4 \
  --audio-mode original \
  --transition flip \
  --clip scene1.mp4 \
  --clip scene2.mp4:0.75 \
  --clip scene3.mp4

# Windows / Linux / macOS（需安装 ffmpeg）
python3 skills/popup-card-story-video/scripts/stitch_ffmpeg.py \
  --output final_story.mp4 \
  --audio-mode original \
  --transition flip \
  --clip scene1.mp4 \
  --clip scene2.mp4:0.75 \
  --clip scene3.mp4
```
