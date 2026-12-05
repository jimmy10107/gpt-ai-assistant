---
name: lemo-opuscar
description: Lemo-Opuscar 的 99 種「全程用程式碼生成」的短片風格庫（Claude Code 外掛）。當使用者想做一支動畫／解說／紀錄／資訊圖表短片、提到 Opuscar、Lemo-Opuscar、film style、「用某某風格做影片」（如 Blueprint、水墨、像素 RPG、Risograph、新聞字幕、白板講解），或需要為主題挑選影片風格時使用。協助挑風格、組出標準指令句、安裝外掛、並指向各風格的 STYLE.md。
---

# Lemo-Opuscar（The Workbench）

來源：https://lemomo-ai.github.io/lemo-opuscar/ · 官方 repo：https://github.com/lemomo-ai/lemo-opuscar · 作者 Lemomo（@lemomo_ai, LemoLab）× Claude Opus 5.5。

**一句話**：一個給 Claude Code（及其他 coding agent）的影片風格庫。共 **99 種風格、15 個分類**，每種風格都有一支完全用程式碼做出的示範短片，以及一份 `STYLE.md` 風格指南。使用者「選風格 + 給主題」，agent 就產出影片。另有彩蛋長片 *OPUSCAR 98*（98 部奧斯卡最佳影片，每部用貼合的風格重繪，6:31）。

## 怎麼用

1. **安裝一次**（擇一）：
   - Claude Code 外掛：
     ```
     claude plugin marketplace add lemomo-ai/lemo-opuscar
     claude plugin install lemo-opuscar@lemolab
     ```
     安裝後可在任何資料夾使用，影片產在你啟動 Claude 的資料夾。
   - 或 clone：`git clone https://github.com/lemomo-ai/lemo-opuscar.git && cd lemo-opuscar && claude`，影片放在 `films/<name>/`。
2. **對 agent 說標準句**（風格名可用英文或中文）：
   > Make a film in the **<Style>** style about **<你的主題>**.
3. 可再加：片長、旁白、自己的照片／音樂。
4. 規格參考（Blueprint 示範）：1280×720、24 fps、約 40–60 秒；每個風格頁可下載 1080p 示範片。

## 協助使用者時的流程

- 先弄清主題與用途（教學？品牌？故事？資料？），依下方分類挑 1–3 個候選風格並說明理由，必要時請使用者確認。
- 輸出可直接複製的句子：`Make a film in the <Style> style about <topic>.`
- 要深入細節時，請使用者（或自行若網路允許）打開該風格頁 `https://lemomo-ai.github.io/lemo-opuscar/styles/<slug>/` 及其 `STYLE.md`、`DEMO.md`。
- 每個 `STYLE.md` 共 11 節：§1 本質與「不是什麼」、§2 材質與渲染、§3 色彩邏輯、§4 字體與字幕、§5 動態品質、§6 鏡頭語法、§7 聲音、§8 原生手法、§9 媒材陷阱、§10 引擎、§11 變化空間。原則：風格規定「不變的質感」，故事、鏡頭與長度由使用者決定。
- 授權：STYLE.md／DEMO.md 為 CC BY-NC 4.0；示範程式碼 MIT；示範片與靜幀 CC BY 4.0；第三方素材見 CREDITS（商用前要提醒）。

## 風格目錄（99）

格式：`編號 名稱 — slug｜示範片《標題》時長`。頁面 URL = `https://lemomo-ai.github.io/lemo-opuscar/styles/<slug>/`。

### 01 Edit & Documentary（剪辑纪实）
Cut from real footage, documents and data: captions, newsreels, montage, broadcast graphics.

- No.1 **Caption News** — `caption-news`｜《The Bee Ledger》1:00
- No.2 **1920s Newsreel** — `newsreel`｜《Knock-Knee Alert》0:55
- No.3 **Live Countdown Split-screen** — `countdown`｜《Counting Itself Down》1:00
- No.4 **City Symphony** — `city-symphony`｜《One Day in New York》0:52
- No.5 **Visual Investigation** — `visual-investigation`｜《The Hindenburg: Four Minutes, 32 Seconds》1:00
- No.6 **Constructivist Montage** — `kino-montage`｜《410 Days》1:00
- No.7 **Sports Telestrator** — `telestrator`｜《Freeze Frame》0:54
- No.8 **Broadcast News Package** — `news-package`｜《The Week in AI》0:54

