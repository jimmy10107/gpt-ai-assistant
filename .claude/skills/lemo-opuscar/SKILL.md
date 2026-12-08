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
- **選定風格後，先完整讀 `references/styles/<slug>.md`（該風格的 STYLE.md 全文）再動手**，嚴守其 §9 陷阱與 §1「不是什麼」；不確定時才參考該風格頁 `https://lemomo-ai.github.io/lemo-opuscar/styles/<slug>/` 及其 `STYLE.md`、`DEMO.md`。
- 每個 `STYLE.md` 共 11 節：§1 本質與「不是什麼」、§2 材質與渲染、§3 色彩邏輯、§4 字體與字幕、§5 動態品質、§6 鏡頭語法、§7 聲音、§8 原生手法、§9 媒材陷阱、§10 引擎、§11 變化空間。原則：風格規定「不變的質感」，故事、鏡頭與長度由使用者決定。
- 授權：STYLE.md／DEMO.md 為 CC BY-NC 4.0；示範程式碼 MIT；示範片與靜幀 CC BY 4.0；第三方素材見 CREDITS（商用前要提醒）。

## 風格目錄（99）

格式：`編號 名稱 — slug｜示範片《標題》時長`，下一行為風格一句話定義與本地完整 STYLE.md 路徑。頁面 URL = `https://lemomo-ai.github.io/lemo-opuscar/styles/<slug>/`。

### 01 Edit & Documentary（剪辑纪实）
Cut from real footage, documents and data: captions, newsreels, montage, broadcast graphics.

- No.1 **Caption News** — `caption-news`｜《The Bee Ledger》1:00
  - Social-video news that reads with the sound off. Real footage, photos and the source document are the ground; huge captions are the lead actor, slammed in a chunk at a time with one keyword on a yellow block. Hard cuts on a music grid, numbers that roll, a source tag that slides in whenever a figure appears, and the original document highlighted on screen before its number is believed. 16:9, built for a feed.
  - 完整指南：`references/styles/caption-news.md`
- No.2 **1920s Newsreel** — `newsreel`｜《Knock-Knee Alert》0:55
  - A sound newsreel of the late 1920s, cut from real archive material: a searchlight-and-globe ident with a brass fanfare, a newspaper that spins into the lens, a fast and cheerful announcer on an optical soundtrack, place-and-date cards, maps, magazine pages and documents, wipes, flips and irises, and a hot band that can stop dead for the punchline.
  - 完整指南：`references/styles/newsreel.md`
- No.3 **Live Countdown Split-screen** — `countdown`｜《Counting Itself Down》1:00
  - An edit style, not a look. Real footage of one event with a known zero (a launch, a verdict, a final whistle, polls closing), shown in real time: screen time equals event time, a clock ticks every second, and the screen splits into more and more cells as the moment nears, every cell showing the same second. At zero the cells merge into one picture and the clock flips.
  - 完整指南：`references/styles/countdown.md`
- No.4 **City Symphony** — `city-symphony`｜《One Day in New York》0:52
  - A city film cut like a piece of minimalist music: time-lapse turns traffic, crowds and clouds into rivers of light, the cuts get denser with the score's subdivisions, one thing is slowed almost to a stop, and the film ends on a hard cut to black on a downbeat. No narrator. The music carries it.
  - 完整指南：`references/styles/city-symphony.md`
- No.5 **Visual Investigation** — `visual-investigation`｜《The Hindenburg: Four Minutes, 32 Seconds》1:00
  - A cold investigation desk: footage, photographs, documents, sound and maps from one real event, laid out on one shared clock so they check each other. The clock lives inside the picture — timestamps on the evidence, a playhead on a data chart, a stopwatch over the decisive seconds; frozen frames are circled and magnified; quotes are highlighted on the page they come from; a plan shows where cameras stood and where they looked; what is known and what is not are kept apart; at the end every piece of evidence is pulled into one map.
  - 完整指南：`references/styles/visual-investigation.md`
- No.6 **Constructivist Montage** — `kino-montage`｜《410 Days》1:00
  - Real archive footage, photographs and documents, printed as one ink-and-paper poster with a single red, and cut on a machine beat. Diagonal bands carry the type; windows cut along the axis hold the film; people are scissored out of photographs and stacked into structures; numbers count, documents are marked in red, and two images collide to make a third idea.
  - 完整指南：`references/styles/kino-montage.md`
- No.7 **Sports Telestrator** — `telestrator`｜《Freeze Frame》0:54
  - The TV football analysis segment: play the clip at full speed, rewind, freeze it, and draw on the broadcast picture — rings under players' feet, marker arrows for the ball, a red patch for the space nobody covered — then play on, switch angles, count the frames, and flatten the pitch into a board. Real match footage is the ground; every line is drawn on top of it and moves with it. A studio show's packaging (sting, corner bug, score bar, a yellow wipe) holds it together. 16:9.
  - 完整指南：`references/styles/telestrator.md`
- No.8 **Broadcast News Package** — `news-package`｜《The Week in AI》0:54
  - A television newsroom's on-air package, built entirely in code: a sting that becomes the channel bug, a rundown of today's stories that opens and closes the bulletin, a lower-third strap that never leaves the bottom of the frame, and full-frame graphics (split-flap price boards, a line breaking a threshold, explainer maps, documents flying out of a city, quote cards, spec cards with proportion bars, stamps) that carry the facts. The style is the **package system plus its cutting rules**, not a drawing style. 16:9, a clean frame: no burned-in subtitles, no news crawl.
  - 完整指南：`references/styles/news-package.md`

### 02 Painting & Illustration（绘画插画）
Pictures painted stroke by stroke: crayon, watercolour, oil, pen and wash, coloured pencil.