### 02 Painting & Illustration（绘画插画）
Pictures painted stroke by stroke: crayon, watercolour, oil, pen and wash, coloured pencil.

- No.9 **Crayon Picture Book** — `crayon-book`｜《The Moon Can't Sleep》0:52
- No.10 **Watercolor Brush** — `watercolor`｜《Follow the Rain》1:54
- No.11 **Impasto Oil Painting** — `impasto`｜《The Colour of Rain》0:40
- No.12 **Urban Sketch · Pen & Wash** — `urban-sketch`｜《Where the Wind Went》0:33
- No.13 **Colored-Pencil Science Illustration** — `colored-pencil`｜《The Other Half》0:51

### 03 Sketch & Board（速写板书）
Drawn while it is explained: whiteboard, chalk, marker, sketch notes and stick figures.

- No.14 **One-line Drawing** — `one-line`｜《The Line That Never Lifted》0:48
- No.15 **Whiteboard Explainer** — `whiteboard`｜《Einstein in Your Pocket》1:51
- No.16 **Chalkboard** — `chalkboard`｜《The Story of Chinese Characters》0:49
- No.17 **Sketchnote** — `sketchnote`｜《How Bees Make Honey》0:51
- No.18 **Stick-figure Explainer** — `stick-explainer`｜《Six Hands Away》0:52
- No.19 **Tablet Sketch Explainer** — `ipad-sketch`｜《From Cherry to Cup》0:51
- No.20 **Marker on Paper** — `marker-paper`｜《How Far Can You See?》0:52

### 04 Traditional Crafts（传统工艺）
Old crafts, their look and their pace: ink wash, shadow puppets, woodblocks, paper-cuts, stained glass, gold leaf.

- No.21 **Chinese Ink Wash** — `ink-wash`｜《The Swordsman and the River》0:48
- No.22 **Shadow Puppetry** — `shadow-puppet`｜《Hou Yi Shoots the Suns》0:54
- No.23 **Ukiyo-e** — `ukiyoe`｜《Toward the Mountain》0:44
- No.24 **Red Paper-cut** — `papercut-red`｜《Nian Comes to Town》0:49
- No.25 **Paper-cut Lightbox** — `paper-lantern`｜《The Last Night Train》0:51
- No.26 **Stained Glass** — `stained-glass`｜《The Dragon of the East Window》0:57
- No.27 **Gilded Illumination** — `gilded-illumination`｜《Borrowed Light》0:47

### 05 Print & Printmaking（印刷版画）
Ink pressed into paper: risograph, halftone, woodcut, engraving, screen print, collage.

- No.28 **Risograph Print** — `risograph`｜《Sunday Ride》0:40
- No.29 **Halftone Dossier** — `halftone-dossier`｜《Case File: Chubby》0:30
- No.30 **Woodcut Print** — `woodcut`｜《The Bell Founder》0:59
- No.31 **Copperplate Engraving** — `engraving`｜《The Honeybee, Plate VII》0:40
- No.32 **Silkscreen Travel Poster** — `silkscreen-poster`｜《The Long Way Home》0:50
- No.33 **Scratchboard Long Take** — `printed-long-take`｜《Thirty-Three Cranes》1:00
- No.34 **Pop Art** — `pop-art`｜《The Same Banana》0:52
- No.35 **Vintage Engraving Collage** — `vintage-collage`｜《The Inverted Jenny》0:52

### 06 Graphic & Type（平面排版）
Flat shapes and type take the lead: Swiss grids, title sequences, pictograms, silhouettes.

- No.36 **Swiss Motion Graphics** — `swiss-motion`｜《Five Rules for a Poster》0:44
- No.37 **60s Spy Title Sequence** — `spy-titles`｜《The Velvet Cipher》0:44
- No.38 **Art Deco** — `art-deco`｜《Midnight at the Starlight Hotel》0:58
- No.39 **Pictogram Motion** — `pictogram-motion`｜《Left Behind》0:50
- No.40 **Bauhaus Shapes** — `bauhaus-shapes`｜《COMPOUND》0:52
- No.41 **Scale Zoom Explainer** — `flat-space-explainer`｜《The Long Way Down》0:52
- No.42 **Text Flash Cuts** — `text-flash-cuts`｜《Behind You》0:46
- No.43 **Silhouette Rhythm** — `silhouette-rhythm`｜《Half a Beat》0:49

### 07 Line Diagrams（线稿图解）
Clean line drawings that show how things work: blueprints, cutaways, manuals, exploded views.

- No.44 **Blueprint** — `blueprint`｜《Patent Pending: The Cloud Catcher》0:47
- No.45 **Isometric Infographic** — `iso-infographic`｜《From Bean to Cup》0:59
- No.46 **Exploded Teardown** — `teardown`｜《21 Keys, Opened》0:39
- No.47 **Line-Art Cutaway** — `hardcore-info`｜《Where Is Your Phone's Antenna?》0:52
- No.48 **Color-Coded Mechanism** — `precise-mechanism`｜《Three Systems Keep the Time》0:52
- No.49 **Instruction Manual Art** — `instruction-manual`｜《Step Ten》0:51
- No.50 **Pen Plotter** — `pen-plotter`｜《8848.86》0:50
- No.51 **Assembly-Line Diagram** — `assembly-line-diagram`｜《The Disassembly Line》0:55

### 08 Cartoons（卡通动画）
Characters in classic cartoon looks: 1930s rubber hose, 80s cel anime, sitcom toons, manga panels.

- No.52 **1930s Rubber Hose Cartoon** — `rubber-hose`｜《Coffee Cup Chase》0:50
- No.53 **80s Cel Anime** — `cel-anime-80s`｜《City Lights, 1987》0:59
- No.54 **Sci-Fi Sitcom Toon** — `scifi-toon`｜《Coffee Run》0:58
- No.55 **Mid-century Cartoon** — `midcentury-toon`｜《Meet Pip》0:40
- No.56 **Comic History Cartoon** — `comic-history`｜《One Piece of Paper》0:51
- No.57 **Manga Panels** — `manga-panels`｜《KOMA ONE: Thirty Frames a Second》0:48

### 09 Games（电子游戏）
The look and rhythm of games: pixel RPGs, 2.5D pixel art, microgames, game shows.

- No.58 **16-bit Pixel RPG** — `pixel-rpg`｜《The Last Save Point》0:55
- No.59 **2.5D Pixel Art** — `hd-2d`｜《The Lampbearer》1:17
- No.60 **Microgame Frenzy** — `microgame`｜《Five-Second Astronaut》1:00
- No.61 **Rhythm Game Show** — `game-show`｜《Rhythm of AI, 1997 → 2026》2:29

### 10 Film & Tape（胶片录像）
The texture of a medium: silent film, VHS found footage, CRT terminals, scratched film, double exposure.

- No.62 **CRT ASCII Terminal** — `ascii-crt`｜《Tranquility.log》1:00
- No.63 **1920s Silent Film** — `silent-film`｜《The Runaway Loaf》0:54
- No.64 **Liminal Found Footage** — `backrooms`｜《Night Shift Orientation》1:00
- No.65 **Scratch Film** — `scratch-film`｜《The Night Climb》0:52
- No.66 **Double Exposure** — `double-exposure`｜《Mountains and Seas》0:51

### 11 Screens & Interfaces（屏幕界面）
Told on screens: keynotes, live apps, HUDs, spreadsheets, app cards on a tabletop.

- No.67 **Dark Tech Keynote** — `dark-keynote`｜《Room to Think》0:42
- No.68 **Mascot Screencast** — `living-screencast`｜《Clawd Moves In》0:59
- No.69 **Sci-fi Hologram HUD** — `hologram-hud`｜《Volt · Spec Scan》0:39
- No.70 **Tabletop App Flythrough** — `desktop-flythrough`｜《Before the Ding》1:00
- No.71 **Spreadsheet Film** — `spreadsheet`｜《The Hidden Column》0:52
- No.72 **1-bit Dither** — `one-bit-dither`｜《The Moon's Fax》0:50

### 12 Light & Lines（发光线条）
Pictures drawn in light: neon tubes, circuit traces, fireflies, flow lines, an oscilloscope beam.