- No.9 **Crayon Picture Book** — `crayon-book`｜《The Moon Can't Sleep》0:52
  - A picture-book page drawn live in wax crayon on toothy paper, with a watercolour wash that reveals what the crayon was hiding.
  - 完整指南：`references/styles/crayon-book.md`
- No.10 **Watercolor Brush** — `watercolor`｜《Follow the Rain》1:54
  - A hand-painted journal page that paints itself: translucent brush strokes with dry-brush flying white on warm cotton paper, hand-written notes beside what is painted, nothing drawn with a vector line.
  - 完整指南：`references/styles/watercolor.md`
- No.11 **Impasto Oil Painting** — `impasto`｜《The Colour of Rain》0:40
  - Thick oil paint laid with a palette knife: big, flat, sharp-edged planes of colour, raked by light so every ridge of paint shows. Clarity first: value structure before texture, hard edges at the focus, calm planes everywhere else.
  - 完整指南：`references/styles/impasto.md`
- No.12 **Urban Sketch · Pen & Wash** — `urban-sketch`｜《Where the Wind Went》0:33
  - A sketchbook page drawn on location: fine sepia fineliner lines that wobble, overshoot and never quite close, with loose transparent watercolour dropped on top. The colour sits slightly off the lines, spills over them, and dissolves into cream cold-press paper at the page edge.
  - 完整指南：`references/styles/urban-sketch.md`
- No.13 **Colored-Pencil Science Illustration** — `colored-pencil`｜《The Other Half》0:51
  - A real 3D cutaway world (ground, soil horizons, stones, buried structures, living things) redrawn every frame as a colored-pencil plate on toothed paper: four layers of pencil, a wobbling graphite contour, labels pencilled on cream paper tags. The camera can sink below the ground, and the drawing can be *drawn in* while you watch: horizons coloured in stroke by stroke, growing things drawn out from their base, fine lines spreading white over dark soil.
  - 完整指南：`references/styles/colored-pencil.md`

### 03 Sketch & Board（速写板书）
Drawn while it is explained: whiteboard, chalk, marker, sketch notes and stick figures.

- No.14 **One-line Drawing** — `one-line`｜《The Line That Never Lifted》0:48
  - A single ink line that never leaves the paper. Everything on screen is that one line being drawn; scenes don't cut, they morph.
  - 完整指南：`references/styles/one-line.md`
- No.15 **Whiteboard Explainer** — `whiteboard`｜《Einstein in Your Pocket》1:51
  - An explainer drawn live on one glossy dry-erase board: single-line handwriting that is actually *written* stroke by stroke, floating markers with no hand, magnets that can move, an eraser that can rewind, and a camera that travels across the board instead of cutting.
  - 完整指南：`references/styles/whiteboard.md`
- No.16 **Chalkboard** — `chalkboard`｜《The Story of Chinese Characters》0:49
  - A real classroom blackboard on which chalk writes itself, stroke by stroke in true stroke order, with no hand, no chalk stick and no eraser in sight. One idea is taught the way a teacher does it: write what people think, wipe it with one pass, write what is true in the same place.
  - 完整指南：`references/styles/chalkboard.md`
- No.17 **Sketchnote** — `sketchnote`｜《How Bees Make Honey》0:51
  - One page of visual notes on dot-grid paper, drawn while you watch: a black fineliner writes and draws, a grey marker gives volume and shadow, one yellow marker carries the single thing that matters. Banners, rounded boxes, fat arrows, icons and hand lettering grow stroke by stroke; the camera rides the pen across the page and ends by pulling back until the whole page reads as a poster.
  - 完整指南：`references/styles/sketchnote.md`
- No.18 **Stick-figure Explainer** — `stick-explainer`｜《Six Hands Away》0:52
  - Plain stick people on warm paper, one accent colour, and a logic you can watch: people stand on a "system line", react to each other, and hold hands. A held hand is not two arms touching but one continuous curve from one shoulder to the next, so a crowd can join into a line, a ring or a shape, and a red pulse can run through all of them.
  - 完整指南：`references/styles/stick-explainer.md`
- No.19 **Tablet Sketch Explainer** — `ipad-sketch`｜《From Cherry to Cup》0:51
  - The whole frame is a cream drawing canvas on a tablet, seen while someone draws and explains: grainy pencil lines go down first, flat colour blocks come after, shifted off the line and not quite filled, and the canvas itself is pinched, panned and turned between ideas.
  - 完整指南：`references/styles/ipad-sketch.md`
- No.20 **Marker on Paper** — `marker-paper`｜《How Far Can You See?》0:52
  - A pad of matte white paper and one bullet-tip permanent marker in black, with a red and a blue marker for meaning only: blue is what we know, red is what we want. A problem is drawn, reasoned out and answered one sheet at a time, stroke by stroke, with no hand and no pen in sight. When a sheet is done it is pushed through or peeled away and the next one begins.
  - 完整指南：`references/styles/marker-paper.md`

### 04 Traditional Crafts（传统工艺）
Old crafts, their look and their pace: ink wash, shadow puppets, woodblocks, paper-cuts, stained glass, gold leaf.

- No.21 **Chinese Ink Wash** — `ink-wash`｜《The Swordsman and the River》0:48
  - Xieyi ink painting on rice paper, animated: blank paper is space, one brushstroke is a mountain, a wave, a gesture or a cut.
  - 完整指南：`references/styles/ink-wash.md`
- No.22 **Shadow Puppetry** — `shadow-puppet`｜《Hou Yi Shoots the Suns》0:54
  - Chinese shadow theatre: translucent dyed-hide puppets, carved like lace, pressed against a cotton screen and lit from behind by oil lamps.
  - 完整指南：`references/styles/shadow-puppet.md`
- No.23 **Ukiyo-e** — `ukiyoe`｜《Toward the Mountain》0:44
  - Edo-period woodblock prints brought to life: flat colour blocks, carved ink lines, bokashi skies, paper you can feel, and a camera that moves over the print like an unrolling handscroll.
  - 完整指南：`references/styles/ukiyoe.md`
- No.24 **Red Paper-cut** — `papercut-red`｜《Nian Comes to Town》0:49
  - Chinese window-flower paper-cuts brought to life: jointed red cut-outs on paper grounds, where the cut *is* the drawing and the holes are where the light gets in.
  - 完整指南：`references/styles/papercut-red.md`
- No.25 **Paper-cut Lightbox** — `paper-lantern`｜《The Last Night Train》0:51
  - A layered paper-cut shadow box (纸雕灯) lit from behind: 6–9 sheets of cut card stacked in a shallow box, a warm light glowing through the paper, windows and moons burning through holes, soft shadows falling from each layer onto the next. The camera is a macro lens inside a lamp: it can show the box, or let the paper scenery fill the whole screen.
  - 完整指南：`references/styles/paper-lantern.md`
- No.26 **Stained Glass** — `stained-glass`｜《The Dragon of the East Window》0:57
  - A medieval stained-glass window seen from inside a dark stone hall, alive only where the sun touches it: light is the clock, the camera and the story.
  - 完整指南：`references/styles/stained-glass.md`
- No.27 **Gilded Illumination** — `gilded-illumination`｜《Borrowed Light》0:47
  - The whole frame is one gilded miniature painting, and the story happens inside it: flat mineral pigments inside firm ink outlines, white-lead highlights and dots, and real gold leaf (laid in squares, with seams, burnished) that only shines when a light inside the picture moves across it. No book, no page, no desk: the picture fills the screen edge to edge, and at the end it can be revealed as one whole painting inside its own border.
  - 完整指南：`references/styles/gilded-illumination.md`

### 05 Print & Printmaking（印刷版画）
Ink pressed into paper: risograph, halftone, woodcut, engraving, screen print, collage.

- No.28 **Risograph Print** — `risograph`｜《Sunday Ride》0:40
  - Animation that looks printed, frame by frame, on a stencil duplicator: two or three translucent spot inks overprinted on warm paper, halftone dots, ink grain, and plates that never quite line up.
  - 完整指南：`references/styles/risograph.md`
- No.29 **Halftone Dossier** — `halftone-dossier`｜《Case File: Chubby》0:30
  - A retro print case file: cream archive paper, overprinted halftone dots in a few flat inks, huge heavy headlines with misregistered shadows, rubber stamps that slam, and thick-outlined characters. The film is a file that is read out one exhibit at a time.
  - 完整指南：`references/styles/halftone-dossier.md`
- No.30 **Woodcut Print** — `woodcut`｜《The Bell Founder》0:59
  - A relief print that carves itself: every frame is a black wood block, and light only exists where a knife has cut it away. One colour at most, and only for the thing that burns.
  - 完整指南：`references/styles/woodcut.md`
- No.31 **Copperplate Engraving** — `engraving`｜《The Honeybee, Plate VII》0:40
  - An intaglio plate that engraves itself: a burin cuts swelling lines into copper, a proof is pulled, and the figure builds up — outline, hatching, cross-hatching — until engraved lettering, magnified details and a hand-laid wash make a finished plate.
  - 完整指南：`references/styles/engraving.md`
- No.32 **Silkscreen Travel Poster** — `silkscreen-poster`｜《The Long Way Home》0:50
  - Opaque, hard-edged flat inks pulled one colour at a time through a screen: 4–6 inks per poster, stepped colour bands instead of gradients, thin paper-white gaps where the registration slips. Information is revealed the way the print is made: one layer, one beat.
  - 完整指南：`references/styles/silkscreen-poster.md`
- No.33 **Scratchboard Long Take** — `printed-long-take`｜《Thirty-Three Cranes》1:00
  - A three-dimensional world rendered as a scratchboard print, ink and paper with one red, crossed by one unbroken camera move. Depth, weather and light are all cut lines; the camera travels through the print instead of the print being turned page by page.
  - 完整指南：`references/styles/printed-long-take.md`
- No.34 **Pop Art** — `pop-art`｜《The Same Banana》0:52
  - Sixties screen-print and pop-art poster language used to tell something: Ben-Day dots fixed to the paper, heavy black key lines, flat red, yellow and blue, plates that never quite register. Every frame is one whole printed poster; the camera pushes into the dots, pulls back to the wall of prints, and moves through the shapes of the print itself.
  - 完整指南：`references/styles/pop-art.md`
- No.35 **Vintage Engraving Collage** — `vintage-collage`｜《The Inverted Jenny》0:52
  - A magazine collage made on a paper table: public-domain engravings, stamps, old photographs and printed ephemera are cut out with a white paper margin and laid over torn sheets of flat colour, and the pieces move like cut-out animation, on twos, with paper thickness and real shadows. Numbers are drawn as our own "data engravings": engraved lines that swell with the value.
  - 完整指南：`references/styles/vintage-collage.md`

### 06 Graphic & Type（平面排版）
Flat shapes and type take the lead: Swiss grids, title sequences, pictograms, silhouettes.

- No.36 **Swiss Motion Graphics** — `swiss-motion`｜《Five Rules for a Poster》0:44
  - International Typographic Style in motion: a modular grid, one typeface, one signal colour, and movement as exact as a printing press.
  - 完整指南：`references/styles/swiss-motion.md`