- No.73 **Circuit Board** — `circuit-board`｜《Seven Milliseconds》1:00
- No.74 **Firefly Pointillism** — `firefly-pointillism`｜《Shine Back》0:51
- No.75 **Flow-field Wind Lines** — `flow-field`｜《Typhoon Yagi over Qiongzhou》0:52
- No.76 **Oscilloscope Math** — `oscilloscope-math`｜《The Gibbs Phenomenon》0:51
- No.77 **Neon Tubes** — `neon-tubes`｜《Midnight Snack》0:48

### 13 3D & Miniature（立体微缩）
Real 3D scenes and small worlds: bricks, pop-up books, tilt-shift towns, glass, dioramas.

- No.78 **Brick Toy** — `brick-toy`｜《Rocket from Spare Parts》0:54
- No.79 **Paper Pop-up Book** — `paper-popup`｜《Pip's Paper Adventure》2:13
- No.80 **Tilt-Shift Miniature** — `tilt-shift`｜《Toy Town Rush Hour》0:38
- No.81 **Low-poly Isometric Island** — `lowpoly-island`｜《The Island That Grew》0:53
- No.82 **Glass Product Render** — `glass-product`｜《Aura — Hear the Light》0:32
- No.83 **Memphis Diorama** — `memphis-diorama`｜《Four Seasons in Pomelo Town》0:45
- No.84 **Isometric People Scene** — `isometric-picture-book`｜《Seventy-Two Seats》1:00
- No.85 **Crayon World 3D** — `crayon-world`｜《The Butterfly》1:05

### 14 Instruments & Evidence（仪器实证）
Seen through instruments: satellite, LiDAR, microscope, X-ray, thermal camera; every number sourced.

- No.86 **Satellite Briefing** — `satellite-briefing`｜《The Map Still Says Sea》0:38
- No.87 **Engineering Briefing Board** — `briefing-board`｜《The Ship Decides》0:40
- No.88 **LiDAR Survey** — `lidar-survey`｜《The Fields Under the Forest》0:40
- No.89 **Under the Microscope** — `microscope`｜《Measured Blue》0:40
- No.90 **Archive Light Table** — `archive-lighttable`｜《Two Seconds Short》0:40
- No.91 **Security X-ray** — `security-xray`｜《Night Shift at Lane 3》0:52
- No.92 **Radar Sweep Documentary** — `dark-documentary`｜《Catching the Moon》0:52
- No.93 **Thermal Camera** — `thermal-camera`｜《A Building on a Winter Night》0:49

### 15 Data & Maps（数据地图）
Numbers and places made visible: charts, maps, physical data, models, simulations.

- No.94 **Data Storytelling** — `dataviz`｜《A Hundred Summers》0:50
- No.95 **Projection-Mapped Model** — `white-model`｜《How a Flattened City Grew Back》0:40
- No.96 **Data Physicalization** — `data-physical`｜《Two Spirals》0:39
- No.97 **Transit Map** — `transit-map`｜《6 Kilometres》0:47
- No.98 **3D Map Explainer** — `map-explainer`｜《Strait of Hormuz》0:52
- No.99 **Blob Simulation** — `pip-simulation`｜《Is Faster Better?》0:52

## 挑選速查

- 解釋原理／教學：Whiteboard Explainer、Chalkboard、Sketchnote、Stick-figure、Tablet Sketch、Exploded Teardown、Isometric Infographic、Scale Zoom Explainer
- 新聞／紀實／資料：Caption News、Broadcast News Package、Data Storytelling、Transit Map、3D Map Explainer、Satellite Briefing
- 硬體／工程／產品：Blueprint、Line-Art Cutaway、Glass Product Render、Dark Tech Keynote、Instruction Manual Art
- 兒童／溫暖敘事：Crayon Picture Book、Watercolor Brush、Paper Pop-up Book、Brick Toy、Mid-century Cartoon
- 東方傳統題材：Chinese Ink Wash、Shadow Puppetry、Red Paper-cut、Ukiyo-e、Paper-cut Lightbox
- 復古／氛圍：1920s Silent Film、Scratch Film、VHS Liminal Found Footage、Art Deco、60s Spy Title Sequence
- 遊戲感／節奏：16-bit Pixel RPG、Microgame Frenzy、Rhythm Game Show、Text Flash Cuts

## 備註

此 skill 內容取自首頁（含 99 風格目錄與使用流程）與 Blueprint 風格頁，各風格的 STYLE.md 細節未內建；需要時到官方 repo 或風格頁讀取，不要憑空編造該風格的規則。