- No.37 **60s Spy Title Sequence** — `spy-titles`｜《The Velvet Cipher》0:44
  - A cut-paper, four-ink opening title sequence for a film that never existed: silhouettes move through sets built out of the credits themselves, every brass stab is a cut, and a title is assembled from the pieces.
  - 完整指南：`references/styles/spy-titles.md`
- No.38 **Art Deco** — `art-deco`｜《Midnight at the Starlight Hotel》0:58
  - Black lacquer, engraved gold line and airbrushed geometry: a 1930s poster that moves. Every composition has a centre axis, transitions open or close along it, and light arrives as bulbs switching on one by one.
  - 完整指南：`references/styles/art-deco.md`
- No.39 **Pictogram Motion** — `pictogram-motion`｜《Left Behind》0:50
  - A beat-locked film built from three things only: a **square-grid "core graphic"** of circles, half-discs and tiny patterned cells whose rows slide past each other; **geometric pictograms** (objects, vehicles, weather, signs, and a disc-headed figure when one is needed) made of round-capped bars, discs and capsules; and **bold bilingual type** that slides up out of masks. Every cut lands on a drum hit.
  - 完整指南：`references/styles/pictogram-motion.md`
- No.40 **Bauhaus Shapes** — `bauhaus-shapes`｜《COMPOUND》0:52
  - An explainer told only with circles, squares, triangles, arcs and straight lines, set in opaque colour on a light, matte paper. Every shape is a quantity drawn to scale (area is the amount), the shapes are the characters, and type only names them. A thin construction grid lays out each scene before anything lands, and folds away when it is done.
  - 完整指南：`references/styles/bauhaus-shapes.md`
- No.41 **Scale Zoom Explainer** — `flat-space-explainer`｜《The Long Way Down》0:52
  - Solid flat shapes on a deep night-blue ground, each with one shade step and hard-edged ring "glows", drawn to true scale inside each frame, guided by a small character who is the camera's own lens. A continuous change of scale carries the viewer through orders of magnitude while a scale ribbon in the corner reads the field of view.
  - 完整指南：`references/styles/flat-space-explainer.md`
- No.42 **Text Flash Cuts** — `text-flash-cuts`｜《Behind You》0:46
  - Avant-garde TV anime in the manner of the early-2000s "text frame" school: full-screen heavy Mincho title cards cut in for two to nine frames, architecture reduced to symbolic geometry, a red-black-white palette, characters as silhouettes or extreme close-ups, and the signature over-the-shoulder head tilt. Painted characters come from image generation; everything else (cards, buildings, rain, cuts, inversions) is code.
  - 完整指南：`references/styles/text-flash-cuts.md`
- No.43 **Silhouette Rhythm** — `silhouette-rhythm`｜《Half a Beat》0:49
  - Pure black silhouettes against a saturated sunset, changing pose on every beat; on the key beat everything freezes and only the sky keeps moving. The water is the second canvas: reflections, ripples and back-lit droplets.
  - 完整指南：`references/styles/silhouette-rhythm.md`

### 07 Line Diagrams（线稿图解）
Clean line drawings that show how things work: blueprints, cutaways, manuals, exploded views.

- No.44 **Blueprint** — `blueprint`｜《Patent Pending: The Cloud Catcher》0:47
  - Engineering drawings that come alive on a sheet of cyanotype paper: white technical line work on Prussian blue, drawn in drafting order, with annotations that move.
  - 完整指南：`references/styles/blueprint.md`
- No.45 **Isometric Infographic** — `iso-infographic`｜《From Bean to Cup》0:59
  - A system diagram comes alive: an isometric diorama of flat three-tone blocks, thin ink labels and Isotype numbers, where things open up to show their insides and the numbers are drawn, not stated.
  - 完整指南：`references/styles/iso-infographic.md`
- No.46 **Exploded Teardown** — `teardown`｜《21 Keys, Opened》0:39
  - A real product, built from its own engineering files (CAD, PCB layout, bill of materials), lit like a studio packshot and taken apart in front of the camera: the layers lift on one axis, the camera travels between them, every part is named with the numbers its files contain, and it closes again into one object.
  - 完整指南：`references/styles/teardown.md`
- No.47 **Line-Art Cutaway** — `hardcore-info`｜《Where Is Your Phone's Antenna?》0:52
  - A real-sized object, modelled in 3D and traced live into a black-line technical drawing on warm white paper: it turns, comes apart, is cut open and is flown into, while numbered leaders, dimension lines and section hatching stay attached to its parts. One single accent colour belongs to the one path the film explains (a signal, a current, an airflow).
  - 完整指南：`references/styles/hardcore-info.md`
- No.48 **Color-Coded Mechanism** — `precise-mechanism`｜《Three Systems Keep the Time》0:52
  - A real mechanism built in 3D and coloured like an anatomy plate: a pale ground, one flat colour per subsystem, the part being explained in a single accent. The machine runs truthfully (true ratios, true rates, true physics), and the camera cuts it open, explodes it by system and follows the force through it.
  - 完整指南：`references/styles/precise-mechanism.md`
- No.49 **Instruction Manual Art** — `instruction-manual`｜《Step Ten》0:51
  - The film is a printed assembly manual: one sheet of off-white paper, black line art in true isometric (45°), flat white parts, faceless people at real proportions, and the manual's own signs (step numbers, parts call-outs, dotted guide lines, flat arrows, magnifier circles, a do/don't box) telling the story. The view never turns; the camera only travels over the page.
  - 完整指南：`references/styles/instruction-manual.md`
- No.50 **Pen Plotter** — `pen-plotter`｜《8848.86》0:50
  - A pen plotter on a desk draws the subject one stroke at a time: real pens, real ink on paper, real machine motion. Maps, charts and lettering appear as polylines a gantry lays down, with pen changes at a rack, pen-up travel and pen-down ink, and the camera lives on the desk with the machine.
  - 完整指南：`references/styles/pen-plotter.md`
- No.51 **Assembly-Line Diagram** — `assembly-line-diagram`｜《The Disassembly Line》0:55
  - A process explained as a factory cut open in elevation: a silhouette (a body, a machine, a building, a city) is sliced like a doll's house into rooms on floors, each room a work station with a machine, a numbered plaque and tiny workers; coloured pipes carry the goods between them, and the colour of a pipe is the legend. The camera rides one piece of cargo through the whole line, and every station starts working the moment it arrives.
  - 完整指南：`references/styles/assembly-line-diagram.md`

### 08 Cartoons（卡通动画）
Characters in classic cartoon looks: 1930s rubber hose, 80s cel anime, sitcom toons, manga panels.

- No.52 **1930s Rubber Hose Cartoon** — `rubber-hose`｜《Coffee Cup Chase》0:50
  - Black-and-white hand-inked cartoons where every object is alive and swings to a hot jazz band.
  - 完整指南：`references/styles/rubber-hose.md`
- No.53 **80s Cel Anime** — `cel-anime-80s`｜《City Lights, 1987》0:59
  - Hand-painted cel animation from the golden age of Japanese OVAs, re-created in code: flat two-tone cels over airbrushed backgrounds, backlit neon, limited-animation timing, played back as a late-80s videotape on a CRT television.
  - 完整指南：`references/styles/cel-anime-80s.md`
- No.54 **Sci-Fi Sitcom Toon** — `scifi-toon`｜《Coffee Run》0:58
  - Adult-animation sci-fi sitcom: thick boiling outlines, flat colour, a duo whose reactions don't match, a glowing portal, and one palette per world.
  - 完整指南：`references/styles/scifi-toon.md`
- No.55 **Mid-century Cartoon** — `midcentury-toon`｜《Meet Pip》0:40
  - 1950s flat colour and limited animation for "follow along" films: colour printed a few pixels off its broken ink line, bodies that hold still while hands do the work, abstract colour-block rooms, a calm classroom narrator, and a cool-jazz combo.
  - 完整指南：`references/styles/midcentury-toon.md`
- No.56 **Comic History Cartoon** — `comic-history`｜《One Piece of Paper》0:51
  - Countries are paper puppets joined with brass split pins, standing on a map printed on paper; whoever takes a piece of land cuts a scrap of paper and slaps it onto the map. The whole film is one comic page on a table, a panel per moment, and the camera travels between the panels.
  - 完整指南：`references/styles/comic-history.md`
- No.57 **Manga Panels** — `manga-panels`｜《KOMA ONE: Thirty Frames a Second》0:48
  - A black-and-white Japanese manga page that moves: G-pen ink, screentone dots, one spot colour, panels that open on the beat, sound effects slammed in letter by letter, and a camera that travels across the paper and through the gutters. The panel is the cut.
  - 完整指南：`references/styles/manga-panels.md`

### 09 Games（电子游戏）
The look and rhythm of games: pixel RPGs, 2.5D pixel art, microgames, game shows.

- No.58 **16-bit Pixel RPG** — `pixel-rpg`｜《The Last Save Point》0:55
  - A short film that looks, sounds and *behaves* like a mid-90s console role-playing game: 320×180 pixels, a limited indexed palette, text boxes that type, menus, save files, chip music with echo.
  - 完整指南：`references/styles/pixel-rpg.md`
- No.59 **2.5D Pixel Art** — `hd-2d`｜《The Lampbearer》1:17
  - Hand-made pixel sprites standing like paper cut-outs inside a lit, fogged, fully 3D diorama, shot from a high three-quarter angle through a tilt-shift lens: a toy world where every lamp throws a real shadow.
  - 完整指南：`references/styles/hd-2d.md`
- No.60 **Microgame Frenzy** — `microgame`｜《Five-Second Astronaut》1:00
  - A rapid-fire party-game film: one command word, a few seconds, one action. Every microgame is drawn in a completely different art style, and the film keeps getting faster.
  - 完整指南：`references/styles/microgame.md`
- No.61 **Rhythm Game Show** — `game-show`｜《Rhythm of AI, 1997 → 2026》2:29
  - A rhythm-game variety show in flat vector: toy-like mascots with thick ink outlines on candy-coloured stripes and sunbursts, every hit landing on a fixed tempo grid, call-and-response patterns, and a judgement word when each round is won.
  - 完整指南：`references/styles/game-show.md`

### 10 Film & Tape（胶片录像）
The texture of a medium: silent film, VHS found footage, CRT terminals, scratched film, double exposure.

- No.62 **CRT ASCII Terminal** — `ascii-crt`｜《Tranquility.log》1:00
  - Everything on screen is a real character on a monospace grid, lit by the phosphor of an old monochrome CRT.
  - 完整指南：`references/styles/ascii-crt.md`
- No.63 **1920s Silent Film** — `silent-film`｜《The Runaway Loaf》0:54
  - An engraved-illustration silent film projected in a picture house: ink line and silver wash, a 4:3 print that flickers and weaves between velvet curtains, intertitles instead of voices, and a cinema pianist who plays every beat.
  - 完整指南：`references/styles/silent-film.md`
- No.64 **Liminal Found Footage** — `backrooms`｜《Night Shift Orientation》1:00
  - Camcorder tapes recovered from empty, endless, fluorescent-lit spaces. Rules instead of monsters.
  - 完整指南：`references/styles/backrooms.md`
- No.65 **Scratch Film** — `scratch-film`｜《The Night Climb》0:52
  - Direct animation: every picture looks scratched through black emulsion with a needle and tinted with transparent dye, redrawn by hand fifteen times a second and projected. Black is the ground; everything bright is a cut. Lines boil from drawing to drawing, light glows through every cut, colour lies in the grooves like dye.
  - 完整指南：`references/styles/scratch-film.md`
- No.66 **Double Exposure** — `double-exposure`｜《Mountains and Seas》0:51
  - A silhouette is a window. A dark animal shape from the first exposure holds a second photograph, the place that animal carries with it, while the world outside the shape is where it is now. Monochrome photographs, warm lamps as the only colour, and a camera that moves the outline and the world inside it at different speeds, so the window and the place slide past each other.
  - 完整指南：`references/styles/double-exposure.md`

### 11 Screens & Interfaces（屏幕界面）
Told on screens: keynotes, live apps, HUDs, spreadsheets, app cards on a tabletop.

- No.67 **Dark Tech Keynote** — `dark-keynote`｜《Room to Think》0:42
  - A software launch film where the interface itself is the star: near-black gradient, hairline grid, soft light, one brand accent, and UI that moves with snap-grid precision. Light reveals, one giant number, and a sound design that is as ordered as the pixels.
  - 完整指南：`references/styles/dark-keynote.md`
- No.68 **Mascot Screencast** — `living-screencast`｜《Clawd Moves In》0:59
  - A product walkthrough that looks like a real screen recording, where a low-resolution mascot lives inside a high-resolution interface and acts out what the software is doing.
  - 完整指南：`references/styles/living-screencast.md`
- No.69 **Sci-fi Hologram HUD** — `hologram-hud`｜《Volt · Spec Scan》0:39
  - An object is scanned into a glowing wireframe. Target boxes lock onto its parts; each opens in a local exploded view, a leader pulls out, and its number rolls from garbage glyphs into the real value. It may light up, once, into a solid hologram.
  - 完整指南：`references/styles/hologram-hud.md`
- No.70 **Tabletop App Flythrough** — `desktop-flythrough`｜《Before the Ding》1:00
  - App screens and tools lie on a sunlit desk as printed paper cards; small pixel characters, popped up into voxel toys, carry the work from card to card, while one unbroken camera flies after them, whips between stops and finally pulls back over the whole desk.
  - 完整指南：`references/styles/desktop-flythrough.md`
- No.71 **Spreadsheet Film** — `spreadsheet`｜《The Hidden Column》0:52
  - A whole film inside one spreadsheet window. Cells are the pixels, conditional formatting paints the pictures, the formula bar speaks the lines, and the camera is the sheet's own zoom and scroll. Every picture is made of numbers, and the picture turns out to be the answer.
  - 完整指南：`references/styles/spreadsheet.md`
- No.72 **1-bit Dither** — `one-bit-dither`｜《The Moon's Fax》0:50
  - A real 3D world shown with exactly two inks: every grey becomes a pattern of dots that is fixed to the surfaces, outlines come from depth and normal breaks, and printed things (fax prints, newspapers, labels) carry their own physical dots. The camera moves freely through it; the pattern never swims.
  - 完整指南：`references/styles/one-bit-dither.md`

### 12 Light & Lines（发光线条）
Pictures drawn in light: neon tubes, circuit traces, fireflies, flow lines, an oscilloscope beam.

- No.73 **Circuit Board** — `circuit-board`｜《Seven Milliseconds》1:00
  - The subject is drawn as a printed circuit board seen from straight above: the world is copper under green solder mask, routes are traces, places are pads, words are white silkscreen, and what flows (power, water, signals, goods) is light running along the copper. The camera rides that light and jumps between the scale of a map and the scale of a single component.
  - 完整指南：`references/styles/circuit-board.md`
- No.74 **Firefly Pointillism** — `firefly-pointillism`｜《Shine Back》0:51
  - Thousands of soft, breathing points of light on black make up the people, animals, grass, moon, rain and words. The points are never created or destroyed: they scatter, fly off and gather somewhere else as something new, and that is how this style tells a story. A moving pointillist painting, or a summer night of fireflies.
  - 完整指南：`references/styles/firefly-pointillism.md`
- No.75 **Flow-field Wind Lines** — `flow-field`｜《Typhoon Yagi over Qiongzhou》0:52
  - An invisible field — wind, current, traffic, any flow — made visible as thousands of thin ink streamlines engraved on warm paper, with darker strokes running along them at the local speed. The lines are computed from data or a physical model, never drawn by hand; they bend round coasts, mountains and objects, change colour as the magnitude crosses meaningful thresholds, and the camera travels over the printed world beneath them.
  - 完整指南：`references/styles/flow-field.md`
- No.76 **Oscilloscope Math** — `oscilloscope-math`｜《The Gibbs Phenomenon》0:51
  - Mathematics drawn by an electron beam on a phosphor screen: thin glowing green lines on near-black, a dotted graticule, monospace readouts and TeX formulas, every number on screen computed from the same values that draw the picture. The screen is a window onto a mathematical world larger than the frame, and the camera moves through it: it follows a point, dives into a corner, pulls back over a whole wave. Zooming is turning the instrument's knobs: the graticule refines and the TIME/DIV and V/DIV readouts change with the zoom.
  - 完整指南：`references/styles/oscilloscope-math.md`
- No.77 **Neon Tubes** — `neon-tubes`｜《Midnight Snack》0:48
  - Real neon signs on a rainy night street: bent glass tubes filled with gas on painted boards, striking with a flicker, lighting the wet walls and doubling in every puddle. The figures on the signs are alive: an animal or a mascot made of one bent tube per pose moves from sign to sign by switching, frame by frame, like an animated sign, and the street answers on the beat.
  - 完整指南：`references/styles/neon-tubes.md`

### 13 3D & Miniature（立体微缩）
Real 3D scenes and small worlds: bricks, pop-up books, tilt-shift towns, glass, dioramas.

- No.78 **Brick Toy** — `brick-toy`｜《Rocket from Spare Parts》0:54
  - Stop-motion toy-brick films shot like macro photography on a real desk: a world built from interlocking plastic bricks with round studs, animated a pose at a time.
  - 完整指南：`references/styles/brick-toy.md`
- No.79 **Paper Pop-up Book** — `paper-popup`｜《Pip's Paper Adventure》2:13
  - A pop-up book on a real desk becomes a stage: flat cut-paper actors with white borders perform in front of paper sets that spring up from the page, under real lamp light and a real macro lens.
  - 完整指南：`references/styles/paper-popup.md`
- No.80 **Tilt-Shift Miniature** — `tilt-shift`｜《Toy Town Rush Hour》0:38
  - A real-looking place photographed from high above with a tilted lens and a time-lapse camera, so the whole world reads as a tabletop model.
  - 完整指南：`references/styles/tilt-shift.md`
- No.81 **Low-poly Isometric Island** — `lowpoly-island`｜《The Island That Grew》0:53
  - A tiny faceted world seen through an orthographic isometric lens: everything is a geometric block, and everything that appears arrives with a bounce and a note.
  - 完整指南：`references/styles/lowpoly-island.md`
- No.82 **Glass Product Render** — `glass-product`｜《Aura — Hear the Light》0:32
  - Launch-film product rendering in transparent and frosted glass: a dark-field studio, strip-light sweeps, dispersion, caustics, light travelling inside the object, slow exploded views that snap shut on a downbeat.
  - 完整指南：`references/styles/glass-product.md`
- No.83 **Memphis Diorama** — `memphis-diorama`｜《Four Seasons in Pomelo Town》0:45
  - A place built as a tabletop model: on warm white paper an organic, grainy frame grows open, and inside it a small world in flat Memphis colours, ink outlines, hard purple shadows and tiny patterns, full of small motions under a slow camera. Calm, bright and warm; a place you watch, not a story you follow.
  - 完整指南：`references/styles/memphis-diorama.md`
- No.84 **Isometric People Scene** — `isometric-picture-book`｜《Seventy-Two Seats》1:00
  - A calm explainer of an everyday rule, set in one real place drawn in true isometric with flat colour: small faceless people seen from behind do the thing in order, while serif type lands on the ground, character by character, as if painted there. Whatever hides the action (a roof, a wall) is cut away or lifts off like a paper flap. The order of movement is the explanation.
  - 完整指南：`references/styles/isometric-picture-book.md`
- No.85 **Crayon World 3D** — `crayon-world`｜《The Butterfly》1:05
  - A whole world built in 3D and redrawn in wax crayon, by a child's hand, twelve times a second, while a camera moves through it: real depth and parallax, a flight or a walk in first person, and every frame still a crayon drawing on the same sheet of paper.
  - 完整指南：`references/styles/crayon-world.md`

### 14 Instruments & Evidence（仪器实证）
Seen through instruments: satellite, LiDAR, microscope, X-ray, thermal camera; every number sourced.

- No.86 **Satellite Briefing** — `satellite-briefing`｜《The Map Still Says Sea》0:38
  - Real satellite imagery of a real place, graded down to an analyst's grey, with thin white measurement lines drawn on the ground: a lock-on reticle, outlines, a range line, one reading. One continuous zoom built from stacked imagery plates carries the viewer from orbit to the ground and back, and time can run inside one locked frame.
  - 完整指南：`references/styles/satellite-briefing.md`
- No.87 **Engineering Briefing Board** — `briefing-board`｜《The Ship Decides》0:40
  - One real whiteboard wall, filmed: window light on enamel, ghosts of erased marker, frame and tray. Cut-out photographs of real things land on it with weight; tags, magnets, a ruler and stamps are pinned to it; marker ink draws itself in three colours with fixed meanings. The camera rides the lines from fact to fact and only at the end pulls back to show the whole briefing.
  - 完整指南：`references/styles/briefing-board.md`
- No.88 **LiDAR Survey** — `lidar-survey`｜《The Fields Under the Forest》0:40
  - Real airborne laser points of a real place, floating in the dark as a measured cloud; a scan line or a cutting plane passes through them and the points condense into a solid, raking-lit surface, which is then measured with hairline instruments. One designed camera move carries the whole film: the cloud is something you fly through, not a picture you look at.
  - 完整指南：`references/styles/lidar-survey.md`
- No.89 **Under the Microscope** — `microscope`｜《Measured Blue》0:40
  - Real, licence-clean microscopy of a real specimen, seen as it is, and one continuous change of scale that carries the viewer from the glass slide in the hand to a single cell. Focus breathes when the magnification changes, a focal plane sweeps when the camera lands, and every scale bar, field of view and reading comes from the image's own metadata.
  - 完整指南：`references/styles/microscope.md`
- No.90 **Archive Light Table** — `archive-lighttable`｜《Two Seconds Short》0:40
  - Real archive objects (glass negatives, slides, letters, telegrams, clippings, drawings) lie on a cool, backlit light table. A loupe comes down on one of them, and inside the glass the object comes alive: a negative turns positive, a line of type lights up, a number lifts off the page, a photograph opens into depth. Precise catalogue numbers, dates and readings are pinned to the objects. Clean, modern and quiet, with no vintage filter.
  - 完整指南：`references/styles/archive-lighttable.md`
- No.91 **Security X-ray** — `security-xray`｜《Night Shift at Lane 3》0:52
  - The film is seen through a baggage-screening console: objects are never shown, only their dual-energy X-ray image, where every material has its colour (organic orange, mixed green, metal blue, impenetrable black) and every outline comes from thickness, not from a drawing. The operator exists only as actions on the screen: a box dragged around an object, a zoom, a measurement, a material filter, a verdict.
  - 完整指南：`references/styles/security-xray.md`
- No.92 **Radar Sweep Documentary** — `dark-documentary`｜《Catching the Moon》0:52
  - The world is black until a scan passes. A plane of light sweeps across terrain, machines and rooms; what it has touched lights up, then settles into echoes (contour lines, range rings, wireframe edges) that slowly fade. Facts arrive as instrument readings: thin titles, small monospaced type, gauges and timelines written on by the same scan, placed beside the thing they describe.
  - 完整指南：`references/styles/dark-documentary.md`
- No.93 **Thermal Camera** — `thermal-camera`｜《A Building on a Winter Night》0:49
  - The film is seen through a radiometric thermal camera: a low-resolution, slightly noisy picture in an iron palette where brightness means temperature, with the camera's own instruments on screen (colour scale, spot meters, area boxes, isotherm, hot-spot tracker). A scan line or a split turns the ordinary night picture into heat, and every number on screen is read off the temperature image itself.
  - 完整指南：`references/styles/thermal-camera.md`

### 15 Data & Maps（数据地图）
Numbers and places made visible: charts, maps, physical data, models, simulations.

- No.94 **Data Storytelling** — `dataviz`｜《A Hundred Summers》0:50
  - A chart that tells a story: real data, drawn mark by mark on cream paper by a red–blue pencil, with handwritten notes pinned to the numbers. The chart itself is the camera, the rhythm and the plot.
  - 完整指南：`references/styles/dataviz.md`
- No.95 **Projection-Mapped Model** — `white-model`｜《How a Flattened City Grew Back》0:40
  - A pure white massing model of a real place stands on a plinth in a dark room, and a projector paints data onto it as light: one layer at a time, falling on the surfaces that face it, spilling a little past the plate. The model never changes; only the light on it does.
  - 完整指南：`references/styles/white-model.md`
- No.96 **Data Physicalization** — `data-physical`｜《Two Spirals》0:39
  - Real statistics built as real objects: every unit is a countable piece of material (a plate, a block, a coin, a bar) stacked to exact scale on a crafted base, shot like a product in a studio — soft key, long shadows, shallow depth of field, physically based materials. The camera reads a number at the edge of one plate, follows the data as it grows, and pulls back until the chart is an installation.
  - 完整指南：`references/styles/data-physical.md`
- No.97 **Transit Map** — `transit-map`｜《6 Kilometres》0:47
  - A metro schematic printed on a physical sheet: lines held to eight directions, white stops, black-outlined interchange capsules, water as a flat blue band. The network is drawn on by glowing pen tips while a real perspective camera moves over the paper: it rides a tip, drops low where a line dives under water, pulls back through levels of detail and sweeps across the densest knot at a low angle with a shallow focus.
  - 完整指南：`references/styles/transit-map.md`
- No.98 **3D Map Explainer** — `map-explainer`｜《Strait of Hormuz》0:52
  - Real elevation and real imagery built into a three-dimensional map with the vertical exaggerated, lit by one warm, low sun; a sea coloured by its real depth; and over it a layer of data that glows, flows and lights up along true geography: routes, lanes, measurements, pillars. One camera falls from space into the place, flies over it, cuts it open, and climbs back out.
  - 完整指南：`references/styles/map-explainer.md`
- No.99 **Blob Simulation** — `pip-simulation`｜《Is Faster Better?》0:52
  - A crowd of small flocked characters, the Pips, runs a real simulation on a warm paper lab board: evolution, games, epidemics, queues, markets. The rules are written in code, the outcome is computed, and the result is shown with the Pips themselves: they are the data points, and at the end they line up into the chart.
  - 完整指南：`references/styles/pip-simulation.md`

## 挑選速查

- 解釋原理／教學：Whiteboard Explainer、Chalkboard、Sketchnote、Stick-figure、Tablet Sketch、Exploded Teardown、Isometric Infographic、Scale Zoom Explainer
- 新聞／紀實／資料：Caption News、Broadcast News Package、Data Storytelling、Transit Map、3D Map Explainer、Satellite Briefing
- 硬體／工程／產品：Blueprint、Line-Art Cutaway、Glass Product Render、Dark Tech Keynote、Instruction Manual Art
- 兒童／溫暖敘事：Crayon Picture Book、Watercolor Brush、Paper Pop-up Book、Brick Toy、Mid-century Cartoon
- 東方傳統題材：Chinese Ink Wash、Shadow Puppetry、Red Paper-cut、Ukiyo-e、Paper-cut Lightbox
- 復古／氛圍：1920s Silent Film、Scratch Film、VHS Liminal Found Footage、Art Deco、60s Spy Title Sequence
- 遊戲感／節奏：16-bit Pixel RPG、Microgame Frenzy、Rhythm Game Show、Text Flash Cuts

## 備註

此 skill 內容取自首頁（99 風格目錄與使用流程）與官方 repo 的 99 份 STYLE.md（原文複製於 `references/styles/`，授權 CC BY-NC 4.0，© Lemomo／LemoLab，來源 https://github.com/lemomo-ai/lemo-opuscar）。各風格規則以該檔原文為準，不要憑空編造；DEMO.md（示範片製作細節）未收錄，可到 repo `styles/<slug>/DEMO.md` 讀取。
