# 《喋血街头》AI 提示词汇总

> **图像生成器：Gemini。关键规则：精灵表统一写 `1024x1040 pixel art sprite sheet`，Gemini 对此尺寸最稳定，几乎 100% 输出 1024×1040。写其他尺寸（如 1024×1280）会偏移到不可预测的输出。内部格子数（4×4 / 4×5 / 4×6）在 prompt 里声明行列数即可，不用写每帧像素。**

---

## 一、主角空手站立（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.
Unarmed, hands at sides, neutral standing pose.

Row 1 (top): stand facing UP (rear view, back of jacket visible, holster on right hip, short legs, body taller than legs), 1 idle frame,
Row 2: stand facing DOWN (front view, face and chest fully visible, hands at sides, short legs, body taller than legs), 1 idle frame,
Row 3: stand facing RIGHT (right profile, side view, holster clearly visible on right hip, short legs, body taller than legs), 1 idle frame,
Row 4 (bottom): stand facing DOWN-RIGHT (diagonal toward bottom-right, body at 45° angle, short legs, body taller than legs), 1 idle frame.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。徒手无武器，双手自然垂于两侧，中立站立姿态。行1（顶行）向上站立（背面，夹克背面可见，枪套在右腰，短腿，身体比腿长），1帧待机；行2向下站立（正面，面部和胸部完全可见，双手垂于两侧，短腿，身体比腿长），1帧待机；行3向右站立（右侧影，侧面可见，枪套清晰可见于右腰，短腿，身体比腿长），1帧待机；行4（底行）向右下站立（斜向右下，身体呈45°，短腿，身体比腿长下），1帧待机。

---

## 二、主角空手行走（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), EXACTLY 4 frames per row, same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.
Unarmed, hands swinging naturally at sides, body slightly leaned forward in walking motion.

Row 1 (top): walk facing UP (rear view, keep overall character height compact so feet fit in frame), 4 frame walk cycle: frame1 - left foot forward, frame2 - feet together, frame3 - right foot forward, frame4 - feet together.
Row 2: walk facing DOWN (front view), 4 frame walk cycle: frame1 - right foot forward, frame2 - feet together, frame3 - left foot forward, frame4 - feet together.
Row 3: walk facing RIGHT (right profile, holster visible), 4 frame walk cycle: frame1 - right foot forward legs apart, frame2 - feet together, frame3 - left foot forward legs apart, frame4 - feet together.
Row 4 (bottom): walk facing DOWN-RIGHT (diagonal), 4 frame walk cycle: frame1 - right foot diagonally forward legs apart, frame2 - feet together, frame3 - left foot diagonally forward legs apart, frame4 - feet together.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），每行严格4帧，全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。徒手无武器，双手自然摆动，身体微前倾呈行走动态。行1（顶行）向上行走（背面，保持整体高度紧凑确保脚不被裁），4帧行走循环：帧1左脚前迈，帧2双脚并拢，帧3右脚前迈，帧4双脚并拢。行2向下行走（正面），4帧行走循环：帧1右脚前迈，帧2双脚并拢，帧3左脚前迈，帧4双脚并拢。行3向右行走（右侧影，枪套可见），4帧行走循环：帧1右脚前迈双腿分开，帧2双脚并拢，帧3左脚前迈双腿分开，帧4双脚并拢。行4（底行）向右下行走（斜向下），4帧行走循环：帧1右脚斜向前迈双腿分开，帧2双脚并拢，帧3左脚斜向前迈双腿分开，帧4双脚并拢。

---

## 二、帮派分子（拉丁裔）

**EN:**
```
192x196 pixel art sprite sheet, same character in all frames,
top-down 45-degree view, NES limited palette,
solid magenta background (RGB 255,0,255), clean hard edges,
5 frames per row, 4px magenta gap between frames.

Latino male gang member, shaved head with black bandana,
white tank top, baggy dark jeans, black sneakers, gold chain,
2-heads-tall, muscular lean build.
```

**ZH:**
> 192×196像素精灵序列帧表，斜45度顶视角，同角色全部帧，NES红白机配色，品红纯色背景（RGB 255,0,255），硬像素边缘，每行4帧4px间隔。拉丁裔男性帮派分子，光头戴黑色印花头巾，白色背心，宽松深色牛仔裤，黑色帆布鞋，金色项链，二头身，精瘦肌肉体型。

---

## 三、警察

**EN:**
```
192x196 pixel art sprite sheet, same character in all frames,
top-down 45-degree view, NES limited palette,
solid magenta background (RGB 255,0,255), clean hard edges,
4 frames per row, 4px magenta gap.

Uniformed police officer, Caucasian male, short brown hair,
navy blue short-sleeve uniform shirt, silver badge on left chest,
black tactical belt with holstered sidearm and radio,
navy blue uniform pants with yellow stripe down each leg,
black polished boots, stocky athletic build.
```

**ZH:**
> 192×196像素精灵序列帧表，斜45度顶视角，同角色全部帧，NES红白机配色，品红纯色背景（RGB 255,0,255），硬像素边缘，每行4帧4px间隔。制服警官，白人男性，棕色短发，藏蓝色短袖警服，左胸银色徽章，黑色战术腰带挂枪套和对讲机，藏蓝警裤黄竖条纹，黑色抛光警靴，敦实健壮体型。

---

## 四、纯路面背景（无建筑，用于上覆独立建筑 Sprite）

**EN:**
```
1376x768 pixel art, 2.5D street ground view, front view flat 
NES limited palette, clean hard pixel edges, no anti-aliasing, no gradient.

Top 384 pixels (exactly the upper half): solid magenta background (RGB 255,0,255) only.
Completely empty, no buildings, no sky, no clouds, no architecture of any kind.
This magenta zone is reserved for placing separate building sprites later.

Bottom 384 pixels (exactly the lower half): road and sidewalk area:
- Upper 128 pixels of this bottom half (y=384 to y=512): clean grey concrete sidewalk,
  flat smooth surface running entire width edge to edge,
  small details: a red fire hydrant near curb, a green metal trash can,
  a grey parking meter, subtle cracks and darker patches in the concrete.
- Lower 256 pixels (y=512 to y=768): dark grey asphalt road surface,
  white dashed center line running horizontally across the full width,
  solid yellow curb line along the sidewalk edge boundary,
  slight oil stains and tire marks on the asphalt.
```

**ZH:**
> 1376×768像素，2.5D街景地面视角，NES红白机配色，硬像素边缘，无抗锯齿无渐变。上半384像素：纯品红背景(255,0,255)，完全空白，无建筑无天空无云无任何建筑结构，品红区域预留给单独的建筑精灵。下半384像素：路边区域——此下半的上128像素(y=384至y=512)：干净灰色混凝土人行道，平坦整宽，小型细节包括路缘旁红色消防栓、绿色金属垃圾桶、灰色停车收费表、混凝土细微裂缝与深色修补痕迹；下256像素(y=512至y=768)：深灰柏油路面，全宽白色虚线车道中线，人行道边界实心黄色路缘线，路面细微油渍与轮胎痕迹。

---

## 四B、T字三叉路口（1376×768，品红背景，用于拼接地图形路网）

**EN:**
```
1376x768 pixel art, 2.5D T-junction street intersection, top-down view flat 
NES limited palette, clean hard pixel edges, no anti-aliasing, no gradient,
solid magenta background (RGB 255,0,255) only where there are no buildings,
designed to tile seamlessly with 1376x768 horizontal street pieces.

This is a T-shaped three-way intersection:
- Bottom 256 pixels (y=512 to y=768): horizontal main road continues across full width,
  dark grey asphalt, white dashed center line, yellow curb line on the near side,
  this road is the through-road that connects to adjacent street pieces left and right.
- Middle section (y=256 to y=512): the intersection zone —
  the horizontal road continues across, AND a vertical road branches upward through the center,
  crosswalk stripes painted across both roads at the intersection,
  the upward road is about 1/3 the total width (centered), grey asphalt matching the main road,
  buildings begin to appear on both left and right sides of the upward road,
  traffic light poles at the intersection corners.
- Upper section (y=0 to y=256): the vertical road continues upward to the top edge,
  lined on both sides by 2-story building facades facing inward toward the road,
  left side: exactly ONE building — a 50s Googie style chrome diner,
  angled upswept roof, large plate glass windows, warm red neon sign,
  right side: exactly ONE building — a 70s Brutalist concrete store,
  narrow recessed windows, solid heavy presence, simple signage,
  narrow sidewalks along both sides of the vertical road,
  the vertical road exits cleanly at the top edge for tiling the next piece above.
```

**ZH:**
> 1376×768像素，2.5D T字三叉路口，顶视角NES红白机配色，硬像素边缘，无抗锯齿无渐变，建筑外区域品红纯色背景(255,0,255)，设计为与1376×768水平街道块无缝拼接。T形三叉路口——底部256像素(y=512至y=768)：横向主路全宽继续延伸，深灰柏油路，白色虚线车道中线，近侧黄色路缘线，此路为主干道左右连通邻接街道块；中部(y=256至y=512)：交汇区域——横向道路继续横穿，同时竖向道路从中央向上分叉，交叉口斑马线横跨两路，向上道路约占1/3总宽居中，灰色柏油与主路一致，路口两侧建筑开始在竖向道路左右出现，交叉口四角红绿灯杆；上部(y=0至y=256)：竖向道路继续延伸至顶边，两侧排列二层建筑立面朝内面向道路，左侧仅一栋建筑——50年代Googie风格镀铬餐馆，上翘斜屋顶，大平板玻璃窗，暖红霓虹招牌；右侧仅一栋建筑——70年代粗野主义混凝土店铺，窄凹窗，敦实厚重，简洁招牌；竖向道路两侧窄人行道，道路在上部边缘干净断口以便上方继续拼接。

## 五、贫民窟场景背景（1920×1080）

**EN:**
```
1920x1080 pixel art, 2.5D street front view, 
layout split 50/50 buildings top half road bottom half,
road area split 1/3 sidewalk 2/3 asphalt,
American slum district, buildings fill top half edge to edge,
no sky visible, all elements same proportional size no vanishing point,
NES limited palette, darker dirtier tones, clean hard pixels, no anti-aliasing.

Top 50%: crumbling building facades floor to top edge, two story height,
ground floor all equal height side by side:
- decayed 60s Googie diner with smashed angled roof and shattered plate glass,
- crumbling 70s Brutalist concrete storefront covered in graffiti tags,
- rotted 50s gas station with broken canopy, pumps removed, boarded kiosk,
- squatter tents with blue tarps and shopping carts beside a graffitied wall,
- cheap motel with cracked 60s turquoise stucco, flickering VACANCY pink neon,
- 70s concrete pawn shop with triple-barred windows and cash neon sign,
- windowless cinderblock bar, BAR green neon missing half its letters,
- chainlink fence topped with barbed wire, bent NO TRESPASSING sign.
Upper floors above: broken windows, peeling paint walls, boarded windows,
exposed brick patches, broken gutters, flat roof edge at very top.

Bottom 50%: road area, split horizontally into two:
Lower 2/3 (road): cracked dark asphalt, pothole puddles, broken concrete,
yellow curb line along sidewalk edge.
Upper 1/3 (sidewalk): cracked grey concrete sidewalk running whole width,
curb edge separating from road below.
```

**ZH:**
> 1920×1080像素，2.5D街景正面视角，画面上半建筑下半路边，路边部分上1/3人行道下2/3马路，美国贫民窟，建筑撑满上半部，看不到天空，，NES红白机配色，更深脏色调，硬像素边缘，无抗锯齿。上半50%：破建筑立面二层等高，底层并排——衰败60年代Googie餐馆斜顶破碎板玻璃尽碎、崩坏70年代粗野主义混凝土店面满墙涂鸦、废弃50年代加油站破顶棚油泵已拆板封收费亭、流浪帐篷蓝油布购物车靠涂鸦墙、破汽车旅馆60年代绿松石灰泥剥落VACANCY粉霓虹闪烁、70年代混凝土当铺三重铁栅窗现金霓虹残字、无窗煤渣砖酒馆BAR绿霓虹缺半不全、铁链围栏倒刺铁丝网段歪挂NO TRESPASSING牌。上层：破窗、掉漆墙面、木板封窗、外露红砖、破落水管、顶部平直屋檐。下半50%：路边区域，上1/3灰色裂混凝土人行道整宽，下2/3龟裂深灰柏油路坑洞积水黄色路缘线。

---

## 六、街头物件表（256×260，品红背景）

**EN:**
```
256x260 pixel art sprite sheet, top-down 45-degree view,
16 street objects, 4x4 grid, 4px gap,
solid magenta background (RGB 255,0,255), NES palette, clean hard edges.

Row 1: blue sedan parked (cols 1-2 wide), green dumpster (col 3), red fire hydrant (col 4)
Row 2: yellow taxi cab (cols 1-2 wide), newspaper vending machine (col 3), green street lamp (col 4)
Row 3: black police car with light bar (cols 1-2 wide), wooden park bench (col 3), cardboard boxes stack (col 4)
Row 4: grey metal trash can with lid (col 1), orange traffic cone (col 2), green public mailbox (col 3), storm drain grate (col 4)
```

**ZH:**
> 256×260像素精灵表，斜45度顶视角，16个街头物件，4×4排列，4px间隙，品红纯色背景（RGB 255,0,255），NES红白机配色，硬边缘。行1：蓝色轿车停靠（格1-2宽）、绿色大垃圾箱（格3）、红色消防栓（格4）。行2：黄色出租车（格1-2宽）、报纸自动售货机（格3）、绿色街灯柱（格4）。行3：黑警车带灯条（格1-2宽）、木制公园长椅（格3）、纸箱堆（格4）。行4：灰色金属垃圾桶带盖（格1）、橙色交通锥（格2）、绿色公共邮筒（格3）、雨水井格栅（格4）。

---

## 七、贫民窟物件表（256×260，品红背景）

**EN:**
```
256x260 pixel art sprite sheet, top-down 45-degree view,
16 slum objects, 4x4 grid, 4px gap,
solid magenta background (RGB 255,0,255), NES palette, darker tones, clean hard edges.

Row 1: rusty barrel with fire and smoke (col 1), overflowing green dumpster with bags (col 2), shopping cart tipped sideways (col 3), stained old mattress (col 4)
Row 2: beat-up sedan on cinder blocks no wheels (cols 1-2 wide), plastic milk crate pile (col 3), broken wooden pallet (col 4)
Row 3: oil drum on side leaking dark (col 1), cardboard shelter lean-to (col 2), stack of used tires (col 3), broken bicycle frame (col 4)
Row 4: scattered beer bottles on ground (col 1), dark stray dog sleeping curled (col 2), wooden vendor cart with umbrella (col 3), split black trash bags pile (col 4)
```

**ZH:**
> 256×260像素精灵表，斜45度顶视角，16个贫民窟物件，4×4排列，4px间隙，品红纯色背景(255,0,255)，NES红白机配色、偏脏偏暗色调，硬边缘。行1：生锈油桶烧着火冒烟（格1）、溢满绿色大垃圾箱挂垃圾袋（格2）、购物车侧翻倒地（格3）、肮脏旧床垫带污渍（格4）。行2：报废轿车架在煤渣砖上无轮子（格1-2宽）、塑料牛奶箱堆叠（格3）、破木托盘（格4）。行3：横倒油桶漏深色液体（格1）、纸板棚屋斜搭（格2）、旧轮胎堆（格3）、破自行车架（格4）。行4：地上散落啤酒瓶（格1）、黑色流浪狗蜷缩睡觉（格2）、木制小贩推车带遮阳伞（格3）、开裂黑色垃圾袋堆（格4）。

---

## 七B、人行道地砖 — 干净款（512×512，无缝平铺，品红背景）

**EN:**
```
512x512 pixel art, seamless tileable sidewalk texture set, top-down view,
4x4 grid (each tile 128x128), 4px magenta gap between tiles,
solid magenta background (RGB 255,0,255), NES limited palette,
clean hard pixel edges, no gradient, no anti-aliasing.

Clean urban concrete sidewalk tiles, 16 variations total:
Row 1 (4 tiles): plain smooth grey concrete, subtle texture variation, small expansion joint lines
Row 2 (4 tiles): same concrete with darker grout lines forming a subtle 2x2 grid pattern
Row 3 (4 tiles): concrete tiles with faint darker patches and slight weathering
Row 4 (4 tiles): border/edge tiles — top edge of each has a darker curb lip,
  bottom edge tiles have a subtle shadow from the raised curb

All tiles must tile seamlessly edge-to-edge horizontally and vertically
when placed in a TileMap grid. No buildings, no props, just the ground surface.
```

**ZH:**
> 512×512像素，无缝可平铺人行道纹理组，顶视角，4×4网格（每格128×128），格间4px品红间隙，品红纯色背景(255,0,255)，NES红白机配色，硬像素边缘无渐变无抗锯齿。整洁城市混凝土人行道砖，16种变体：行1（4格）——平滑灰色混凝土带细微纹理变化和伸缩缝；行2（4格）——同款混凝土加深色砖缝线形成2×2砖格纹；行3（4格）——混凝土砖带淡化深色斑块与微风化感；行4（4格）——边界/路缘格——每格上部带深色路缘边线，底部格带凸起路缘微阴影。所有格放入TileMap后必须水平垂直无缝拼接，无建筑无道具仅地面。

---

## 七C、人行道地砖 — 旧化款（512×512，无缝平铺，品红背景）

**EN:**
```
512x512 pixel art, seamless tileable sidewalk texture set, top-down view,
4x4 grid (each tile 128x128), 4px magenta gap,
solid magenta background (RGB 255,0,255), NES palette, darker tones, clean hard edges.

Weathered urban concrete sidewalk, 16 variations:
Row 1 (4 tiles): cracked grey concrete, spiderweb crack patterns, still flat
Row 2 (4 tiles): concrete with dark stains, oil spots, a few weed tufts in cracks
Row 3 (4 tiles): heavily cracked and patched — darker repair patches in slightly different grey
Row 4 (4 tiles): edge/curb tiles — chipped curb lip, weeds growing at edge, concrete spalling

All tiles seamless edge-to-edge for TileMap. Ground surface only, no props.
```

**ZH:**
> 512×512像素，无缝可平铺风化人行道纹理组，顶视角，4×4网格（每格128×128），4px品红间隙，品红纯色背景(255,0,255)，NES调色盘偏深色调，硬边缘。风化城市混凝土人行道，16种变体：行1（4格）——龟裂灰色混凝土蛛网状裂纹但仍平坦；行2（4格）——混凝土带深色污渍油斑裂缝中少量杂草；行3（4格）——严重开裂修补过的混凝土——深色修补补丁与周围灰度略不同；行4（4格）——边界/路缘格——崩口路缘边缝中长草混凝土剥落。所有格用于TileMap水平垂直无缝拼接，仅地面无道具。

---

## 七D、草地纹理（512×512，无缝平铺，品红背景）

**EN:**
```
512x512 pixel art, seamless tileable grass ground texture set, top-down view,
4x4 grid (each tile 128x128), 4px magenta gap,
solid magenta background (RGB 255,0,255), NES limited palette,
clean hard pixel edges, no gradient, no anti-aliasing.

Green lawn grass, 16 variations for natural-looking tiling:
Row 1 (4 tiles): medium green mowed lawn, uniform short grass blades, subtle pixel noise
Row 2 (4 tiles): slightly lighter green grass, small darker patches, a few tiny white daisy dots
Row 3 (4 tiles): darker green longer grass, slightly tufted texture, uneven blade lengths
Row 4 (4 tiles): grass-to-dirt transition — each tile has grass on top fading to bare dirt at bottom,
  for blending grass edges into paths, gradual transition

All tiles must tile seamlessly in all directions for TileMap.
Natural organic variation, no obvious repeating grid pattern visible.
```

**ZH:**
> 512×512像素，无缝可平铺草地纹理组，顶视角，4×4网格（每格128×128），4px品红间隙，品红纯色背景(255,0,255)，NES红白机配色，硬像素边缘无渐变无抗锯齿。绿色草坪，16种变体自然平铺：行1（4格）——中绿修剪草坪均匀短草叶细微像素噪声；行2（4格）——略浅绿草带小深色斑块少量白色雏菊点；行3（4格）——深绿长草微丛质感叶片长短不一；行4（4格）——草地向裸土过渡——每格上部为草向下渐变为裸土用于边缘过渡。所有格必须四面无缝平铺，有机变化无可见重复网格纹。

---

## 七D2、泥路纹理（512×512，无缝平铺，品红背景）

**EN:**
```
512x512 pixel art, seamless tileable dirt path texture set, top-down view,
4x4 grid (each tile 128x128), 4px magenta gap,
solid magenta background (RGB 255,0,255), NES limited palette,
clean hard pixel edges, no gradient, no anti-aliasing.

Well-trodden dirt footpath, 16 variations for natural winding paths:
Row 1 (4 tiles): packed light brown dirt, even surface, small pebbles, light footprint marks
Row 2 (4 tiles): slightly darker dirt, wheel ruts and deeper footprint depressions,
  a few scattered fallen leaves
Row 3 (4 tiles): dirt with scattered patches of short trampled grass at edges,
  path center worn bare, transition zone tiles
Row 4 (4 tiles): dirt-to-grass edge transition — top half packed dirt,
  bottom half short green grass, gradual blend, for path borders meeting lawn

All tiles seamless for TileMap in all directions.
Designed for natural winding paths through grassy areas, not urban paved roads.
```

**ZH:**
> 512×512像素，无缝可平铺泥路纹理组，顶视角，4×4网格（每格128×128），4px品红间隙，品红纯色背景(255,0,255)，NES红白机配色，硬像素边缘无渐变无抗锯齿。踩实的泥土步道，16种变体用于自然弯曲小路：行1（4格）——压实浅棕色泥土表面均匀带小石子轻微脚印痕；行2（4格）——略深色泥土带车辙和较深脚印凹痕散落枯叶；行3（4格）——泥土边缘散布零星踩扁短草斑块路中央踩秃，过渡区域格；行4（4格）——泥路到草地边缘过渡——上半格压实泥土下半格短绿草渐变融合用于路径边界衔接草坪。所有格四面无缝平铺，设计用于草坪区域走出的弯曲自然小径而非城市铺装路面。

---

## 七E、行道树（256×520，4棵单独树，品红背景）

**EN:**
```
256x520 pixel art sprite sheet, trees for street decoration, top-down 45-degree view,
4 columns x 1 row, 4px magenta gap,
solid magenta background (RGB 255,0,255), NES limited palette, clean hard edges.

4 different street trees, each about 200px tall, planted in sidewalk:
Col 1: mature oak tree — broad rounded dark green canopy, brown trunk, small shadow at base,
  tree pit with dark soil visible at base
Col 2: maple tree — slightly taller, orange-tinted dark green canopy (autumn hint),
  narrow grey trunk, metal tree grate at base
Col 3: young street tree — smaller, lighter green canopy, thin brown trunk,
  supported by two wooden stakes and green ties, fresh soil mound at base
Col 4: dead bare tree — twisted bare branches, no leaves, dark grey-brown trunk,
  cracked sidewalk around the broken tree pit, spooky silhouette
```

**ZH:**
> 256×520像素精灵表，行道树用于街景装饰，斜45度顶视角，4列×1行，4px品红间隙，品红纯色背景(255,0,255)，NES红白机配色，硬边缘。4种不同行道树植于人行道，每棵约200px高：第1列——成熟橡树宽阔浑圆深绿树冠棕树干根部小阴影带树坑深色泥土；第2列——枫树略高橙色调深绿树冠（微秋意）窄灰树干根部金属树篦；第3列——幼年行道树较小淡绿树冠细棕树干两根木桩绿绳支撑根部新土堆；第4列——枯死秃树扭曲光秃枝条无叶深灰棕树干根部人行道龟裂围绕破裂树坑，阴森剪影。

---

## 七F、街边设施（256×260，16个物件，品红背景）

**EN:**
```
256x260 pixel art sprite sheet, 16 street furniture objects, 2.5D top-down perspective, looking down from above — upper part appears larger (close to camera), lower part smaller (farther from camera), no side view, wide at top narrow at bottom,
4x4 grid, 4px magenta gap, solid magenta background (RGB 255,0,255),
NES limited palette, clean hard edges.

Row 1: wooden park bench (col 1), metal bus stop shelter with glass panels (col 2),
  green public mailbox (col 3), blue newspaper vending machine (col 4)
Row 2: red fire hydrant (col 1), grey parking meter on pole (col 2),
  wooden picnic table (cols 3-4 wide, fills two cells)
Row 3: green metal trash can with domed lid (col 1), orange traffic cone (col 2),
  metal bike rack with two bikes locked (cols 3-4 wide)
Row 4: square concrete planter with flowers (col 1), wooden telephone pole with wires (col 2),
  white vending machine glowing (col 3), metal storm drain grate in ground (col 4)
```

**ZH:**
> 256×260像素精灵表，16个街边设施物件，斜45度顶视角，4×4排列，4px品红间隙，品红纯色背景(255,0,255)，NES红白机配色，硬边缘。行1：木制公园长椅（格1）、金属公交候车亭带玻璃面板（格2）、绿色公共邮筒（格3）、蓝色报纸自动售货机（格4）。行2：红色消防栓（格1）、灰色杆式停车收费表（格2）、木制野餐桌（格3-4宽占两格）。行3：绿色金属垃圾桶带圆顶盖（格1）、橙色交通锥（格2）、金属自行车架锁两辆自行车（格3-4宽）。行4：方形混凝土花槽栽花（格1）、木质电线杆带线（格2）、白色自动售货机发光（格3）、金属雨水井格栅镶地面（格4）。

---

## 八、血池贴图

**EN:**
> 32x16 pixel art, dark red blood pool splatter, irregular organic shape, semi-transparent, dark crimson and maroon tones, NES palette.

---

## 九：8方向精灵提示词（未使用，备用）

参考 docs/superpowers/specs/2026-05-12-street-shooting-game-design.md 中完整提示词。

---

## 十、主角换弹（192×196，4×4网格）

**EN:**
```
192x196 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.

Row 1 (top): pistol reload facing DOWN (front view), 4 frames —
frame1: gun lowered toward waist, frame2: empty magazine drops,
frame3: fresh magazine inserted, frame4: slide racked ready to fire,
Row 2: pistol reload facing UP (rear view), 4 frames same sequence as row 1,
Row 3: pistol reload facing LEFT (left profile), 4 frames same sequence as row 1,
Row 4 (bottom): pistol reload facing RIGHT (right profile), 4 frames same sequence as row 1.
```

## 十一、路灯（256×260，品红背景，城市物件）

**EN:**
```
256x260 pixel art, single modern street lamp object,
2.5D top-down oblique view, NES limited palette,
solid magenta background (RGB 255,0,255), clean hard pixel edges, no gradient.

Modern urban street lamp, dark grey aluminum pole,
straight slim tapered cylinder widening slightly at base,
flat rectangular LED panel head at top angled slightly downward,
panel emits cool white-blue light,
two thin horizontal arms extend from pole for mounting,
small access panel with bolts near base,
concrete anchor base with four visible bolt caps,
pole height about 180px, LED panel about 35x15px.
```

**ZH:**
> 256×260 像素，单个现代路灯物件，2.5D 斜顶视角，NES 红白机配色，品红纯色背景(255,0,255)，硬像素边缘无渐变。现代城市路灯，深灰色铝合金灯杆，细直微锥形杆身底部略粗，顶部扁平矩形 LED 灯头略微向下倾斜，发出冷白蓝光，灯杆两侧伸出两根细横臂安装灯头，底座附近有小检修面板带螺栓，混凝土锚固基座露出四颗螺栓帽，杆高约 180px，LED 灯面板约 35×15px。

---

## 十二、垃圾桶（256×260，品红背景）

**EN:**
```
256x260 pixel art, single trash dumpster object,
2.5D top-down oblique view, NES limited palette,
solid magenta background (RGB 255,0,255), clean hard pixel edges, no gradient.

Large green metal dumpster, rectangular body with slightly rounded top,
two black rubber wheels on one side at bottom,
metal bar handle on top edge for lifting,
vertical reinforcing ribs along the sides,
some rust spots and a small dent on front panel,
dark grey trash bag visible peeking out from slightly open lid,
about 120px tall and 90px wide, industrial waste management style.
```

**ZH:**
> 256×260 像素，单个大垃圾桶物件，2.5D 斜顶视角，NES 红白机配色，品红纯色背景(255,0,255)，硬像素边缘无渐变。绿色金属大垃圾桶，长方体带微弧形顶，底部一侧两个黑色橡胶轮，顶部边缘有金属横杆把手，侧面竖向加强筋，正面有几处锈斑和一个小凹痕，盖子微开露出深灰色垃圾袋一角，约 120px 高 90px 宽，工业垃圾处理风格。

---

## 十三、警察行走（192×196，4×4网格）

**EN:**
```
192x196 pixel art sprite sheet, same character in all frames,
top-down 45-degree view, pixel art style, NES limited palette,
solid magenta background (RGB 255,0,255), no gradient, clean hard edges,
5 frames per row, 4px magenta gap between frames.

Character: exact same police officer from previous sheet,
navy blue short-sleeve uniform, badge, tactical belt, yellow pant stripe,
black boots, short brown hair, stocky build.

Row 1 - Walk down (5 frames):
walking toward camera facing front-down.
frame 1: right leg steps forward, left arm swings forward,
frame 2: weight shifts to right leg, arms passing body center,
frame 3: left leg steps forward, right arm swings forward,
frame 4: weight shifts to left leg, arms passing body center.
Authoritative police patrol pace, chest out.

Row 2 - Walk up (5 frames):
walking away from camera, back fully visible.
frame 1: right leg steps forward, left arm swings forward,
frame 2: weight shifts, arms passing center,
frame 3: left leg steps forward, right arm swings forward,
frame 4: weight shifts, arms passing center.
Yellow pant stripe clearly visible from behind.

Row 3 - Walk left (5 frames):
walking left, full right-facing side profile.
frame 1: right leg forward, left arm forward,
frame 2: legs together, arms neutral at sides,
frame 3: left leg forward, right arm forward,
frame 4: legs together, arms neutral.
Badge and holster visible on chest and hip.

Row 4 - Walk right (5 frames):
walking right, full left-facing side profile.
frame 1: right leg forward, right arm forward,
frame 2: legs together, arms neutral,
frame 3: left leg forward, left arm forward,
frame 4: legs together, arms neutral.
Same authoritative patrol pace.
```

**ZH:**
> 192×196 像素精灵序列帧表，同角色全部帧，斜45度顶视角，像素风格，NES红白机配色，品红纯色背景(255,0,255)，无渐变，硬像素边缘，每行5帧4px品红间隔。角色：与之前完全相同的警察，藏蓝短袖制服、银色徽章、黑色战术腰带、黄色裤缝条纹、黑色警靴、棕色短发、敦实体型。行1—向下走（5帧）：面向镜头前方走，帧1右脚向前左臂前摆、帧2重心移右脚双臂过中线、帧3左脚向前右臂前摆、帧4重心移左脚双臂过中线，挺胸巡逻步伐。行2—向上走（5帧）：背对镜头走远，背部完全可见，帧1右脚向前左臂前摆、帧2重心移双臂过中线、帧3左脚向前右臂前摆、帧4重心移双臂过中线，黄色裤缝从背后清晰可见。行3—向左走（5帧）：面向左走，右侧全身侧影，帧1右脚向前左臂向前、帧2双腿并拢双臂自然下垂、帧3左脚向前右臂向前、帧4双腿并拢双臂自然，徽章和枪套可见。行4—向右走（5帧）：面向右走，左侧全身侧影，帧1右脚向前右臂向前、帧2双腿并拢双臂自然、帧3左脚向前左臂向前、帧4双腿并拢双臂自然，同样挺胸巡逻步伐。

---

## 十四、西装上班族行走（192×196，4行×5列）

**EN:**
```
192x196 pixel art sprite sheet, same character in all frames,
top-down 45-degree view, pixel art style, NES limited palette,
solid magenta background (RGB 255,0,255), no gradient, clean hard edges,
5 frames per row, 4px magenta gap between frames.

Character: middle-aged Caucasian businessman, receding short dark hair,
clean-shaven face, rectangular glasses with thin silver frame,
dark charcoal grey two-piece suit, white dress shirt, dark red necktie,
black leather belt with silver buckle, dark grey trousers,
black polished oxford shoes, 2-heads-tall proportion.

Right hand carries a dark brown leather briefcase,
left arm swings naturally while walking.

Row 1 - Walk down (5 frames):
walking toward camera facing front-down, brisk purposeful stride.
frame 1: left leg steps forward, right arm with briefcase swings forward,
frame 2: weight shifts to left leg, arms passing body center,
frame 3: right leg steps forward, left arm swings forward,
frame 4: weight shifts to right leg, arms passing body center.
Suit jacket sways slightly open, tie visible bouncing.

Row 2 - Walk up (5 frames):
walking away from camera, back fully visible.
frame 1: left leg steps forward, right arm with briefcase swings forward,
frame 2: weight shifts, arms passing center,
frame 3: right leg steps forward, left arm swings forward,
frame 4: weight shifts, arms passing center.
Briefcase visible on right side, suit collar and shoulder line visible from behind.

Row 3 - Walk left (5 frames):
walking left, full right-facing side profile, right arm holding briefcase.
frame 1: left leg forward, right arm with briefcase forward,
frame 2: legs together, arms neutral at sides,
frame 3: right leg forward, left arm forward,
frame 4: legs together, arms neutral.
frame 5: right leg starts lifting, arms begin returning toward frame 1 pose, seamless loop transition.
Briefcase clearly visible in right hand, glasses frame visible in profile.

Row 4 - Walk right (5 frames):
walking left, full left-facing side profile, briefcase in right hand.
frame 1: left leg forward, right arm with briefcase forward,
frame 2: legs together, arms neutral,
frame 3: right leg forward, left arm forward,
frame 4: legs together, arms neutral.
Same brisk business pace, jacket hem bounces with stride.
Frame 5 on every row: transition back toward frame 1 pose for seamless loop.

```

**ZH:**
> 192×196 像素精灵序列帧表，同角色全部帧，斜45度顶视角，像素风格，NES红白机配色，品红纯色背景(255,0,255)，无渐变，硬像素边缘，每行5帧4px品红间隔。角色：中年白人西装上班族，深色短发后移发际线，干净刮面，银色细框方眼镜，深炭灰两件套西装，白衬衫，暗红领带，黑皮带银扣，深灰西裤，黑色牛津皮鞋，二头身比例。右手提深棕色皮革公文包，走路左手自然摆臂。行1—向下走（5帧）：面向镜头前方走，轻快步幅有目的感，帧1左腿向前右臂带公文包前摆、帧2重心移左腿双臂过中线、帧3右腿向前左臂前摆、帧4重心移右腿双臂过中线，西装外套微开领带可见弹动。行2—向上走（5帧）：背对镜头走远，背部完全可见，帧1左腿向前右臂带公文包前摆、帧2重心移双臂过中线、帧3右腿向前左臂前摆、帧4重心移双臂过中线，公文包在右侧，西装领口和肩线背后可见。行3—向左走（5帧）：面向左走，右侧全身侧影，右臂提公文包，帧1左腿向前右臂带公文包向前、帧2双腿并拢双臂自然、帧3右腿向前左臂向前、帧4双腿并拢双臂自然，公文包清晰可见，侧面眼镜框可见。行4—向右走（5帧）：面向右走，左侧全身侧影，公文包在右手，帧1左腿向前右臂带公文包向前、帧2双腿并拢双臂自然、帧3右腿向前左臂向前、帧4双腿并拢双臂自然，同样快商务步伐，外套下摆随步伐弹动。每行第5帧过渡回第1帧形成无缝循环。注意：4方向全部手绘（不做镜像），公文包始终在右手，镜像会变左撇子。

---

## 十五、休闲女性行走（192×196，4行×5列）

**EN:**
```
192x196 pixel art sprite sheet, same character in all frames,
top-down 45-degree view, pixel art style, NES limited palette,
solid magenta background (RGB 255,0,255), no gradient, clean hard edges,
5 frames per row, 4px magenta gap between frames.

Character: young woman mid-20s, shoulder-length light brown hair tied in loose ponytail,
light makeup with pink lipstick visible, casual relaxed expression,
light blue denim jacket over a white cotton t-shirt,
dark blue slim-fit jeans, white low-top canvas sneakers,
brown leather shoulder bag hanging on left side across body,
2-heads-tall proportion, slim build.

Row 1 - Walk down (5 frames):
walking toward camera facing front-down, relaxed casual stroll.
frame 1: right leg steps forward, left arm with bag swing forward,
frame 2: weight shifts to right leg, arms passing body center,
frame 3: left leg steps forward, right arm swings slightly forward,
frame 4: weight shifts to left leg, arms passing body center.
Ponytail sways slightly, shoulder bag bounces against hip.

Row 2 - Walk up (5 frames):
walking away from camera, back fully visible.
frame 1: right leg steps forward, left arm swings forward,
frame 2: weight shifts, arms passing center,
frame 3: left leg steps forward, right arm swings forward,
frame 4: weight shifts, arms passing center.
Ponytail visible bouncing on back, shoulder bag strap visible diagonally across back, denim jacket collar and shoulder seam visible.

Row 3 - Walk left (5 frames):
walking left, full right-facing side profile.
frame 1: right leg forward, left arm forward,
frame 2: legs together, arms neutral,
frame 3: left leg forward, right arm forward,
frame 4: legs together, arms neutral.
Shoulder bag visible on left hip, frame 5: transition back toward frame 1 pose for seamless loop.
ponytail visible behind neck, feminine hip sway.

Row 4 - Walk right (5 frames):
walking right, full left-facing side profile.
frame 1: left leg forward, right arm forward,
frame 2: legs together, arms neutral,
frame 3: right leg forward, left arm forward,
frame 4: legs together, arms neutral.
Bag strap visible across body, same casual relaxed stride.
Frame 5 on every row: transition back toward frame 1 pose for seamless loop.
NOTE: All 4 directions hand-drawn (no flip_h). Shoulder bag always on left hip — mirroring would flip sides.
```

**ZH:**
> 192×196 像素精灵序列帧表，同角色全部帧，斜45度顶视角，像素风格，NES红白机配色，品红纯色背景(255,0,255)，无渐变，硬像素边缘，每行5帧4px品红间隔。帧5过渡回帧1姿态形成无缝循环。角色：20多岁年轻女性，及肩浅棕发扎松散马尾，淡妆粉唇，休闲放松表情，浅蓝牛仔夹克内搭白棉T恤，深蓝修身牛仔裤，白色低帮帆布鞋，棕色皮革单肩包斜挎在左侧胯部，二头身比例，苗条体型。行1—向下走（5帧）：面向镜头前方走，轻松逛街步伐，帧1右腿向前左臂带包前摆、帧2重心移右腿双臂过中线、帧3左腿向前右臂微摆、帧4重心移左腿双臂过中线，马尾轻摆，肩包碰胯弹动。行2—向上走（5帧）：背对镜头走远，背部完全可见，帧1右腿向前左臂前摆、帧2重心移双臂过中线、帧3左腿向前右臂前摆、帧4重心移双臂过中线，马尾背后可见弹动，肩包带斜跨背部可见，牛仔夹克领口肩线可见。行3—向左走（5帧）：面向左走，右侧全身侧影，帧1右腿向前左臂向前、帧2双腿并拢双臂自然、帧3左腿向前右臂向前、帧4双腿并拢双臂自然，肩包在左髋可见，马尾在颈后可见，女性胯部微摆。行4—向右走（5帧）：面向右走，左侧全身侧影，帧1左腿向前右臂向前、帧2双腿并拢双臂自然、帧3右腿向前左臂向前、帧4双腿并拢双臂自然，肩包带斜跨身体可见，同样的休闲放松步伐。注意：4方向全部手绘（不做镜像），单肩包始终在左胯，镜像会翻。

---

## 十六、流浪汉行走（192×196，4行×5列）

**EN:**
```
192x196 pixel art sprite sheet, same character in all frames,
top-down 45-degree view, pixel art style, NES limited palette,
solid magenta background (RGB 255,0,255), no gradient, clean hard edges,
5 frames per row, 4px magenta gap between frames.

Character: homeless man late-50s, unkempt grey scraggly beard and messy grey hair,
weathered wrinkled face, tired sunken eyes, missing one front tooth visible when facing front,
layered ragged clothing: faded olive green military surplus jacket with torn left elbow patch,
dirty beige thermal long-sleeve underneath, dark brown oversized corduroy pants with frayed cuffs,
worn-out dark grey sneakers with right toe starting to split open,
dark navy blue knitted beanie hat pulled low over ears,
2-heads-tall proportion, thin hunched posture.

Pushing a rusted metal shopping cart with both hands containing:
a bulging black trash bag, crumpled blankets, empty aluminum cans visible.

Row 1 - Walk down (5 frames):
walking toward camera facing front-down, slow shuffling gait, slightly hunched.
frame 1: right foot shuffles forward, arms push cart forward,
frame 2: left foot drags forward, cart rolls slightly,
frame 3: right foot shuffles forward again, arms maintain grip on cart,
frame 4: left foot catches up, cart rolls forward.
Shopping cart visible in front, head slightly bowed, beanie pulled low.

Row 2 - Walk up (5 frames):
walking away from camera, back fully visible, pushing cart ahead.
frame 1: right foot steps forward, both arms extended pushing cart,
frame 2: left foot steps forward, cart handle in both hands,
frame 3: right foot forward, cart rolls,
frame 4: left foot catches up, cart moving ahead.
Cart contents visible from behind, hunched back posture visible, torn jacket elbow clearly seen.

Row 3 - Walk left (5 frames):
walking left, full right-facing side profile, cart pushed to left.
frame 1: left foot forward, hands push cart handle forward,
frame 2: right foot catches up, cart rolls,
frame 3: left foot forward, arms extended,
frame 4: right foot catches up, cart continues rolling.
Cart profile visible, beanie and hunched posture clear in side view, torn elbow on left side.

Row 4 - Walk right (5 frames):
walking right, full left-facing side profile, cart pushed to right.
frame 1: right foot forward, hands push cart handle forward,
frame 2: left foot catches up, cart rolls,
frame 3: right foot forward, arms extended,
frame 4: left foot catches up, cart moving ahead.
Same slow shuffling pace, ragged clothing layers visible in profile.
Frame 5 on every row: transition back toward frame 1 pose for seamless loop.
NOTE: All 4 directions hand-drawn (no flip_h). Shopping cart and layered ragged clothes are asymmetric.
```

**ZH:**
> 192×196 像素精灵序列帧表，同角色全部帧，斜45度顶视角，像素风格，NES红白机配色，品红纯色背景(255,0,255)，无渐变，硬像素边缘，每行5帧4px品红间隔。帧5过渡回帧1姿态形成无缝循环。角色：50多岁流浪汉，蓬乱灰白胡须和乱糟糟灰发，饱经风霜皱纹脸，疲惫凹陷双眼，正面可见缺一颗门牙。多层破烂衣物：褪色橄榄绿军用剩余夹克左肘有破洞补丁，内穿脏米色保暖长袖，深棕色灯芯绒肥大裤子裤脚磨损开线，深灰色破运动鞋右脚尖开裂，深藏蓝针织毛线帽拉低盖住耳朵，二头身比例，瘦削驼背。双手推一辆生锈金属购物车，车内装有：鼓胀黑色垃圾袋、揉皱毯子、空易拉罐可见。行1—向下走（5帧）：面向镜头前方走，缓慢拖步，略微驼背，帧1右脚向前拖动双臂推车前推、帧2左脚拖着跟上车轮微滚、帧3右脚再次向前拖动双手保持握把、帧4左脚跟上补位车轮前滚，购物车在前方可见，头微低毛线帽拉低。行2—向上走（5帧）：背对镜头走远，背部完全可见，推车前行，帧1右脚向前双手前伸推车、帧2左脚向前双手握车把、帧3右脚向前车轮滚动、帧4左脚跟上车轮继续前移，车内容物背后可见，驼背姿态可见，夹克破肘处清晰可见。行3—向左走（5帧）：面向左走，右侧全身侧影，车推向左，帧1左脚向前双手推车把前推、帧2右脚跟上车轮滚动、帧3左脚向前双臂伸展、帧4右脚跟上车轮继续滚动，购物车侧影可见，毛线帽和驼背侧影清晰，左肘破洞在侧。行4—向右走（5帧）：面向右走，左侧全身侧影，车推向右，帧1右脚向前双手推车把前推、帧2左脚跟上车轮滚动、帧3右脚向前双臂伸展、帧4左脚跟上车轮继续前移，同样缓慢拖步，层叠破烂衣物侧面可见。每行第5帧过渡回第1帧形成无缝循环。注意：4方向全部手绘（不做镜像），购物车和破衣层次左右不对称。

---

## 十七、街头金发青年行走（192×196，4行×5列）

**EN:**
```
192x196 pixel art sprite sheet, same character in all frames,
top-down 45-degree view, pixel art style, NES limited palette,
solid magenta background (RGB 255,0,255), no gradient, clean hard edges,
5 frames per row, 4px magenta gap between frames.

Character: streetwise young man mid-20s, spiky swept-back platinum blonde hair,
sharp angular jawline, faint smirk with a toothpick dangling from corner of mouth,
light stubble, confident street-smart expression,
black leather biker jacket with silver zippers and snap collar, unzipped,
plain white crewneck t-shirt visible underneath,
dark indigo slim-straight jeans with a silver wallet chain on right hip,
black leather combat boots,
small silver hoop earring in left ear,
2-heads-tall proportion, lean athletic build, upright confident posture.

Row 1 - Walk down (5 frames):
walking toward camera facing front-down, confident swagger stride.
frame 1: right leg steps forward, left arm swings forward with attitude,
frame 2: weight shifts to right leg, right arm swings back, jacket flaps open,
frame 3: left leg steps forward, right arm swings forward,
frame 4: weight shifts to left leg, left arm swings back.
Blonde hair bounces slightly, toothpick visible in mouth, leather jacket flares at sides, silver chain glints.

Row 2 - Walk up (5 frames):
walking away from camera, back fully visible.
frame 1: right leg steps forward, left arm swings forward,
frame 2: weight shifts, arms passing center,
frame 3: left leg steps forward, right arm swings forward,
frame 4: weight shifts, arms passing center.
Blonde hair clearly visible from behind, leather jacket shoulder seams and silver zipper detail on back, chain visible on right hip.

Row 3 - Walk left (5 frames):
walking left, full right-facing side profile.
frame 1: left leg forward, right arm forward,
frame 2: right leg catches up, arms neutral at sides,
frame 3: left leg forward, left arm forward,
frame 4: right leg catches up, arms neutral.
Blonde swept-back hair prominent in profile, toothpick visible, leather jacket collar snaps visible, combat boots clear in stride, chain sways on hip.

Row 4 - Walk right (5 frames):
walking right, full left-facing side profile, earring visible.
frame 1: right leg forward, left arm forward,
frame 2: left leg catches up, arms neutral,
frame 3: right leg forward, right arm forward,
frame 4: left leg catches up, arms neutral.
Silver hoop earring visible on left ear, toothpick visible, same confident street swagger, jacket hem bounces with stride.
Frame 5 on every row: transition back toward frame 1 pose for seamless loop.
NOTE: All 4 directions are hand-drawn. Asymmetric details —
silver chain only on right hip, earring only on left ear — would break if mirrored.

```

**ZH:**
> 192×196 像素精灵序列帧表，同角色全部帧，斜45度顶视角，像素风格，NES红白机配色，品红纯色背景(255,0,255)，无渐变，硬像素边缘，每行5帧4px品红间隔。帧5过渡回帧1姿态形成无缝循环。注意：4方向全部手绘（不做flip_h镜像），右髋银链、左耳耳环为不对称细节，镜像会穿帮。角色：20多岁街头青年，白金色刺猬头向后梳起，下颌线条锐利，嘴角叼一根牙签，淡淡胡茬，自信街头表情，黑色皮革机车夹克银拉链金属按扣领口敞穿，内搭纯白圆领T恤，深靛蓝修身直筒牛仔裤右髋挂银色钱包链，黑色皮革军靴，左耳戴小银圈耳环，二头身比例，精瘦运动体型，挺拔自信站姿。行1—向下走（5帧）：面向镜头前方走，自信大摇大摆步伐，帧1右腿向前左臂带劲前摆、帧2重心移右腿右臂后摆夹克两侧敞开、帧3左腿向前右臂前摆、帧4重心移左腿左臂后摆，金发微弹，牙签嘴角可见，皮夹克两侧飘摆，银链闪光。行2—向上走（5帧）：背对镜头走远，背部完全可见，帧1右腿向前左臂前摆、帧2重心移双臂过中线、帧3左腿向前右臂前摆、帧4重心移双臂过中线，金发背后清晰可见，皮夹克肩线缝线和背面银拉链细节可见，银链右髋可见。行3—向左走（5帧）：面向左走，右侧全身侧影，帧1左腿向前右臂向前、帧2右腿跟上双臂自然垂侧、帧3左腿向前左臂向前、帧4右腿跟上双臂自然，金发后梳侧脸突出，牙签可见，皮夹克领口按扣可见，军靴步伐中清晰，银链髋部摆动。行4—向右走（5帧）：面向右走，左侧全身侧影，左耳耳环可见，帧1右腿向前左臂向前、帧2左腿跟上双臂自然、帧3右腿向前右臂向前、帧4左腿跟上双臂自然，左耳小银圈耳环可见，牙签可见，同样自信街头步伐，夹克下摆随步弹动。

---

## 十八、主角持步枪行走 A（4行×5列）★ 试水

**EN:**
```
1024x1040 pixel art sprite sheet, exactly 4 rows x 5 columns grid (20 cells total),
top-down 45-degree view, pixel art style, NES limited palette,
solid magenta background (RGB 255,0,255), no gradient, clean hard pixel edges,
4px magenta gap between all frames, all frames same character.
DO NOT add extra columns or rows — exactly 5 columns and 4 rows.

Character: young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.
2-heads-tall proportion.

Weapon: AK-47 style assault rifle, dark metal receiver and barrel,
reddish-brown wooden handguard and stock, curved black magazine, front sight post.
Held two-handed low-ready: left hand on wooden handguard, right hand on pistol grip near trigger,
rifle crosses body diagonally like "/" from right shoulder to left-hip-forward,
barrel pointing slightly downward-left-forward, stock tucked near right shoulder/armpit.
This is a natural combat carry — the rifle is IN FRONT of the body, across the chest.

Each row = one direction, each column = one walk frame (5 frames per direction).
4 hand-drawn directions (4 more mirrored via flip_h):

WALK CYCLE RULE FOR EVERY ROW: The 5 frames across a row must look like 5 distinct
freeze-frames of a person walking — NOT copies of the same pose. A natural walk
has legs in CONSTANTLY CHANGING positions. Scan across columns 1→5: the lead leg
must visibly change at least twice. If all 5 frames show the same leg forward,
or if the legs barely move between columns, the walk cycle is WRONG.

Think of it photographically: you freeze a person mid-stride at 5 equally spaced
moments. Column 1 = right foot strikes ground (leg extended forward). Column 2 =
legs cross each other (mid-step, knees close together). Column 3 = left foot
strikes ground (OPPOSITE leg extended — this should look clearly different from
column 1). Column 4 = legs cross again (opposite crossing from column 2).
Column 5 = right foot strikes ground, similar to column 1 but not identical
(the arm positions or body height can differ slightly for a smooth loop).

Columns 1 and 3 are mirror-opposites of each other (different lead leg).
Columns 2 and 4 are mirror-opposites of each other (different crossing direction).
Columns 1 and 5 are similar but not identical clones.

Row 1 — Walk DOWN (facing STRAIGHT toward camera, NOT diagonal):
Character faces directly toward viewer — both shoulders equal width, both eyes visible,
body is bilaterally symmetric from this angle. Rifle held perfectly horizontal across waist,
magazine centered on body midline, barrel points straight left. This is a pure front view,
NOT a 3/4 angle. The walk cycle shows legs in 5 distinctly different positions.
Feet appear to step directly toward camera, not off to one side.

Row 2 — Walk UP (facing away): rifle crosses body front diagonally like "/" from
right shoulder to left hip. Left hand on handguard, right hand on grip.
From behind, the body partially hides the rifle — wooden stock peeks behind right
shoulder, barrel tip peeks behind left waist. Rifle is IN FRONT (far from camera),
NOT on the back like a backpack. The walk cycle has 5 distinct leg positions,
alternating lead leg clearly visible from behind.

Row 3 — Walk RIGHT (side profile): rifle barrel forward-right-down.
Curved magazine prominent. In side view the leg alternation is very obvious: columns
1 and 3 must show different legs extending forward. If all columns show the same leg,
redraw. Both hands visible on rifle.

Row 4 — Walk DOWN-RIGHT (diagonal front-right):
This is a 3/4 angle — character faces 45° between front and right. Body is ASYMMETRIC:
right shoulder appears larger/closer, left shoulder recedes. Rifle held at 45° across body,
NOT horizontal like Row 1. One side of face visible, not both eyes equally.
Handguard and magazine visible at an angle. Walk cycle alternates lead leg.

```

**ZH:**
> 每帧192×196像素，4行×5列网格，斜45度顶视角，像素风格，NES红白机配色，品红纯色背景(255,0,255)，无渐变，硬像素边缘，帧间4px品红间隔，全帧同一角色。角色：完全相同的年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，黑色运动鞋，二头身。武器：AK风格突击步枪，深色金属机匣枪管，红棕木质护木和枪托，弧形黑色弹匣，准星座。双手低姿持握：左手握护木，右手握把握扳机，步枪斜跨胸前如"/"，枪托近右肩/腋下，枪管指左下前方。这是自然战斗持枪姿态——枪在身体前方横跨胸前。每行一个方向，每列一个行走帧（每方向5帧）。4个手绘方向（另4个flip_h镜像）：行走循环规则：每行的5帧必须像5张不同时刻的定格照片——不是同一姿态的复制品。从左到右扫视：前腿必须明显变化至少两次。如果5帧都是同一条腿在前、或腿几乎不动，行走循环就是错的。想象摄影：列1=右脚着地（腿前伸）、列2=双腿交叉（中步、膝盖靠近）、列3=左脚着地（与列1反向前腿——应明显不同）、列4=双腿再次交叉（与列2反向）、列5=右脚着地类似列1但手部或身高略有不同以形成平滑循环。列1与列3互为镜面对称（不同前腿），列2与列4互为镜面对称（不同交叉方向），列1与列5相似但不是复制品。行1—向下走（正前）：步枪横持腰间弹匣居中，脸胸全可见，5帧腿位明显不同，脚左右交替。行2—向上走（正后）：步枪斜跨胸前如"/"右肩到左髋，左手护木右手握把，背后视角身体部分遮挡枪——木枪托从右肩后露出、枪管尖从左腰侧露出。枪在身前（远离镜头）不是背在背上。5帧腿交替背后可见。行3—向右走（侧影）：步枪枪管指前右下，弧形弹匣突出。侧影下腿交替非常明显——列1和列3必须展示不同前腿。双手可见。行4—右下走（前斜下）：3/4前右视角，步枪45°斜跨身体，护木弹匣可见。腿交替变化明显。注意：右上和左上不手绘，从正上微调近似。

---

## 十八C、主角持步枪行走 C（4行×4列）★ 4帧对比

**EN:**
```
1024x1040 pixel art sprite sheet, exactly 4 rows x 4 columns grid (16 cells total),
top-down 45-degree view, pixel art style, NES limited palette,
solid magenta background (RGB 255,0,255), no gradient, clean hard pixel edges,
4px magenta gap between all frames, all frames same character.
DO NOT add extra columns or rows — exactly 4 columns and 4 rows.

Character: young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.
2-heads-tall proportion.

Weapon: AK-47 style assault rifle, dark metal receiver and barrel,
reddish-brown wooden handguard and stock, curved black magazine, front sight post.
Held two-handed low-ready: left hand on wooden handguard, right hand on pistol grip near trigger,
rifle crosses body diagonally like "/" from right shoulder to left-hip-forward,
barrel pointing slightly downward-left-forward, stock near right shoulder/armpit.
Rifle is IN FRONT of the body, across the chest.

Each row = one direction, each column = one walk frame (4 frames per direction).
4 hand-drawn directions (4 more mirrored via flip_h).

4-FRAME WALK CYCLE: A 4-frame walk has a clean repeating pattern with no ambiguity.
Column 1 = RIGHT leg forward (contact pose). Column 2 = legs CROSS each other (passing pose,
knees close). Column 3 = LEFT leg forward (contact, OPPOSITE of column 1).
Column 4 = legs CROSS in opposite direction (passing, OPPOSITE of column 2).
Loops cleanly: column 4 → back to column 1, exactly one full stride.

Columns 1 and 3 must look CLEARLY DIFFERENT — different leg forward, different arm swing.
Columns 2 and 4 must look CLEARLY DIFFERENT — different crossing direction.
If any two adjacent columns show the same leg forward, the walk cycle is WRONG.

Row 1 — Walk DOWN (facing STRAIGHT toward camera, NOT diagonal):
Both shoulders equal width, both eyes visible, body bilaterally symmetric.
Rifle perfectly horizontal across waist, magazine centered, barrel points straight left.
4-frame walk: RIGHT forward → legs CROSS → LEFT forward → legs CROSS opposite.

Row 2 — Walk UP (facing away): rifle crosses body diagonally like "/" right shoulder to left hip.
Body partially hides the rifle — wooden stock peeks behind right shoulder, barrel tip behind left waist.
Rifle is IN FRONT (far from camera), NOT on the back. 4-frame walk: RIGHT → CROSS → LEFT → CROSS.

Row 3 — Walk RIGHT (side profile): rifle barrel forward-right-down.
Curved magazine prominent. In side profile the leg alternation is unmistakable —
columns 1 and 3 MUST show different legs extending forward. RIGHT → CROSS → LEFT → CROSS.

Row 4 — Walk DOWN-RIGHT (diagonal front-right):
3/4 angle, body ASYMMETRIC: right shoulder larger/closer, left shoulder recedes.
Rifle at 45° across body, NOT horizontal. One side of face visible, not both eyes.
RIGHT forward → CROSS → LEFT forward → CROSS.
```

**ZH:**
> 1024×1040像素精灵表，固定4行×4列（16格），斜45度顶视角，像素风格，NES红白机配色，品红纯色背景(255,0,255)，无渐变，硬像素边缘，帧间4px品红间隔，全帧同一角色。禁止增减行列。角色+武器同十八A。每行一个方向，每列一个行走帧（每方向4帧）。4帧行走循环：4帧步态无歧义。列1=右腿前迈（着地）、列2=双腿交叉（中步膝盖靠近）、列3=左腿前迈（着地，与列1反向前腿）、列4=双腿反向交叉（与列2反向）。列4→回列1自然循环，刚好一整个步幅。列1与列3必须明显不同（不同前腿/不同摆臂），列2与列4必须明显不同（不同交叉方向）。相邻两列同腿在前就算错。行1—向下走（正前非斜角）：两肩等宽双眼可见左右对称，步枪水平横持腰间弹匣居中枪管指左。行2—向上走（正后）：步枪斜跨胸前如"/"右肩到左髋，身体遮挡枪中间，枪在身前非背后。行3—向右走（侧影）：步枪枪管指前右下，侧影下腿交替无歧义。行4—右下走（前斜下）：3/4前右视角身体不对称，步枪45°斜持非水平。

---

## 十八B、主角持步枪行走 B（4行×6列）★ 备选

**EN:**
```
192x196 pixel art sprite sheet per frame, 4 rows x 6 columns grid,
top-down 45-degree view, pixel art style, NES limited palette,
solid magenta background (RGB 255,0,255), no gradient, clean hard pixel edges,
4px magenta gap between all frames, all frames same character.

Character + weapon: same as 十八A.
Row layout: same 4 directions (DOWN / UP / RIGHT / DOWN-RIGHT), mirror rest.
6 columns = 6 walk frames per direction (smoother loop).

Row 1 — Walk DOWN (6 frames):
frame 1: right foot forward, stride begins
frame 2: weight fully on right foot, passing pose
frame 3: left foot lifting, arms steady on rifle
frame 4: left foot forward, opposite stride
frame 5: weight fully on left foot, passing pose
frame 6: right foot lifting, completing cycle

Row 2-4: same 6-frame rhythm for UP / RIGHT / DOWN-RIGHT.
Rifle remains stable low-ready throughout all 6 frames.
```

**ZH:**
> 每帧192×196像素，4行×6列网格，规格同上。角色+武器同十八A。行布局同（正下/正上/正右/右下，其余镜像）。6列=每方向6帧，行走循环更平滑。行1—向下走（6帧）：帧1右脚前迈起步、帧2重心全落右脚经行姿态、帧3左脚提起手臂稳持步枪、帧4左脚前迈对侧步、帧5重心全落左脚经行姿态、帧6右脚提起完成循环。行2-4同上节奏对应正上/正右/右下。步枪全程低姿稳定。

---

## 十九、主角持霰弹枪行走 A（4行×5列）

**EN:**
```
192x196 pixel art sprite sheet per frame, 4 rows x 5 columns grid,
top-down 45-degree view, pixel art style, NES limited palette,
solid magenta background (RGB 255,0,255), no gradient, clean hard pixel edges,
4px magenta gap between all frames, all frames same character.

Character: young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.
2-heads-tall proportion.
Weapon: pump-action shotgun, dark metal receiver, dark walnut brown wooden pump forend
and stock, short thick barrel, brass bead front sight at muzzle.
Held two-handed low-ready: right hand on grip, left hand on pump forend.
Shotgun body noticeably thicker and shorter than rifle.

Row 1 — Walk DOWN (5 frames): shotgun held across waist, thick barrel and pump forend
clearly visible in front view, noticeably shorter/wider silhouette than rifle.

Row 2 — Walk UP (5 frames): shotgun visible behind body, walnut stock identifiable
from behind, thicker body silhouette vs rifle.

Row 3 — Walk RIGHT (5 frames): side profile, short thick barrel
and brass bead sight prominent, pump forend visible.

Row 4 — Walk DOWN-RIGHT (5 frames): 3/4 front-right,
shotgun at 45° angle, pump forend and thick body clearly visible.

NOTE: UP-RIGHT and UP-LEFT NOT drawn, approximated from UP.
```

**ZH:**
> 每帧192×196像素，4行×5列网格，规格同上。角色同主角，泵动式霰弹枪：深色金属机匣，深胡桃木色木质泵动护木和枪托，粗短枪管，枪口黄铜珠准星。双手低姿持握：右手握把，左手握泵动护木，枪身明显比步枪更粗更短。行1—向下走（5帧）：霰弹枪横持腰间，粗枪管和泵动护木正面清晰，比步枪轮廓更粗短。行2—向上走（5帧）：身后可见，胡桃木枪托背影可辨，比步枪轮廓更粗。行3—向右走（5帧）：侧影，短粗枪管和黄铜珠准星突出，泵动护木可见。行4—右下走（5帧下）：3/4前右，霰弹枪斜45°，泵动护木和粗枪身清晰。注意：右上左上不手绘，从正上近似。

---

## 十九B、主角持霰弹枪行走 B（4行×6列）

**EN:**
```
192x196 pixel art sprite sheet per frame, 4 rows x 6 columns grid,
top-down 45-degree view, pixel art style, NES limited palette,
solid magenta background (RGB 255,0,255), no gradient, clean hard pixel edges,
4px magenta gap between all frames, all frames same character.

Character + weapon: same as 十九A.
Row layout: DOWN / UP / RIGHT / DOWN-RIGHT (mirror rest).
6 columns = 6 walk frames per direction, same smooth 6-frame rhythm as 十八B.
Shotgun thick barrel and pump forend clearly distinguishable from rifle at every angle.

---

## 二十、主角持步枪站立 idle（4行×4列）

**EN:**
```
1024x1040 pixel art sprite sheet, exactly 4 rows x 4 columns grid (16 cells total),
top-down 45-degree view, pixel art style, NES limited palette,
solid magenta background (RGB 255,0,255), no gradient, clean hard pixel edges,
4px magenta gap between all frames, all frames same character.
DO NOT add extra columns or rows — exactly 4 columns and 4 rows.

Character: young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.
2-heads-tall proportion.

Weapon: AK-47 style assault rifle, dark metal receiver and barrel,
reddish-brown wooden handguard and stock, curved black magazine, front sight post.
Held two-handed low-ready: left hand on wooden handguard, right hand on pistol grip near trigger,
rifle crosses body diagonally like "/" from right shoulder to left-hip-forward,
barrel pointing slightly downward-left-forward, stock tucked near right shoulder/armpit.
This is a natural combat carry — the rifle is IN FRONT of the body, across the chest.

Each row = one direction, each column = one idle frame.
4 hand-drawn directions (4 more mirrored via flip_h).

IDLE POSE: Standing upright, same stance and body proportions as the walk cycle —
the character is simply not walking. Feet planted shoulder-width apart, rifle at low-ready.
The 4 columns show subtle idle variation: column 1 = neutral, columns 2-4 = slight shifts
in weight and posture, but legs stay fixed and rifle stays motionless.

Row 1 — Idle DOWN (facing STRAIGHT toward camera, NOT diagonal):
Both shoulders equal width, both eyes visible, body bilaterally symmetric.
Rifle perfectly horizontal across waist, magazine centered on body midline, barrel points straight left.

Row 2 — Idle UP (facing away): body partially hides the rifle —
wooden stock peeks behind right shoulder, barrel tip behind left waist.
Rifle held IN FRONT (far from camera), NOT on the back.

Row 3 — Idle RIGHT (side profile): rifle barrel forward-right-down.
Curved magazine prominent. Standing upright, feet slightly apart, both hands on rifle.

Row 4 — Idle DOWN-RIGHT (diagonal front-right):
3/4 angle, body asymmetric: right shoulder larger/closer, left shoulder recedes.
Rifle at 45° across body, NOT horizontal. One side of face visible, not both eyes.
```

**ZH:**
> 1024×1040像素精灵表，固定4行×4列（16格），斜45度顶视角，像素风格，NES红白机配色，品红纯色背景(255,0,255)，无渐变，硬像素边缘，帧间4px品红间隔，禁止增减行列。比例铁律：二头身=头顶到脚底=恰好2个头部高度，腿占下半身（不低于总高40%），否则就错了。角色+武器同十八A。每行一个方向，每列一个idle帧（4帧）。静态站立双脚开立与肩同宽，不是走路。腿脚在所有列中完全不移动——完全一致。仅躯干4帧微变：帧1自然呼气、帧2微吸气（身体升1px肩微抬）、帧3微左移重心、帧4微右移重心回落。步枪全程不动物。行1正下（纯正面非斜）、行2正上（背后）、行3正右（侧影）、行4右下（3/4斜下）。
```

---

## 二十一、主角持步枪站立射击（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.

both hands holding AK-47 style assault rifle shouldered,
dark metal receiver and barrel, reddish-brown wooden handguard and stock,
curved black magazine, muzzle flash at barrel tip.

Row 1 (top): shoot facing STRAIGHT UP (rear view, barrel points directly upward, both hands holding rifle, only the muzzle tip visible just above the head — rifle is heavily foreshortened from this angle, keep the overall character height compact so feet fit in frame, muzzle flash at barrel tip), 4 recoil frames,
Row 2: shoot facing DOWN (front view, both hands holding rifle shouldered, barrel points down toward viewer — rifle foreshortened, muzzle opening visible facing camera, muzzle flash at barrel tip), 4 recoil frames,
Row 3: shoot facing RIGHT (right profile, both hands holding rifle shouldered pointing right, muzzle flash at barrel tip), 4 recoil frames,
Row 4 (bottom): shoot facing DOWN-RIGHT (diagonal toward bottom-right, both hands holding rifle shouldered, barrel points diagonally down-right, muzzle flash at barrel tip), 4 recoil frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持AK风格突击步枪抵肩，深色金属机匣和枪管，红棕木质护木和枪托，弧形黑色弹匣，枪口有火光。行1（顶行）向上射击（背面，枪管指正上方，双手持步枪，仅见枪口在头顶上方——步枪大幅透视缩短，保持整体高度紧凑确保脚不被裁，枪口火光），4帧后座；行2向下射击（正面，双手持步枪抵肩，枪管指向下方朝向镜头——步枪透视缩短，枪口正对镜头可见，枪口火光），4帧后座；行3向右射击（右侧影，双手持步枪抵肩指向右，枪口火光），4帧后座；行4（底行）向右下射击（斜向右下，双手持步枪抵肩，枪管斜指右下，枪口火光下），4帧后座。

---

## 二十二、主角持步枪行走 D（4行×4列，4方向，射击风格模板）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.

both hands holding AK-47 style assault rifle at low-ready,
dark metal receiver and barrel, reddish-brown wooden handguard and stock,
curved black magazine. Rifle held diagonally across body like "/" from right shoulder to left hip.

Row 1 (top): walk facing UP (rear view, rifle held low-ready, barrel points up and away, only muzzle tip and stock visible — body blocks middle of rifle), 4 walk frames,
Row 2: walk facing DOWN (front view, rifle held low-ready horizontal across waist, magazine centered), 4 walk frames,
Row 3: walk facing RIGHT (right profile, rifle held low-ready pointing forward-right, full rifle visible in side view), 4 walk frames,
Row 4 (bottom): walk facing DOWN-RIGHT (diagonal toward bottom-right, rifle held low-ready at 45° angle across body), 4 walk frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持AK风格突击步枪低姿，深色金属机匣和枪管，红棕木质护木和枪托，弧形黑色弹匣。步枪斜跨胸前如"/"从右肩到左髋。行1（顶行）向上走（背面，步枪低姿，枪管指向上方远处，仅见枪口和枪托——身体遮挡步枪中间），4行走帧；行2向下走（正面，步枪低姿水平横持腰间，弹匣居中），4行走帧；行3向右走（右侧影，步枪低姿指前右下，全枪侧影可见），4行走帧；行4（底行）向右下走（斜向右下，步枪低姿45°斜跨身体下），4行走帧。

---

## 二十三、主角持步枪换弹（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.

both hands holding AK-47 style assault rifle,
dark metal receiver and barrel, reddish-brown wooden handguard and stock,
curved black magazine.

4-frame reload sequence — rifle stays in right hand on grip, left hand does the work:
frame 1: left hand reaches for empty magazine on rifle, right hand holds grip,
frame 2: empty magazine pulled out and dropped, magazine well empty and visible,
frame 3: left hand grabs fresh curved magazine from belt, inserting into mag well,
frame 4: right hand reaches up to rack charging handle on right side of receiver, reload complete.

Row 1 (top): reload facing UP (rear view, only upper back and partial arm motion visible, rifle mostly hidden), 4 reload frames,
Row 2: reload facing DOWN (front view, hands and magazine clearly visible in front of body, curved mag prominent), 4 reload frames,
Row 3: reload facing RIGHT (right profile, full side view of reload motion), 4 reload frames,
Row 4 (bottom): reload facing DOWN-RIGHT (diagonal toward bottom-right, 3/4 angle), 4 reload frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持AK风格突击步枪，深色金属机匣和枪管，红棕木质护木和枪托，弧形黑色弹匣。4帧换弹序列——右手始终握把，左手操作：帧1左手伸向步枪空弹匣，帧2空弹匣拔出丢弃弹匣井空虚可见，帧3左手从腰间取新弧形弹匣插入弹匣井，帧4右手上伸拉机匣右侧拉机柄完成换弹。行1（顶行）向上换弹（背面，仅见上背和部分手臂动作，步枪大部分被遮挡），4换弹帧；行2向下换弹（正面，手和弹匣在身前清晰可见，弧形弹匣突出），4换弹帧；行3向右换弹（右侧影，换弹动作全侧可见），4换弹帧；行4（底行）向右下换弹（斜向右下，3/4斜角下），4换弹帧。

---

## 二十四、AK 步枪 UI 图标（单张，品红背景）

**EN:**
```
1024x1024 pixel art, single AK-47 assault rifle icon, inventory item style,
top-down 45-degree view, NES limited palette, clean hard pixel edges,
solid magenta background (RGB 255,0,255), no gradient.

AK-47 assault rifle, dark metal receiver and barrel,
reddish-brown wooden handguard and stock, curved black banana magazine,
front sight post, dark grey pistol grip.
Weapon fills the canvas, centered.
```

**ZH:**
> 1024×1024像素，AK-47突击步枪单张图标，背包物品风格，斜45度视角，NES红白机配色，硬像素边缘，品红纯色背景(255,0,255)，无渐变。AK-47步枪，深色金属机匣和枪管，红棕木质护木和枪托，弧形黑色弹匣，准星座，深灰握把。武器撑满画面居中。

---

## 二十四C、霰弹枪 UI 图标（单张，品红背景）

**EN:**
```
1024x1024 pixel art, single pump-action shotgun icon, inventory item style,
top-down 45-degree view, NES limited palette, clean hard pixel edges,
solid magenta background (RGB 255,0,255), no gradient.

Pump-action shotgun, thick dark metal barrel, dark walnut brown wooden pump forend with ribbed texture,
dark blued metal receiver, matching dark walnut brown wooden stock,
tubular magazine under barrel, brass bead front sight at muzzle tip.
Weapon noticeably thicker and shorter overall silhouette than rifle.
Weapon fills the canvas, centered.
```

**ZH:**
> 1024×1024像素，泵动霰弹枪单张图标，背包物品风格，斜45度视角，NES红白机配色，硬像素边缘，品红纯色背景(255,0,255)，无渐变。泵动霰弹枪，粗黑金属枪管，深胡桃木色木质泵动前握把带防滑纹，深蓝钢金属机匣，同色深胡桃木枪托，枪管下方管状弹仓，枪口黄铜珠准星。整枪轮廓比步枪明显更粗更短。武器撑满画面居中。

---

## 二十四B、M4A1 步枪 UI 图标（单张，品红背景）

**EN:**
```
1024x1024 pixel art, single M4A1 carbine icon, inventory item style,
top-down 45-degree view, NES limited palette, clean hard pixel edges,
solid magenta background (RGB 255,0,255), no gradient.

M4A1 carbine, all-black metal receiver with flat top Picatinny rail,
black polymer handguard with heat shield holes, collapsible black stock (metal arms + polymer buttpad),
straight black STANAG magazine, black vertical foregrip under handguard,
thin black barrel with A2 flash hider, triangular front sight with bayonet lug.
Weapon fills the canvas, centered.
```

**ZH:**
> 1024×1024像素，M4A1卡宾枪单张图标，背包物品风格，斜45度视角，NES红白机配色，硬像素边缘，品红纯色背景(255,0,255)，无渐变。M4A1卡宾枪，全黑金属机匣平顶皮卡汀尼导轨，黑色聚合物护木带散热孔，可折叠黑色枪托（金属臂+聚合物底板），直形黑色STANAG弹匣，护木下方黑色垂直前握把，细黑枪管配A2鸟笼消焰器，三角准星座带刺刀挂耳。武器撑满画面居中。

---

## 二十五、AK 子弹图标（单张，品红背景）

**EN:**
```
128x128 pixel art, single AK-47 ammo box icon, inventory item style,
top-down 45-degree view, NES limited palette, clean hard pixel edges,
solid magenta background (RGB 255,0,255), no gradient.

A small cardboard ammo box with "7.62×39" text hint on side, olive drab military color,
slightly open lid showing brass rifle cartridges inside,
a few loose rounds scattered beside the box.
Fills the canvas, centered.
```

**ZH:**
> 128×128像素，AK-47弹药单张图标，背包物品风格，斜45度视角，NES红白机配色，硬像素边缘，品红纯色背景(255,0,255)，无渐变。小型纸弹药盒侧面隐约标"7.62×39"，军绿色，盒盖微开可见黄铜步枪弹，旁边散落几发子弹。撑满画面居中。

---

## 二十五B、M4A1 弹药图标（单张，品红背景）

**EN:**
```
128x128 pixel art, single M4A1 5.56 ammo box icon, inventory item style,
top-down 45-degree view, NES limited palette, clean hard pixel edges,
solid magenta background (RGB 255,0,255), no gradient.

A dark olive green metal ammo can (USGI style) with "5.56×45" white stencil text on side,
metal latch on front, slightly open lid showing brass rifle cartridges inside in rows,
a few loose 5.56 rounds scattered beside the can (visibly smaller and thinner than 7.62,
shorter bottleneck case shape, brighter golden-brass color),
metal carry handle folded flat on top.
Fills the canvas, centered.
```

**ZH:**
> 128×128像素，M4A1 5.56弹药单张图标，背包物品风格，斜45度视角，NES红白机配色，硬像素边缘，品红纯色背景(255,0,255)，无渐变。深橄榄绿金属弹药箱（USGI军标）侧面白字喷涂"5.56×45"，正面金属卡扣，箱盖微开可见黄铜步枪弹成排排列，旁边散落几发5.56弹（比7.62明显更小更短，瓶颈弹壳形状，亮金色黄铜光泽），顶部金属提把平折。撑满画面居中。

---

## 二十五C、霰弹枪弹药图标（单张，品红背景）

**EN:**
```
128x128 pixel art, single shotgun shell box icon, inventory item style,
top-down 45-degree view, NES limited palette, clean hard pixel edges,
solid magenta background (RGB 255,0,255), no gradient.

A red cardboard box of 12-gauge shotgun shells with "12 GAUGE" text on side,
box lid torn open showing rows of red plastic shotgun shells with brass bases inside,
a few loose red shells scattered beside the box (noticeably thicker and longer than rifle rounds,
bright red hull, brass base, round nose),
classic hunting ammunition packaging style.
Fills the canvas, centered.
```

**ZH:**
> 128×128像素，霰弹枪弹药单张图标，背包物品风格，斜45度视角，NES红白机配色，硬像素边缘，品红纯色背景(255,0,255)，无渐变。红色纸盒12号口径霰弹，侧面标"12 GAUGE"，盒盖撕开可见成排红色塑料弹壳黄铜底火，旁边散落几发红色霰弹（比步枪弹明显更粗更长，红色弹体、黄铜底座、圆形弹头），经典狩猎弹药包装风格。撑满画面居中。

---

## 二十五D、霰弹枪弹壳纹理（单张，品红背景）

**EN:**
```
32x48 pixel art, single 12-gauge shotgun shell casing,
top-down 45-degree oblique view, NES limited palette, clean hard pixel edges,
no anti-aliasing, solid magenta background (RGB 255,0,255), no gradient.

A spent 12-gauge shotgun shell, red plastic hull body with slight ribbed texture,
brass base visible at the bottom end, slightly flared open mouth at top (just fired),
overall short thick cylindrical shape, noticeably wider and shorter than a rifle casing,
seen from a 45-degree angle so both the red hull side and brass base are partially visible.
Designed for Sprite2D as ejected shell in top-down 2D shooting game.
```

**ZH:**
> 32×48像素，单颗12号口径霰弹弹壳，斜45度视角，NES红白机配色，硬像素边缘无抗锯齿，品红纯色背景(255,0,255)，无渐变。已击发的霰弹弹壳，红色塑料弹体带微肋纹，底部黄铜底座可见，顶部微张开口（刚击发），短粗圆柱形，比步枪弹壳明显更宽更短，45度角可见红色弹体和黄铜底座各一部分。用于Sprite2D俯视2D射击游戏弹壳抛出。

## 二十五E、空水瓶图标 — 整洁款（单张，品红背景）

**EN:**
```
128x128 pixel art, single empty clear plastic water bottle icon,
inventory item style, top-down 45-degree view,
NES limited palette, clean hard pixel edges,
solid magenta background (RGB 255,0,255), no gradient.

A clear transparent plastic water bottle, lying on its side at a slight angle,
cylindrical body with ribbed texture on the sides, white plastic screw cap on top,
empty inside with visible light refraction through the clear plastic,
a subtle blue tint to the plastic, small "H2O" label strip on the side in faded blue,
compact size fills the canvas, centered.
```

**ZH:**
> 128×128像素，单个空塑料水瓶图标，背包物品风格，斜45度视角，NES红白机配色，硬像素边缘，品红纯色背景(255,0,255)，无渐变。透明塑料水瓶，侧躺微倾斜，圆柱形瓶身侧面带防滑肋纹，顶部白色螺旋瓶盖，瓶内为空可见透明塑料折光，塑料带淡蓝色调，侧面淡蓝色"H2O"标签条，小巧撑满画面居中。

## 二十五F、空水瓶图标 — 皱褶款（单张，品红背景）

**EN:**
```
128x128 pixel art, single empty plastic bottle icon, inventory item style,
top-down 45-degree view, NES limited palette, clean hard pixel edges,
solid magenta background (RGB 255,0,255), no gradient.

A crumpled empty clear plastic water bottle lying on its side,
slightly crushed with wrinkles and creases visible on the plastic body,
white plastic cap still attached, faint blue label partially torn off,
transparent bottle with subtle light grey shading to show hollowness,
a few small droplets of water inside indicating it was recently emptied.
Fills the canvas, centered.
```

**ZH:**
> 128×128像素，单个皱褶空塑料水瓶图标，背包物品风格，斜45度视角，NES红白机配色，硬像素边缘，品红纯色背景(255,0,255)，无渐变。压扁的空透明塑料水瓶侧躺，瓶身轻微压皱带折痕褶皱，白色塑料瓶盖仍在，淡蓝色标签部分撕落，透明瓶身浅灰阴影表现中空，瓶内几滴残余水珠暗示刚被喝空。撑满画面居中。

---

## 二十六、血滴粒子纹理（单张，品红背景）

**EN:**
```
32x32 pixel art, single dark red blood droplet, particle texture style,
NES limited palette, clean hard pixel edges, no anti-aliasing,
solid magenta background (RGB 255,0,255), no gradient.

A small dark crimson blood drop, irregular teardrop shape, about 4-6 pixels wide,
deep red color (#8B0000 to #4A0000 range), slightly darker at the thicker bottom,
bright pixel highlight at the top edge for liquid sheen.
Designed to be used as a GPUParticles2D texture at 2-4px visible size.
```

**ZH:**
> 32×32像素，单个深红血滴，粒子纹理风格，NES红白机配色，硬像素边缘无抗锯齿，品红纯色背景(255,0,255)，无渐变。小型深绯红色血滴，不规则泪滴形，约4-6像素宽，深红色(#8B0000至#4A0000范围)，底部稍深，顶部边缘亮像素高光表现液体光泽。设计用于GPUParticles2D纹理，可视大小2-4像素。

---

## 二十七、枪口火焰粒子纹理（单张，品红背景）

**EN:**
```
64x64 pixel art, single muzzle flash particle texture,
NES limited palette, clean hard pixel edges, no anti-aliasing,
solid magenta background (RGB 255,0,255), no gradient.

A bright starburst muzzle flash, irregular star/jagged shape radiating from center,
core is pure white (#FFFFFF), middle ring bright yellow (#FFFF00),
outer edge fading to orange (#FF8800) then transparent,
jagged rays extending outward in 4-6 directions with varying lengths,
about 40-50 pixels across at widest.
Designed for GPUParticles2D, visible size scales with particle life.
```

**ZH:**
> 64×64像素，单个枪口火焰粒子纹理，NES红白机配色，硬像素边缘无抗锯齿，品红纯色背景(255,0,255)，无渐变。明亮星爆状枪口火焰，不规则星形/锯齿形从中心辐射，核心纯白(#FFFFFF)，中环亮黄(#FFFF00)，外缘渐橙(#FF8800)再透明，锯齿射线朝4-6方向延伸长短不一，最宽处约40-50像素。用于GPUParticles2D，可视大小随粒子寿命缩放。

---

# 🎯 M4A1

## 二十八、主角持 M4A1 站立射击（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.

both hands holding M4A1 carbine shouldered,
all-black metal receiver and barrel, black polymer handguard with heat shield,
collapsible black stock, straight black magazine, vertical foregrip under handguard,
muzzle flash at barrel tip.

Row 1 (top): shoot facing STRAIGHT UP (rear view, barrel points directly upward, both hands holding carbine, only the muzzle tip visible just above the head — rifle is heavily foreshortened from this angle, keep the overall character height compact so feet fit in frame, muzzle flash at barrel tip), 4 recoil frames,
Row 2: shoot facing DOWN (front view, both hands holding carbine shouldered, barrel points down toward viewer — rifle foreshortened, muzzle opening visible facing camera, muzzle flash at barrel tip), 4 recoil frames,
Row 3: shoot facing RIGHT (right profile, both hands holding carbine shouldered pointing right, muzzle flash at barrel tip), 4 recoil frames,
Row 4 (bottom): shoot facing DOWN-RIGHT (diagonal toward bottom-right, both hands holding carbine shouldered, barrel points diagonally down-right, muzzle flash at barrel tip), 4 recoil frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持M4A1卡宾枪抵肩，全黑金属机匣和枪管，黑色聚合物护木带散热孔，可折叠黑色枪托，直形黑色弹匣，护木下方垂直前握把，枪口有火光。行1（顶行）向上射击（背面，枪管指正上方，双手持卡宾枪，仅见枪口在头顶上方——步枪大幅透视缩短，保持整体高度紧凑确保脚不被裁，枪口火光），4帧后座；行2向下射击（正面，双手持卡宾枪抵肩，枪管指向下方朝向镜头——步枪透视缩短，枪口正对镜头可见，枪口火光），4帧后座；行3向右射击（右侧影，双手持卡宾枪抵肩指向右，枪口火光），4帧后座；行4（底行）向右下射击（斜向右下，双手持卡宾枪抵肩，枪管斜指右下，枪口火光下），4帧后座。

---

## 二十九、主角持 M4A1 行走（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.

both hands holding M4A1 carbine at low-ready,
all-black metal receiver and barrel, black polymer handguard with heat shield,
collapsible black stock, straight black magazine, vertical foregrip under handguard.
Carbine held diagonally across body like "/" from right shoulder to left hip.

Row 1 (top): walk facing UP (rear view, carbine held low-ready, barrel points up and away, only muzzle tip and stock visible — body blocks middle of rifle, keep the overall character height compact so feet fit in frame), 4 walk frames: frame1 - left foot steps forward, frame2 - feet together, frame3 - right foot steps forward, frame4 - feet together,
Row 2: walk facing DOWN (front view, carbine held low-ready horizontal across waist, magazine centered), 4 walk frames: frame1 - right foot steps forward, frame2 - feet together, frame3 - left foot steps forward, frame4 - feet together,
Row 3: walk facing RIGHT (right profile, carbine held low-ready pointing forward-right, full rifle visible in side view, legs foreshortened from top-down angle keeping thighs visible and upper body prominent, pronounced walk stride with feet clearly apart and alternating), 4 walk frames: frame1 - right foot strides forward, legs wide apart, weight shifted, frame2 - left foot meets right, legs closer, frame3 - left foot strides forward, legs wide apart, frame4 - right foot meets left, legs closer,
Row 4 (bottom): walk facing DOWN-RIGHT (diagonal toward bottom-right, carbine held low-ready at 45° angle across body, legs foreshortened from top-down diagonal angle keeping thighs visible and upper body prominent, pronounced diagonal walk stride with feet clearly apart and alternating), 4 walk frames: frame1 - right foot strides forward diagonally, legs wide apart, frame2 - left foot meets right, legs closer, frame3 - left foot strides forward diagonally, legs wide apart, frame4 - right foot meets left, legs closer.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持M4A1卡宾枪低姿戒备，全黑金属机匣和枪管，黑色聚合物护木带散热孔，可折叠黑色枪托，直形黑色弹匣，护木下方垂直前握把。卡宾枪斜挎身体如"/"从右肩到左腰。行1（顶行）向上行走（背面，卡宾枪低姿戒备，枪管指向上方远离身体，仅见枪口和枪托——身体遮挡枪身中部），4帧行走；行2向下行走（正面，卡宾枪低姿戒备横于腰间，弹匣居中），4帧行走；行3向右行走（右侧影，卡宾枪低姿戒备指向前右方，侧面可见完整枪身），4帧行走；行4（底行）向右下行走（斜向右下，卡宾枪低姿戒备45°横跨身体下），4帧行走。

---

# 🔫 霰弹枪

## 三十、主角持霰弹枪站立射击（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.

both hands holding a pump-action shotgun shouldered,
thick dark metal barrel, black polymer pump forend with ribbed texture,
dark metal receiver, wooden stock, tubular magazine under barrel,
muzzle flash at barrel tip, wider and more explosive than rifle flash.

Row 1 (top): shoot facing STRAIGHT UP (rear view, barrel points directly upward, both hands holding shotgun, pump forend visible, only the muzzle tip and stock visible — shotgun is heavily foreshortened, keep overall character height compact so feet fit in frame, wide muzzle flash at barrel tip), 4 recoil frames,
Row 2: shoot facing DOWN (front view, both hands holding shotgun shouldered, barrel points down toward viewer — shotgun foreshortened, muzzle opening visible facing camera, wide muzzle flash at barrel tip), 4 recoil frames,
Row 3: shoot facing RIGHT (right profile, both hands holding shotgun shouldered pointing right, full shotgun visible in side view, pump forend and stock clearly visible, wide muzzle flash at barrel tip), 4 recoil frames,
Row 4 (bottom): shoot facing DOWN-RIGHT (diagonal toward bottom-right, both hands holding shotgun shouldered, barrel points diagonally down-right, wide muzzle flash at barrel tip), 4 recoil frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持泵动霰弹枪抵肩，粗黑金属枪管，黑色聚合物泵动前握把带防滑纹，深色金属机匣，木质枪托，枪管下方管状弹仓，枪口有宽大火光（比步枪枪火更爆裂）。行1（顶行）向上射击（背面，枪管指正上方，双手持霰弹枪，泵动前握把可见，仅见枪口和枪托——霰弹枪大幅透视缩短，保持整体高度紧凑确保脚不被裁，宽大火光），4帧后座；行2向下射击（正面，双手持霰弹枪抵肩，枪管指向下方朝向镜头——霰弹枪透视缩短，枪口正对镜头可见，宽大火光），4帧后座；行3向右射击（右侧影，双手持霰弹枪抵肩指向右，侧面可见完整枪身，泵动前握把和枪托清晰可见，宽大火光），4帧后座；行4（底行）向右下射击（斜向右下，双手持霰弹枪抵肩，枪管斜指右下，宽大火光下），4帧后座。

---

## 三十一、主角持霰弹枪行走（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.

both hands holding a pump-action shotgun at low-ready,
thick dark metal barrel, black polymer pump forend with ribbed texture,
dark metal receiver, wooden stock, tubular magazine under barrel.
Shotgun held diagonally across body like "/" from right shoulder to left hip.

Row 1 (top): walk facing UP (rear view, shotgun held low-ready, barrel points up and away, only muzzle tip and stock visible — body blocks middle of shotgun), 4 walk frames,
Row 2: walk facing DOWN (front view, shotgun held low-ready horizontal across waist, receiver centered), 4 walk frames,
Row 3: walk facing RIGHT (right profile, shotgun held low-ready pointing forward-right, full shotgun visible in side view, pump forend and wooden stock clearly visible), 4 walk frames,
Row 4 (bottom): walk facing DOWN-RIGHT (diagonal toward bottom-right, shotgun held low-ready at 45-degree angle across body), 4 walk frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持泵动霰弹枪低姿戒备，粗黑金属枪管，黑色聚合物泵动前握把带防滑纹，深色金属机匣，木质枪托，枪管下方管状弹仓。霰弹枪斜挎身体如"/"从右肩到左腰。行1（顶行）向上行走（背面，霰弹枪低姿戒备，枪管指向上方远离身体，仅见枪口和枪托——身体遮挡枪身中部），4帧行走；行2向下行走（正面，霰弹枪低姿戒备横于腰间，机匣居中），4帧行走；行3向右行走（右侧影，霰弹枪低姿戒备指向前右方，侧面可见完整枪身，泵动前握把和木质枪托清晰可见），4帧行走；行4（底行）向右下行走（斜向右下，霰弹枪低姿戒备45°横跨身体下），4帧行走。

---

# 🏗 场景建筑

## 三十二、银行建筑立面 — 70s 粗野主义风格（单张，品红背景，可用于场景拼接）

**EN:**
```
1024x768 pixel art, single bank building facade,
2.5D top-down perspective — upper part larger (close to camera), lower part smaller (farther), no side view, front face slightly foreshortened with roofline visible,
solid magenta background (RGB 255,0,255),
NES limited palette, clean hard pixel edges, no gradient, no anti-aliasing.

1970s Brutalist American bank branch, 2-story, fills most of canvas width:
- The entire facade is raw exposed concrete (béton brut) with visible wood grain
  formwork texture on the surface, heavy and fortress-like presence.
- Ground floor: deeply recessed entrance with bronze-framed glass double doors
  set far back into the concrete mass, narrow vertical slit windows on both sides
  deeply inset into the thick concrete walls, suggesting maximum security,
  "CITY SAVINGS BANK" in simple bronze metal letters mounted directly on concrete
  above the entrance, a small bronze plaque reading "EST. 1952" beside door.
- Second floor: a single narrow horizontal ribbon window running across the facade,
  deeply recessed into the concrete, dark tinted glass barely revealing interior,
  flat roof edge is a thick concrete slab projecting slightly outward.
- Street level: wide grey concrete steps leading up to the recessed entrance,
  narrow strip of sidewalk along bottom, a concrete planter box with sparse shrubs.
```

**ZH:**
> 1024×768像素，单张银行建筑立面，2.5D正面俯视角——上大下小近大远小无侧面，正面微带透视可见屋顶线，品红纯色背景(255,0,255)，NES红白机配色，硬像素边缘，无渐变无抗锯齿。1970年代粗野主义美国银行分行，二层高，撑满画面宽度：全立面为裸露清水混凝土，表面可见木质模板纹理，厚重如堡垒。底层——深深内凹的入口配青铜框玻璃双开门退入混凝土体量深处，两侧狭窄竖条窗深深嵌入厚墙之内传达极致安全，"CITY SAVINGS BANK"简朴青铜金属字母直接安装在入口上方混凝土面上，门旁小青铜牌"EST. 1952"；二层——单条狭窄横向带状窗横跨立面深深嵌入混凝土，深色玻璃几乎不透内部，平屋顶边缘为厚混凝土板微微外挑；底部路面——宽阔灰色混凝土台阶引向凹入入口，底部窄条人行道，混凝土花槽稀疏灌木。

---

## 三十三、枪店建筑立面 — 50-60s Googie 路边商业风格（单张，品红背景）

**EN:**
```
1024x768 pixel art, single gun shop building facade,
2.5D top-down perspective — upper part larger (close to camera), lower part smaller (farther), no side view, front face slightly foreshortened with roofline visible,
solid magenta background (RGB 255,0,255),
NES limited palette, clean hard pixel edges, no gradient, no anti-aliasing.

1950s-60s Googie style American roadside gun store, 1-story with tall signage,
fills most of canvas width:
- The dominant feature is a huge cantilevered angular upswept roof (butterfly wing shape)
  projecting outward over the storefront, painted pale turquoise with white trim.
- Ground floor: solid cream-colored stucco wall across the entire width —
  NO glass windows showing interior, NO transparent storefront,
  the wall has a bold geometric diamond-pattern accent stripe in turquoise
  running horizontally at eye level,
  a single solid wood door entrance offset to one side, polished chrome handle,
  a large neon sign mounted on the angled roof fascia reading "FIREARMS"
  in warm red neon tubing, with a smaller "AMMO" neon below in blue,
  a metal "WE BUY GUNS" sign mounted on the stucco wall beside the door.
- Second floor (the upper portion of the tall fascia wall): two small clerestory
  windows near the roofline for natural light, frosted glass, no view inside,
  chrome trim around the window frames.
- Street level: wide grey concrete sidewalk, a chrome and vinyl bench near entrance,
  a small metal ashtray stand beside the bench.
```

**ZH:**
> 1024×768像素，单张枪店建筑立面，2.5D正面俯视角——上大下小近大远小无侧面，正面微带透视可见屋顶线，品红纯色背景(255,0,255)，NES红白机配色，硬像素边缘，无渐变无抗锯齿。1950-60年代Googie风格美国路边枪店，单层配高耸招牌，撑满画面宽度：主导元素为一个巨大的悬挑上翘斜屋顶（蝶翼形）伸出店面之上，淡绿松石色配白边。底层——整面奶油色灰泥实心墙横跨全宽——无玻璃橱窗展示内部，无透明店面，墙面配以水平方向醒目绿松石色几何菱形装饰带，单扇实木门偏一侧配抛光镀铬把手，斜面屋顶檐口安装大型霓虹灯牌"FIREARMS"红色霓虹管，下方较小蓝色霓虹"AMMO"，门旁灰泥墙上挂金属"WE BUY GUNS"招牌；二层（高立面墙上部）——靠近屋顶线两扇小型高侧窗引入自然光，磨砂玻璃不透内部，窗框镀铬边条；底部路面——宽阔灰色混凝土人行道，门口镀铬乙烯基长椅，长椅旁小型金属烟灰缸架。

---

## 三十四、警察局建筑立面 — 70s 粗野主义市政风格（单张，品红背景）

**EN:**
```
1024x768 pixel art, single police station building facade,
2.5D top-down perspective — upper part larger (close to camera), lower part smaller (farther), no side view, front face slightly foreshortened with roofline visible,
solid magenta background (RGB 255,0,255),
NES limited palette, clean hard pixel edges, no gradient, no anti-aliasing.

1970s Brutalist civic police precinct building, 2-story, fills canvas width,
authoritative solid presence:
- The entire facade is exposed reinforced concrete with vertical ribbed formwork texture,
  massive and imposing but not unfriendly — a symbol of civic order.
- Ground floor: centered entrance with bronze-framed glass double doors,
  "POLICE" in simple white sans-serif letters on the concrete wall above door,
  a blue police shield emblem mounted beside the lettering,
  tall narrow vertical slit windows on both sides deeply recessed into concrete,
  no bars needed — the deep concrete recess itself provides security,
  a community notice board in bronze frame mounted on wall near entrance.
- Second floor: repeating vertical slit windows matching ground floor rhythm,
  each window recessed into individual concrete bays separated by thick ribs,
  "PRECINCT 13" in white sans-serif letters centered below roofline,
  flat roof with a thick concrete parapet edge, short radio antenna mast,
  small flagpole with city flag at roof corner.
- Street level: wide grey concrete plaza-style sidewalk with geometric scoring lines,
  concrete bollards near entrance.
```

**ZH:**
> 1024×768像素，单张警察局建筑立面，2.5D正面俯视角——上大下小近大远小无侧面，正面微带透视可见屋顶线，品红纯色背景(255,0,255)，NES红白机配色，硬像素边缘，无渐变无抗锯齿。1970年代粗野主义市政警察分局，二层高，撑满画面宽度，权威敦实而不冷漠——城市秩序的象征。全立面裸露钢筋混凝土表面带竖向肋纹模板肌理：底层——居中入口青铜框玻璃双开门，门上方混凝土墙面简洁白色无衬线字"POLICE"，蓝警徽盾牌挂于字旁，两侧高窄竖条窗深深嵌入混凝土无需栅栏——混凝土深凹本身即安全保障，门旁墙面挂青铜框社区公告栏；二层——重复竖条窄窗与底层节奏一致，每扇窗嵌入独立混凝土凹槽由厚肋分隔，檐口下居中白色无衬线字"PRECINCT 13"，平屋顶厚混凝土女儿墙边，短天线杆，屋角小旗杆挂市旗；底部路面——宽阔灰色混凝土广场式人行道带几何切缝线，入口旁混凝土防撞柱。

---

## 三十五、枪店室内 — 50-60s Googie 风格（单张，品红背景）

**EN:**
```
1024x768 pixel art, spacious gun shop interior,
top-down view,
looking straight down into the room from entrance,
no ceiling visible, solid magenta background (RGB 255,0,255),
NES limited palette, clean hard pixel edges, no gradient, no anti-aliasing.

1950s-60s Googie style gun store interior, bright and colorful, no people.
The room feels large and open, all furniture and displays pushed against the walls,
leaving at least 60% of the floor area as empty walking space in the center.

- A sputnik starburst light fixture hangs from the ceiling center,
  casting warm light across the open floor.
- Left wall: compact polished wood gun rack displaying firearms horizontally —
  an M4A1 rifle, an AK-47 rifle, and a pump-action shotgun,
  each with a small white price tag, dark wood rack with red felt lining,
  cream stucco wall behind with the turquoise diamond-pattern accent stripe.
  The rack is narrow and against the wall, not extending far into the room.
- Right wall: slim pegboard display with firearm accessories — slings, magazines,
  cleaning kits in blister packs, chrome wire shelving below holding
  cardboard ammo boxes in neat stacks, visible labels "9mm", "5.56", "7.62",
  a glass and chrome display counter with handguns on grey foam trays.
  All right-side furniture kept shallow against the wall.
- Far wall: a vintage cash register on a small counter.
- Center floor: spacious open grey linoleum tile floor
  with a subtle pale turquoise stripe pattern,
  mostly empty for walking, all items are small relative to the canvas size.
```

**ZH:**
> 1024×768像素，宽敞枪店室内，正面俯视平面视角，从入口正面直视室内，无天花板，品红纯色背景(255,0,255)，NES红白机配色，硬像素边缘，无渐变无抗锯齿。1950-60年代Googie风格枪店室内，明亮色彩缤纷，无人。房间感觉宽敞开阔，所有家具和陈列品靠墙摆放，中央至少60%的地板面积为空旷行走区。天花中央悬挂人造卫星星爆形吊灯投下暖光照亮开阔地板；左墙——紧凑抛光木制枪架水平陈列枪械——一把M4A1步枪、一把AK-47步枪、一把泵动式霰弹枪，每把挂白色小价签，深色木架配红色毡垫，奶油色灰泥墙面带绿松石色菱形装饰带，枪架窄小贴墙不延伸至房间中央；右墙——细长钉板展示架挂枪械配件——枪带、弹匣、吸塑包装清洁套装，下方镀铬钢丝层架整齐叠放纸板弹药盒标签"9mm""5.56""7.62"，玻璃与镀铬展示柜台内手枪置于灰色泡沫托盘，右侧所有家具保持浅贴墙；远处墙面小柜台上放复古收银机；中央地面——宽敞开阔的灰色亚麻油地毡地砖带淡绿松石条纹纹样，大部分空旷供行走，所有物件相对于画布尺寸较小。

---

## 三十六、银行大堂室内 — 70s 粗野主义内部（单张，品红背景，与立面所见一致）

**EN:**
```
1024x768 pixel art, bank lobby interior,
top-down view, looking straight down into the lobby,
no ceiling visible, solid magenta background (RGB 255,0,255),
NES limited palette, clean hard pixel edges, no gradient, no anti-aliasing.

1970s Brutalist bank lobby, warm wood against raw concrete, earthy palette, no people, spacious and open:
- The interior walls are the same exposed concrete as the exterior, but softened
  by warm interior lighting and natural materials.
- Left side: a long teller counter made of dark walnut wood with a polished granite top,
  kept shallow against the wall, incandescent pendant lights above,
  leaving most of the left floor area open.
- Right side: waiting lounge with low-slung brown leather and chrome chairs
  pushed against the wall, indoor plants — large monstera and ferns in corners,
  a textured concrete accent wall with a large abstract geometric wall tapestry
  in rust orange and avocado green, all kept close to the wall.
- Center rear: the vault door visible — a massive circular polished steel door
  with spokes and a large combination dial, set into the concrete back wall,
  dramatically lit, a small "SAFE DEPOSIT" sign in bronze above it.
- Center floor: spacious open dark brown quarry tile floor
  with subtle earth-tone variation, mostly empty for walking,
  the narrow horizontal ribbon windows from the exterior cast dramatic
  horizontal bands of natural light across the lobby.
- Matches the exterior: the narrow ribbon window is the source of interior light.
```

**ZH:**
> 1024×768像素，银行大堂室内，正面俯视平面视角，从上方俯视大堂内部，无天花板，品红纯色背景(255,0,255)，NES红白机配色，硬像素边缘，无渐变无抗锯齿。1970年代粗野主义银行大堂，暖木与粗混凝土对撞，大地色系，无人，宽敞开阔：室内墙面与外立面同为裸露混凝土，但被温暖室内灯光和天然材料柔化。左侧——长条深胡桃木柜员柜台配抛光花岗岩台面，紧贴墙壁不占用中央空间，头顶白炽吊灯，左侧大部分地板留空；右侧——等候休息区配低矮棕色皮革镀铬椅紧靠墙壁，角落栽大型龟背竹和蕨类，一面肌理混凝土装饰墙挂大型抽象几何挂毯铁锈橙与鳄梨绿色调，所有家具贴近墙壁；中央后方——可见金库门——一扇巨大的圆形抛光钢门带辐条和大号密码转盘嵌入混凝土后墙，戏剧化照明，上方小青铜牌"SAFE DEPOSIT"；中央地面——宽敞开阔的深棕色方形陶土地砖带微妙大地色变化，大部分空旷供行走，外立面的窄横向带状窗将自然光以戏剧化水平光带投洒大堂。与外观一致：窄带状窗即为室内光源。

---

# 🚁 载具

## 三十七、运输直升机（4行×4列，4方向，4帧旋翼动画）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows),
top-down 45-degree view, same helicopter in all frames,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, clean hard pixel edges, no gradient, no anti-aliasing.

A civilian utility helicopter, Bell 206 JetRanger style, white body with navy blue stripes,
rounded nose with greenhouse windshield, two main rotor blades forming a blurred
spinning disc above, thin tail boom extending back, small tail rotor at tip,
two metal landing skids below, sliding side door open showing dark cabin interior,
no weapons, no military markings.

Each row is one facing direction, each column is one rotor animation frame (4 frames
of rotor blur at slightly different rotation angles for spinning effect):

Row 1 (top): facing DOWN (front view, helicopter points toward bottom of canvas,
  nose facing viewer, cockpit windscreen centered, skids visible below),
  4 rotor animation frames
Row 2: facing UP (rear view, helicopter points toward top of canvas,
  tail rotor visible in front, engine exhaust above cabin, back of skids),
  4 rotor animation frames
Row 3: facing RIGHT (right profile, helicopter points right, full side silhouette,
  long tail boom extending right, sliding door visible on near side),
  4 rotor animation frames
Row 4 (bottom): facing DOWN-RIGHT (diagonal toward bottom-right, helicopter at 45°,
  body diagonal, both skids partially visible),
  4 rotor animation frames

The helicopter should be about 2/3 the canvas height, leaving room for the rotor disc.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），斜45度顶视角，全帧同一架直升机，品红纯色背景(255,0,255)，帧间4px品红间隔，NES红白机配色，硬像素边缘，无渐变无抗锯齿。民用通用直升机，白色机身配深蓝条纹，贝尔206风格，圆形机头配温室式挡风玻璃，两片主旋翼形成模糊旋转圆盘罩于顶部，细长尾梁向后延伸末端小型尾旋翼，底部两条金属滑橇式起落架，侧舱窗可见内部座椅，无武装无军用标记。每行为一个朝向每列为旋翼动画帧（4帧旋翼模糊略微不同旋转角度产生旋转效果）：行1（顶行）——向下面朝下（正面，机头朝向画布下方朝观众，驾驶舱挡风玻璃居中，底部可见滑橇），4帧旋翼动画；行2——向上面朝上（背面，机头朝向画布上方，前方可见尾旋翼，机舱上方引擎排气口，滑橇后部），4帧旋翼动画；行3——向右面朝右（右侧面，机头朝右，全长侧面剪影，长尾梁右伸，近侧舱窗可见），4帧旋翼动画；行4（底行）——向右下（斜向右下，机身45°斜角，双滑橇部分可见下），4帧旋翼动画。直升机约占画布高度2/3为旋翼圆盘留出空间。

---

## 三十八、武装直升机 — 银黑配色（4行×4列，4方向，4帧旋翼动画）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows),
top-down 45-degree view, same helicopter in all frames,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, clean hard pixel edges, no gradient, no anti-aliasing.

A military attack helicopter, AH-1 Cobra style, silver and black color scheme,
sleek narrow fuselage, silver metallic body with black tiger-stripe camo bands,
pointed nose with chin-mounted minigun turret, tandem two-seat cockpit with
dark tinted bubble canopies, stubby wing stubs on both sides each carrying
two rocket pods, two main rotor blades forming a blurred spinning disc above,
thin tail boom, small tail rotor, two metal skid landing gear below.

Row 1 (top): facing DOWN (front view, nose toward viewer, chin gun centered,
  stub wings visible both sides, skids below), 4 rotor animation frames
Row 2: facing UP (rear view, tail rotor visible in front, engine exhaust above,
  back of tandem canopies, rocket pods on wing stubs), 4 rotor animation frames
Row 3: facing RIGHT (right profile, full side silhouette, long tail boom right,
  cockpit profile, wing stub with rocket pod clearly visible),
  4 rotor animation frames
Row 4 (bottom): facing DOWN-RIGHT (diagonal toward bottom-right, body at 45°,
  both wing stubs partially visible, aggressive stance),
  4 rotor animation frames

Helicopter about 2/3 canvas height, rotor disc filling upper portion.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），斜45度顶视角，全帧同一架武装直升机，品红纯色背景(255,0,255)，帧间4px品红间隔，NES红白机配色，硬像素边缘，无渐变无抗锯齿。军用武装直升机，AH-1"眼镜蛇"风格，银黑配色，流线型窄机身，银色金属机身配黑色虎纹迷彩条纹，尖头机鼻下方颏部安装加特林机枪炮塔，串列双座座舱配深色气泡式舱盖，两侧短翼挂架各带两具火箭发射巢，两片主旋翼形成模糊旋转圆盘罩于顶部，细长尾梁末端小型尾旋翼，底部双金属滑橇起落架。行1（顶行）——向下（正面，机头朝观众，颏部机枪居中，短翼两侧可见，滑橇下方），4帧旋翼动画；行2——向上（背面，前方可见尾旋翼，引擎排气口上方，串列座舱后部，短翼挂火箭巢），4帧旋翼动画；行3——向右（右侧面，全长剪影，尾梁右伸，座舱侧面轮廓，短翼挂火箭巢清晰可见），4帧旋翼动画；行4（底行）——向右下（斜向右下，机身45°，双短翼部分可见，攻击姿态下），4帧旋翼动画。直升机约占画布高度2/3旋翼圆盘填充上部。

---

## 三十九、黑白民用直升机 — 横向静态（单张，品红背景，场景摆设）

**EN:**
```
1024x512 pixel art, single unarmed helicopter, 2.5D slight top-down view,
viewer sees both the top surface and the right side of the helicopter simultaneously,
facing RIGHT, solid magenta background (RGB 255,0,255),
NES limited palette, clean hard pixel edges, no gradient, no anti-aliasing.

A parked civilian helicopter, rotor blades stopped and drooping slightly,
silver and black paint scheme:
- silver metallic fuselage, glossy black belly stripe full length,
  top of fuselage and engine cowling clearly visible from the elevated angle,
- rounded nose, bubble windshield, black window frames,
- two long main rotor blades at rest, seen from above extending left and slightly forward,
  the top surface of both blades visible,
- thin black tail boom extending right, top of tail boom visible,
  small black tail rotor at tip,
- two metal landing skids below, shadow beneath,
- sliding side door on the right side of fuselage, closed.

Helicopter fills canvas horizontally, facing right, centered.
```

**ZH:**
> 1024×512像素，单张无武装直升机，2.5D微俯视角，观众同时看到直升机顶部和右侧面，面朝右，品红纯色背景(255,0,255)，NES红白机配色，硬像素边缘，无渐变无抗锯齿。停泊的民用直升机，旋翼静止微微下垂，银黑配色——银色金属机身全长亮黑腰线，俯视角可见机身顶部和引擎整流罩顶面，圆形机头气泡式挡风玻璃黑色窗框，两根长主旋翼静止从上方可见向左微前伸展可见叶片顶面，黑色细尾梁右伸可见尾梁顶部末端小黑尾旋翼，底部双金属滑橇下方投影，机身右侧侧滑门关闭。直升机横向撑满画布朝右居中。

---

## 三十九点五、全副武装特警持M4A1行走（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

Fully armed SWAT tactical officer, muscular but lean build:
black tactical helmet with flip-down visor, slight reflection,
black ballistic vest with "POLICE" in white across chest,
shoulder pauldrons, knee pads, tactical belt with magazine pouches,
dark navy/black uniform, heavy black tactical boots.

Both hands holding a black M4A1 carbine rifle at low-ready:
M4A1 has a RIS handguard with rails, vertical foregrip, collapsible stock,
30-round curved magazine, A2 flash hider, black finish throughout.
Rifle held diagonally across body at low-ready position.

Row 1 (top): walk facing UP (rear view, M4A1 held low-ready, barrel points up and away — body blocks middle of rifle, only muzzle and stock visible), 4 walk frames,
Row 2: walk facing DOWN (front view, M4A1 held low-ready horizontal across waist, receiver centered), 4 walk frames,
Row 3: walk facing RIGHT (right profile, M4A1 held low-ready pointing forward-right, full rifle visible in side view, RIS handguard and collapsible stock clearly visible), 4 walk frames,
Row 4 (bottom): walk facing DOWN-RIGHT (diagonal toward bottom-right, M4A1 held low-ready at 45-degree angle across body), 4 walk frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，正面俯视平面视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。全副武装特警战术人员，肌肉结实但精瘦：黑色战术头盔带可翻下护目镜微反光，黑色防弹背心胸印白色"POLICE"字样，护肩、护膝、战术腰带宽配弹匣包，深藏青/黑色制服，重型黑色战术靴。双手持黑色M4A1卡宾步枪低姿戒备：M4A1带RIS四面导轨护木、垂直前握把、伸缩枪托、30发弯曲弹匣、A2消焰器，全黑涂装。步枪低姿斜挎身体。行1（顶行）向上行走（背面，M4A1低姿戒备，枪管指向上方远离身体——身体遮挡枪身中部，仅见枪口和枪托），4帧行走；行2向下行走（正面，M4A1低姿戒备横于腰间，机匣居中），4帧行走；行3向右行走（右侧影，M4A1低姿戒备指向前右方，侧面可见完整枪身，RIS护木和伸缩枪托清晰可见），4帧行走；行4（底行）向右下行走（斜向右下，M4A1低姿戒备45°横跨身体下），4帧行走。

## 三十九点六、全副武装特警持M4A1射击（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

Fully armed SWAT tactical officer, muscular but lean build:
black tactical helmet with flip-down visor, slight reflection,
black ballistic vest with "POLICE" in white across chest,
shoulder pauldrons, knee pads, tactical belt with magazine pouches,
dark navy/black uniform, heavy black tactical boots.

Both hands holding a black M4A1 carbine rifle at shoulder, firing stance:
M4A1 has a RIS handguard with rails, vertical foregrip, collapsible stock,
30-round curved magazine, A2 flash hider, black finish throughout.
Rifle shouldered, stock against shoulder, barrel pointing forward.

Row 1 (top): shoot facing UP (rear view, rifle aligned with the vertical centerline of the body, barrel points straight forward away from viewer — body completely blocks the gun, only the muzzle tip peeks out directly above center of shoulders, no other gun parts visible, gun strictly vertical not angled), 4 shoot frames with recoil,
Row 2: shoot facing DOWN (front view, rifle aligned with the vertical centerline of the body, barrel points straight forward — extreme foreshortening along the vertical axis, barrel appears as a short vertical stub centered on the chest, receiver compressed to a squat block directly below chin, hands on grip and foregrip visible, gun strictly vertical not angled), 4 shoot frames with recoil,
Row 3: shoot facing RIGHT (right profile, M4A1 fully visible at full length — long barrel, RIS handguard, receiver, collapsible stock all clearly shown, rifle parallel to ground), 4 shoot frames with recoil,
Row 4 (bottom): shoot facing DOWN-RIGHT (diagonal toward bottom-right, M4A1 at 45-degree angle across body, barrel slightly foreshortened but most of rifle visible, stock tucked into shoulder), 4 shoot frames with recoil.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，正面俯视平面视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。全副武装特警战术人员，肌肉结实但精瘦：黑色战术头盔带可翻下护目镜微反光，黑色防弹背心胸印白色"POLICE"字样，护肩、护膝、战术腰带宽配弹匣包，深藏青/黑色制服，重型黑色战术靴。双手持黑色M4A1卡宾步枪抵肩射击姿势：M4A1带RIS四面导轨护木、垂直前握把、伸缩枪托、30发弯曲弹匣、A2消焰器，全黑涂装。步枪抵肩，枪托贴肩，枪管指向前方。行1（顶行）向上射击（背面，步枪对齐身体竖直中线，枪管直指前方远离观众——身体完全遮挡枪身，仅枪口尖端从双肩正中上方露出，看不见其他枪身部件，枪身严格竖直不偏斜），4帧射击带后坐力；行2向下射击（正面，步枪对齐身体竖直中线，枪管直指前方——沿竖直轴极度透视缩短，枪管呈现为胸前正中短竖柱，机匣压缩为矮方块紧贴下巴下方，双手握把和前握把可见，枪身严格竖直不偏斜），4帧射击带后坐力；行3向右射击（右侧影，M4A1全长完整可见——长枪管、RIS护木、机匣、伸缩枪托全部清晰展示，枪身平行地面），4帧射击带后坐力；行4（底行）向右下射击（斜向右下，M4A1 45°斜挎身体，枪管微透视缩短但大部分枪身可见，枪托抵肩下），4帧射击带后坐力。

---

## 三十九点七、雇佣兵持M4A1行走（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

Veteran mercenary, rugged experienced fighter:
black tactical cap, stubble beard, dark aviator sunglasses,
black tactical vest over a dark grey shirt, no markings or insignia,
cargo pants, black combat boots,
utility belt with mixed pouches, a machete strapped to one leg,
rolled sleeves showing forearm tattoos — military designs.

Both hands holding a black M4A1 carbine rifle at low-ready:
M4A1 has a RIS handguard with rails, vertical foregrip, collapsible stock,
30-round curved magazine, worn black finish with minor scratches.
Rifle held diagonally across body at low-ready position.

Row 1 (top): walk facing UP (rear view, M4A1 held low-ready, barrel points up and away — body blocks middle of rifle, only muzzle and stock visible), 4 walk frames,
Row 2: walk facing DOWN (front view, M4A1 held low-ready horizontal across waist, receiver centered), 4 walk frames,
Row 3: walk facing RIGHT (right profile, M4A1 held low-ready pointing forward-right, full rifle visible in side view), 4 walk frames,
Row 4 (bottom): walk facing DOWN-RIGHT (diagonal toward bottom-right, M4A1 held low-ready at 45-degree angle across body), 4 walk frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，正面俯视平面视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。老练雇佣兵，饱经风霜的战士：黑色战术帽，胡茬脸，深色飞行员墨镜，黑色战术背心内衬深灰衬衫，无任何徽章标识，多袋工装裤，黑色作战靴，多功能腰带混搭弹匣包，单腿绑一把砍刀，卷袖露前臂纹身——军旅图案。双手持黑色M4A1卡宾步枪低姿戒备：M4A1带RIS四面导轨护木、垂直前握把、伸缩枪托、30发弯曲弹匣，磨损黑色涂装带细小划痕。步枪低姿斜挎身体。行1（顶行）向上行走（背面，M4A1低姿戒备，枪管指向上方远离身体——身体遮挡枪身中部，仅见枪口和枪托），4帧行走；行2向下行走（正面，M4A1低姿戒备横于腰间，机匣居中），4帧行走；行3向右行走（右侧影，M4A1低姿戒备指向前右方，侧面可见完整枪身），4帧行走；行4（底行）向右下行走（斜向右下，M4A1低姿戒备45°横跨身体下），4帧行走。

## 三十九点八、雇佣兵持M4A1射击（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

Veteran mercenary, rugged experienced fighter:
black tactical cap, stubble beard, dark aviator sunglasses,
black tactical vest over a dark grey shirt, no markings or insignia,
cargo pants, black combat boots,
utility belt with mixed pouches, a machete strapped to one leg,
rolled sleeves showing forearm tattoos — military designs.

Both hands holding a black M4A1 carbine rifle at shoulder, firing stance:
M4A1 has a RIS handguard with rails, vertical foregrip, collapsible stock,
30-round curved magazine, worn black finish with minor scratches.
Rifle shouldered, stock against shoulder, barrel pointing forward.

Row 1 (top): shoot facing UP (rear view, rifle aligned with the vertical centerline of the body, barrel points straight forward away from viewer — body completely blocks the gun, only the muzzle tip peeks out directly above center of shoulders, no other gun parts visible, gun strictly vertical not angled), 4 shoot frames with recoil,
Row 2: shoot facing DOWN (front view, rifle aligned with the vertical centerline of the body, barrel points straight forward — extreme foreshortening along the vertical axis, barrel appears as a short vertical stub centered on the chest, receiver compressed to a squat block directly below chin, hands on grip and foregrip visible, gun strictly vertical not angled), 4 shoot frames with recoil,
Row 3: shoot facing RIGHT (right profile, M4A1 fully visible at full length — long barrel, RIS handguard, receiver, collapsible stock all clearly shown, rifle parallel to ground), 4 shoot frames with recoil,
Row 4 (bottom): shoot facing DOWN-RIGHT (diagonal toward bottom-right, M4A1 at 45-degree angle across body, barrel slightly foreshortened but most of rifle visible, stock tucked into shoulder), 4 shoot frames with recoil.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，正面俯视平面视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。老练雇佣兵，饱经风霜的战士：黑色战术帽，胡茬脸，深色飞行员墨镜，黑色战术背心内衬深灰衬衫，无任何徽章标识，多袋工装裤，黑色作战靴，多功能腰带混搭弹匣包，单腿绑一把砍刀，卷袖露前臂纹身——军旅图案。双手持黑色M4A1卡宾步枪抵肩射击姿势：M4A1带RIS四面导轨护木、垂直前握把、伸缩枪托、30发弯曲弹匣，磨损黑色涂装带细小划痕。步枪抵肩，枪托贴肩，枪管指向前方。行1（顶行）向上射击（背面，步枪对齐身体竖直中线，枪管直指前方远离观众——身体完全遮挡枪身，仅枪口尖端从双肩正中上方露出，看不见其他枪身部件，枪身严格竖直不偏斜），4帧射击带后坐力；行2向下射击（正面，步枪对齐身体竖直中线，枪管直指前方——沿竖直轴极度透视缩短，枪管呈现为胸前正中短竖柱，机匣压缩为矮方块紧贴下巴下方，双手握把和前握把可见，枪身严格竖直不偏斜），4帧射击带后坐力；行3向右射击（右侧影，M4A1全长完整可见——长枪管、RIS护木、机匣、伸缩枪托全部清晰展示，枪身平行地面），4帧射击带后坐力；行4（底行）向右下射击（斜向右下，M4A1 45°斜挎身体，枪管微透视缩短但大部分枪身可见，枪托抵肩下），4帧射击带后坐力。

---

## 三十九点九、帮派分子持AK47行走（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

Street gang member, rough urban look:
black bandana or durag on head, gold chain visible on neck,
white tank top or loose basketball jersey, baggy jeans sagging slightly,
black sneakers, no armor or tactical gear,
sleeve tattoos on both arms — gang symbols and script text.

Both hands holding an AK-47 assault rifle at low-ready:
AK-47 has a distinctive curved 30-round banana magazine, wooden foregrip and stock,
exposed gas tube above barrel, dark metal receiver, sling hanging loose.
Rifle held diagonally across body at low-ready position, gangster style.

Row 1 (top): walk facing UP (rear view, AK-47 held low-ready, barrel points up and away — body blocks middle of rifle, only muzzle and wooden stock visible), 4 walk frames,
Row 2: walk facing DOWN (front view, AK-47 held low-ready horizontal across waist, curved magazine clearly visible), 4 walk frames,
Row 3: walk facing RIGHT (right profile, AK-47 held low-ready pointing forward-right, full rifle visible — wooden stock, curved magazine, exposed gas tube), 4 walk frames,
Row 4 (bottom): walk facing DOWN-RIGHT (diagonal toward bottom-right, AK-47 held low-ready at 45-degree angle across body), 4 walk frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，正面俯视平面视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。街头帮派分子，粗犷城市风：黑色头巾或杜拉格包头，金链露颈，白色工字背心或宽松篮球背心，松垮牛仔裤微露腰，黑色运动鞋，无护甲战术装备，双臂花臂纹身——帮派符号和草写文字。双手持AK-47突击步枪低姿戒备：AK-47带标志性弯曲30发香蕉弹匣，木质前护木和枪托，枪管上方裸露导气管，深色金属机匣，枪背带松散垂挂。步枪低姿斜挎身体帮派风格。行1（顶行）向上行走（背面，AK-47低姿戒备，枪管指向上方远离身体——身体遮挡枪身中部，仅见枪口和木质枪托），4帧行走；行2向下行走（正面，AK-47低姿戒备横于腰间，弯曲弹匣清晰可见），4帧行走；行3向右行走（右侧影，AK-47低姿戒备指向前右方，完整枪身可见——木质枪托、弯曲弹匣、裸露导气管），4帧行走；行4（底行）向右下行走（斜向右下，AK-47低姿戒备45°横跨身体下），4帧行走。

## 三十九点十、帮派分子持AK47射击（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

Street gang member, rough urban look:
black bandana or durag on head, gold chain visible on neck,
white tank top or loose basketball jersey, baggy jeans sagging slightly,
black sneakers, no armor or tactical gear,
sleeve tattoos on both arms — gang symbols and script text.

Both hands holding an AK-47 assault rifle at shoulder, firing stance:
AK-47 has a distinctive curved 30-round banana magazine, wooden foregrip and stock,
exposed gas tube above barrel, dark metal receiver, sling hanging loose.
Rifle shouldered, wooden stock against shoulder, barrel pointing forward.

Row 1 (top): shoot facing UP (rear view, rifle aligned with the vertical centerline of the body, barrel points straight forward away from viewer — body completely blocks the gun, only the muzzle tip peeks out directly above center of shoulders, no other gun parts visible, gun strictly vertical not angled), 4 shoot frames with recoil,
Row 2: shoot facing DOWN (front view, rifle aligned with the vertical centerline of the body, barrel points straight forward — extreme foreshortening along the vertical axis, barrel appears as a short vertical stub centered on the chest, curved magazine compressed to a squat block below, hands on grip and foregrip visible, gun strictly vertical not angled), 4 shoot frames with recoil,
Row 3: shoot facing RIGHT (right profile, AK-47 fully visible at full length — wooden stock, dark receiver, exposed gas tube, curved banana magazine, wooden foregrip all clearly shown, rifle parallel to ground), 4 shoot frames with recoil,
Row 4 (bottom): shoot facing DOWN-RIGHT (diagonal toward bottom-right, AK-47 at 45-degree angle across body, curved magazine and wooden stock clearly visible), 4 shoot frames with recoil.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，正面俯视平面视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。街头帮派分子，粗犷城市风：黑色头巾或杜拉格包头，金链露颈，白色工字背心或宽松篮球背心，松垮牛仔裤微露腰，黑色运动鞋，无护甲战术装备，双臂花臂纹身——帮派符号和草写文字。双手持AK-47突击步枪抵肩射击姿势：AK-47带标志性弯曲30发香蕉弹匣，木质前护木和枪托，枪管上方裸露导气管，深色金属机匣，枪背带松散垂挂。步枪抵肩，木质枪托贴肩，枪管指向前方。行1（顶行）向上射击（背面，步枪对齐身体竖直中线，枪管直指前方远离观众——身体完全遮挡枪身，仅枪口尖端从双肩正中上方露出，看不见其他枪身部件，枪身严格竖直不偏斜），4帧射击带后坐力；行2向下射击（正面，步枪对齐身体竖直中线，枪管直指前方——沿竖直轴极度透视缩短，枪管呈现为胸前正中短竖柱，弯曲弹匣压缩为下方矮方块，双手握把和前握把可见，枪身严格竖直不偏斜），4帧射击带后坐力；行3向右射击（右侧影，AK-47全长完整可见——木质枪托、深色机匣、裸露导气管、弯曲香蕉弹匣、木质前护木全部清晰展示，枪身平行地面），4帧射击带后坐力；行4（底行）向右下射击（斜向右下，AK-47 45°斜挎身体，弯曲弹匣和木质枪托清晰可见下），4帧射击带后坐力。

---

## 三十九点十一、帮派首领空手站立（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid (4 columns x 4 rows), same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

Latino male gang leader, late 30s, slicked-back dark hair with grey streaks at temples,
thick carefully-groomed goatee with grey flecks, deep-set eyes with a hard commanding stare,
heavy gold chain with a thick rope-style link around the neck, hangs visibly over the chest,
black short-sleeve guayabera button-up shirt (hidden buttons, straight hem) with subtle white embroidery stripes,
rolled-up sleeves showing full-sleeve tattoos on both forearms — intricate gang iconography and script,
dark charcoal pressed trousers (not jeans), polished black leather dress shoes with subtle shine,
multiple heavy gold rings on fingers of both hands,
thick cigar clenched in the corner of mouth, faint wisp of grey smoke curling up 2-3 pixels,
slightly heavier muscular build than regular gang members — the well-fed boss physique,
unarmed, hands loose at sides with fingers slightly curled (ring-adorned knuckles visible),
upright commanding posture, chest slightly puffed, elbows slightly out — the don't-mess-with-me stance.

Row 1 (top): stand facing UP (rear view, slicked-back hair visible from behind, broad shoulders,
guayabera back panel with embroidery stripe pattern faintly visible, gold chain clasp at nape,
trousers crease line down center, polished shoes from behind, short legs, body taller than legs), 1 idle frame,
Row 2: stand facing DOWN (front view, face with goatee and cigar fully visible, thick gold chain
draped over chest, guayabera front with embroidery detail, gold rings on fingers visible at sides,
short legs, body taller than legs), 1 idle frame,
Row 3: stand facing RIGHT (right profile, slicked-back hair profile, cigar jutting from mouth corner,
gold chain draping across chest in profile, guayabera sleeve rolled up showing forearm tattoos,
gold rings visible on hand at side, polished shoe profile, short legs, body taller than legs), 1 idle frame,
Row 4 (bottom): stand facing DOWN-RIGHT (diagonal toward bottom-right, body at 45° angle,
goatee and cigar visible from diagonal angle, chain and guayabera chest detail visible,
rings glint on both hands at sides, short legs, body taller than legs), 1 idle frame.
NOTE: All 4 directions hand-drawn. Asymmetric details — cigar always in right corner of mouth,
tattoo patterns differ per arm — would break if mirrored.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。拉丁裔男性帮派首领，年近40，黑发后梳太阳穴灰白挑染，浓密精心修剪山羊胡夹灰白须，深陷双眼冷厉威慑注视，颈挂粗麻花链节式厚金链垂于胸前，黑色短袖瓜亚贝拉衬衫（隐扣直摆）带淡白刺绣竖条纹，卷袖露前臂通体纹身——精细帮派图腾和草写文字，深炭灰笔挺西裤（非牛仔裤），锃亮黑色漆皮正装皮鞋微反光，双手多枚厚重金戒指，嘴角斜叼粗雪茄微缕灰烟2-3像素上卷，体型比普通帮派分子稍壮——吃好喝好的老大身材，徒手无武器，双手松散垂两侧手指微蜷（戒指关节可见），挺立威压站姿胸微挺肘微外扩——别惹我的气场。行1（顶行）向上站立（背面，后脑可见后梳发，宽肩，瓜亚贝拉背板刺绣条纹隐约可见，颈后金链扣，西裤中缝线，皮鞋后视角，短腿，身体比腿长），1帧待机；行2向下站立（正面，面部山羊胡和雪茄完全可见，粗金链垂胸，瓜亚贝拉正面刺绣细节，双手金戒垂两侧清晰可见，短腿，身体比腿长），1帧待机；行3向右站立（右侧影，后梳发侧影，嘴角雪茄突出，金链侧影垂胸，瓜亚贝拉卷袖露前臂纹身，手侧金戒可见，皮鞋侧影，短腿，身体比腿长），1帧待机；行4（底行）向右下站立（斜向右下，身体45°角，斜角可见山羊胡和雪茄，链与瓜亚贝拉前胸细节可见，双手戒指闪，短腿，身体比腿长），1帧待机。注意：4方向全部手绘。不对称细节——雪茄始终在右嘴角，两臂纹身图案不同——镜像会穿帮。

---

## 四十、废弃工业工地野外地图（单张，品红边界）

**EN:**
```
1024x768 pixel art, abandoned industrial construction yard exterior map scene,
top-down view, NES limited palette, dirty industrial earth tones,
clean hard pixel edges, no gradient, no anti-aliasing,
solid magenta background (RGB 255,0,255) for map boundary edges.

An open outdoor industrial wasteland with multiple dirt roads crisscrossing:
- Multiple dirt paths winding through the area — wide enough for vehicle travel,
  tire tracks in dried mud, some paths overgrown with weeds reclaiming the edges,
  one main road cutting diagonally across, smaller paths branching off
- Upper area: the exterior of a massive abandoned factory dominates — tall red brick
  walls with broken windows, a collapsed section of roof visible, smokestack leaning,
  large roll-up doors rusted shut, "DANGER" and "CONDEMNED" signs faded on walls,
  barbed wire fence partially torn down around the perimeter
- Left side: stacks of rusted steel pipes and I-beams, a pile of gravel and sand
  half-covered by weathered blue tarp, a parked rusted-out bulldozer with flat tires,
  orange construction cones faded and cracked
- Right side: concrete foundation of an unfinished building — rebar sticking up,
  wooden construction forms rotting, piles of broken bricks and cinder blocks,
  a cement mixer covered in rust, scattered hard hats and tools among weeds
- Center: a large open dirt clearing where dirt roads intersect — dried mud puddles,
  scattered debris from the factory, a burned-out vehicle shell on cinder blocks,
  makeshift fire barrel with ash around it
- Lower area: chain-link fence perimeter with a torn-open gate barely hanging,
  a small guard shack with smashed windows and graffiti, beyond the fence —
  overgrown field with tall dry grass and scrub bushes, more dirt paths leading off
- Small details: scattered oil drums, wooden cable spools used as tables,
  a tipped-over porta-potty, garbage bags torn open by animals, weeds growing
  through cracks everywhere, crows on the fence

The factory exterior is the landmark — visible from all paths converging toward it.
At least 50% of the area is open paths and clearings for combat movement.
```

**ZH:**
> 1024×768像素，废弃工业工地野外地图场景，俯视视角，NES红白机配色，脏工业土色系，硬像素边缘，无渐变无抗锯齿，品红纯色背景(255,0,255)作地图边界。开阔户外工业废土，多条土路交错纵横——多条土路蜿蜒穿越区域，宽可通车，干泥上轮胎印迹，部分路面被野草蚕食边缘，一条主路斜穿对角，小路分支出去；上方区域：巨型废弃工厂外观占据——高红砖墙破窗遍布，一段屋顶塌陷可见，烟囱倾斜，大型卷帘门锈死，"危险""已查封"标识褪色贴墙，刺铁丝围栏部分拉倒绕周边；左侧：成堆锈蚀钢管与工字钢，碎石沙堆被风化蓝防水布半盖，一辆锈烂推土机轮胎全瘪停着，橙色施工锥褪色开裂；右侧：未完工建筑混凝土地基——钢筋直立参差，木模板腐朽，碎砖与煤渣砖堆，水泥搅拌机满锈，散落安全帽和工具掩于杂草；中央：土路交汇处大块空地——干涸泥水坑，工厂散落碎屑，一辆烧毁车壳架在煤渣砖上，临时火桶周围落灰；下方区域：链环围栏边界配被扯开半挂的铁门，小警卫亭玻璃碎裂满涂鸦，围栏外——杂草丛生野地高枯草与灌丛，更多土路延伸出去；小细节：散落油桶、木电缆盘当桌子、侧翻移动厕所、动物撕开的垃圾袋、野草从各处裂缝钻出、乌鸦停围栏上。工厂外观是地标——所有路径汇聚引向它。至少50%区域为开阔路径和空地供战斗移动。

---

# 🧩 杂物 & 碎片

## 四十、碎片粒子纹理（8×8，品红背景）

**EN:**
```
8x8 pixel art, single small white debris fragment,
solid magenta background (RGB 255,0,255),
irregular sharp shape, bright white with light grey edge,
NES limited palette, clean hard edges, no anti-aliasing.
```

**ZH:**
> 8×8像素，单个白色小碎片粒子纹理，品红纯色背景(255,0,255)，不规则锐利形状，亮白配浅灰边缘，NES红白机配色，硬像素边缘无抗锯齿。

---

## 四十一、杂物图标组（128×128，4×1，品红背景）

**EN:**
```
128x128 pixel art sprite sheet, 4 columns x 1 row, 4 junk item icons,
top-down 45-degree view, solid magenta background (RGB 255,0,255),
4px gap between items, NES limited palette, clean hard edges.

Col 1: rusty metal screw, silver-grey with brown rust spots, slotted flat head, short threaded body
Col 2: coiled metal spring, silver wire coiled in tight spiral cylinder shape, metallic sheen
Col 3: old tarnished coin, copper-brown with green patina spots, circular, worn face details
Col 4: short piece of copper wire, red-brown insulation stripped at both ends showing silver strands, bent slightly
Each item fills about 24x24 pixels within its 32x32 cell.
```

**ZH:**
> 128×128像素精灵表，4列×1行，4个杂物图标，斜45度顶视角，品红纯色背景(255,0,255)，物品间4px品红间隔，NES红白机配色，硬边缘。第1列：生锈金属螺丝，银灰带棕色锈斑，一字槽平头，短螺纹杆。第2列：卷曲金属弹簧，银线紧密螺旋圆柱形，金属光泽。第3列：旧铜币，铜棕色带绿色铜绿斑，圆形，磨损面纹。第4列：短铜电线，红棕色绝缘层两端剥开露银色铜丝，微弯。每个物品在32×32格内约24×24像素。

---

# 🌳 公园

## 四十二、公园树木（单张，4棵树，品红背景）

**EN:**
```
256x640 pixel art sprite sheet, 4 different park trees, top-down 45-degree view,
4 columns x 1 row, 4px magenta gap between columns,
solid magenta background (RGB 255,0,255), NES limited palette,
clean hard pixel edges, no gradient, no anti-aliasing.

4 distinct park tree species, each about 200px tall with visible trunk and canopy:

Col 1: weeping willow — cascading drooping yellow-green canopy hanging down like a curtain,
thin curved grey trunk, exposed roots at base, elegant drooping silhouette,
some branches reaching the ground

Col 2: cherry blossom tree — round pink and white blossom canopy, tiny pink dots for blossoms,
dark brown twisting trunk, a few pink petals scattered on ground at base,
ornamental garden tree, romantic spring atmosphere

Col 3: tall poplar tree — very narrow upright columnar shape, dense dark green foliage,
straight thin grey trunk, much taller than wide, formal avenue planting style,
almost cypress-like silhouette, minimal spread

Col 4: pine tree — classic triangular christmas-tree silhouette, dark green needles,
thick brown trunk visible at bottom, layered branches in tiers,
pine cones visible as small brown dots on branches
```

**ZH:**
> 256×640像素精灵序列帧表，4棵不同公园树种，斜45度顶视角，4列×1行，列间4px品红间隙，品红纯色背景(255,0,255)，NES红白机配色，硬像素边缘，无渐变无抗锯齿。4种公园树木各有树干和树冠，每棵约200px高：第1列垂柳——层叠下垂黄绿树冠如帘，细弯灰树干根部裸露，优雅垂坠剪影部分枝条触地；第2列樱花树——圆形粉白花冠细小粉色花点，深棕扭曲树干，树根旁零星粉色花瓣散落，观赏园林树木春日浪漫气息；第3列杨树——极窄挺拔柱状浓密深绿叶冠，笔直细灰树干，高远大于宽，正式行道树风格几似柏树剪影开散极小；第4列松树——经典三角圣诞树形深绿针叶，粗棕树干底部可见，层叠枝桠针叶层间可见小型棕色松果。

---

## 四十三、公园设施（256×260，16物件，品红背景）

**EN:**
```
256x260 pixel art sprite sheet, 16 park furniture objects, 2.5D top-down perspective, looking down from above — upper part appears larger (close to camera), lower part smaller (farther from camera), no side view, wide at top narrow at bottom,
4x4 grid, 4px magenta gap, solid magenta background (RGB 255,0,255),
NES limited palette, clean hard edges.

Row 1: wooden park bench with armrests (col 1), green metal trash bin (col 2),
  drinking fountain with water arc (col 3), picnic table with attached benches (cols 1-2 wide)
Row 2: small stone fountain with water (cols 2-3 wide), wooden signpost pointing two directions (col 1),
  lamp post with round globe light (col 4)
Row 3: wire mesh trash basket on pole (col 1), bicycle rack (col 2),
  dog waste bag dispenser on post (col 3), park map information board (col 4)
Row 4: concrete path edge tile (col 1), flower bed with red and yellow blooms (col 2),
  low wooden fence section (col 3), flat grey stepping stone (col 4)
```

**ZH:**
> 256×260像素精灵表，16个公园设施物件，斜45度顶视角，4×4排列，4px品红间隙，品红纯色背景(255,0,255)，NES红白机配色，硬边缘。行1：木制公园长椅带扶手（格1）、绿色金属垃圾桶（格2）、饮水台带弧形水柱（格3）、野餐桌连长凳（格1-2宽）。行2：小型石喷泉涌水（格2-3宽）、木制指路牌指两方向（格1）、灯柱带球形灯罩（格4）。行3：铁丝网垃圾桶立杆上（格1）、自行车停车架（格2）、柱上式狗便袋分发器（格3）、公园地图信息板（格4）。行4：混凝土步道边砖（格1）、花坛红黄花朵（格2）、低矮木栅栏段（格3）、扁平灰色踏步石（格4）。

---

## 四十四、美式公园乔木（单张，4棵，品红背景，2.5D透视）

**EN:**
```
256x640 pixel art sprite sheet, 4 American park shade trees,
2.5D top-down perspective — upper part larger (close to camera), lower part smaller (farther), no side view, 4 columns x 1 row, 4px magenta gap,
solid magenta background (RGB 255,0,255), NES limited palette,
clean hard pixel edges, no gradient.

4 mature American park shade trees, 1950s-80s style:

Col 1: thornless honey locust — light green feathery compound leaf canopy, straight grey-brown trunk
Col 2: red oak — broad dark green lobed canopy, thick grey-brown trunk, small brown acorn dots
Col 3: silver maple — wide rounded silvery-green canopy, multi-trunk branching, shallow exposed roots
Col 4: London plane tree — wide leaf canopy, mottled peeling bark trunk in cream olive and grey
```

**ZH:**
> 256×640像素精灵序列帧表，4棵美式公园遮荫乔木，斜俯视角透视效果，4列×1行，4px品红间隙，品红纯色背景(255,0,255)，NES红白机配色，硬像素边缘。4棵美式公园成熟遮荫树50-80年代风格：第1列无刺皂荚——淡绿羽状复叶冠，灰棕直干；第2列红橡——宽展深绿裂叶冠，厚灰棕干，小棕橡果点；第3列银枫——宽圆银绿冠，多干分叉，浅露根；第4列伦敦悬铃木——宽展叶冠，斑驳剥落树皮奶油橄榄灰块。

---

## 四十五、美式公园中小型观赏树（单张，4棵，品红背景，斜俯视角）

**EN:**
```
256x640 pixel art sprite sheet, 4 American park ornamental trees,
2.5D top-down perspective — upper part larger (close to camera), lower part smaller (farther), no side view, 4 columns x 1 row, 4px magenta gap,
solid magenta background (RGB 255,0,255), NES limited palette,
clean hard pixel edges, no gradient.

4 American park ornamental and conifer trees, 1950s-80s style:

Col 1: flowering dogwood — broad layered branches, white four-petaled flower dots across crown,
dark red-brown blocky bark trunk
Col 2: crabapple — rounded dense crown, tiny pink-red blossom dots, small yellow-red fruit,
twisted grey trunk
Col 3: Colorado blue spruce — perfect conical shape, stiff silvery-blue needles,
dense branches to ground level, formal sentinel silhouette
Col 4: eastern white pine — tall straight trunk, whorled horizontal branches in tiers,
soft blue-green needles in clusters of five, airy open crown
```

**ZH:**
> 256×640像素精灵序列帧表，4棵美式公园观赏树，斜俯视角透视，4列×1行，4px品红间隙，品红纯色背景(255,0,255)，NES红白机配色，硬像素边缘。4棵美式公园观赏和针叶树50-80年代风格：第1列开花山茱萸——宽展分层枝条，白色四瓣花点洒冠上，深红棕块状鳞片树皮干；第2列北美海棠——圆密冠，细小粉红花点，黄红小果，扭曲灰干；第3列科罗拉多蓝杉——完美圆锥形，硬挺银蓝针叶，密枝垂地，庄严哨兵剪影；第4列东部白松——高直主干，轮生水平枝分层，柔软蓝绿五针一束，通透开散冠。

---

## 四十六、70-80年代木质冒险游乐场（单张，品红背景，2.5D透视）

**EN:**
```
512x512 pixel art, single large wooden adventure playground structure, 2.5D slight top-down view,
viewer sees the top surface AND front side simultaneously (elevated camera angle),
solid magenta background (RGB 255,0,255), NES limited palette, clean hard edges,
no gradient, no anti-aliasing.

A complete 1970s-80s wooden playground fort, entire structure fully drawn edge to edge:
- central raised platform made of thick brown timber beams, top deck surface clearly visible,
  wooden ladder on the left side with every rung drawn, climbing up to the platform
- metal pole slide on the right, attached to the platform, descending diagonally,
  the slide chute is a single smooth metal tube, visible from above showing slight curve
- recycled black truck tires half-buried in a row as stepping stones, top of each tire visible,
  tire tread texture on the visible top edge
- thick rope net bridge connecting the main platform to a smaller secondary platform,
  net mesh visible from above with rope knots, the second platform's top surface showing
- wooden balance beam in front, top walking surface visible, supported by short posts
- wood chip mulch ground texture around the base, scattered light brown wood pieces
- warm brown wood tones throughout, entire structure fits cleanly within canvas bounds,
  minimum 40px empty magenta margin on all four sides, entire structure visible without cropping
```

**ZH:**
> 512×512像素，单个大型木质冒险游乐场结构，2.5D微俯视角，观众同时看到顶面和正面（抬高摄像机角度），品红纯色背景(255,0,255)，NES红白机配色，硬像素边缘，无渐变无抗锯齿。一座完整的70-80年代木质游乐堡垒全结构由厚实棕木梁搭建边到边完整绘制：中央抬高的木平台顶部甲板面清晰可见，左侧木梯每级横杠都可看到攀上平台；右侧金属杆滑梯从平台斜下连接，单根光滑金属管从上方看可见微弯；废旧黑色卡车轮胎成排半埋作踏步石每个轮胎顶部可见边缘有胎面纹路；粗绳网桥连接主平台与较小的副平台网从上方可见绳结，副平台顶部表面可见；前方木梁平衡步道顶面行走面可见由短支柱支撑；底座铺木屑地纹理散落浅棕木片。暖棕木色通体，完整结构恰好撑满画面四边至少40px品红留白边距，全结构完整可见无裁剪。

---

## 四十七、50-60年代金属游乐器械（4列×1行，品红背景，2.5D透视）

**EN:**
```
128x256 pixel art sprite sheet, 4 vintage metal playground pieces,
2.5D slight top-down view, viewer sees top surface AND front side of each piece,
4 columns x 1 row, 4px magenta gap, solid magenta background (RGB 255,0,255),
NES limited palette, clean hard edges.

4 classic 1950s-60s American playground equipment pieces, each showing visible top surface:

Col 1: tall metal rocket slide — red metal rocket shape with pointed nose cone,
top of nose cone visible from above, silver metal ladder showing rungs from top angle,
yellow slide chute spiraling down, the top opening of the slide visible,
metal tail fins at base spread outward, classic space-race era icon

Col 2: geodesic dome climber — silver metal pipe half-sphere, the top vertex
of the dome clearly visible from the elevated camera, triangular framework
radiating downward from center point, shiny metallic hub at apex

Col 3: metal swing set — A-frame top crossbar visible from above, two grey galvanized
poles on each side forming the A, two heavy wooden plank seats hanging from chains,
top surface of each seat plank showing wood grain

Col 4: metal merry-go-round — circular platform seen from above as an oval/ellipse
due to perspective, red metal bars radiating from center hub, top surface of the
metal deck visible, handgrip bars around the perimeter seen from above
```

**ZH:**
> 128×256像素精灵序列帧表，4个金属老式游乐器械，2.5D微俯视角观众同时看到每件的顶面和正面，4列×1行，4px品红间隙，品红纯色背景(255,0,255)，NES红白机配色，硬边缘。4个经典50-60年代美国游乐场器械每个顶面可见：第1列高金属火箭滑梯——红色金属火箭造型尖鼻锥顶部从上方可见，银色金属梯级从上方角度可见各横杠，黄色滑道螺旋下引滑梯顶部开口可见，底座金属尾翼外展经典太空竞赛时代标志；第2列测地穹顶攀爬架——银色金属管半球穹架顶点从抬高摄像机清晰可见三角框架从中心点向下辐射顶点闪光金属毂；第3列金属秋千架——A字架顶部横杆从上方可见每侧两根灰镀锌管构成A形两块厚重木板座椅由链悬挂每块座板顶面可见木纹；第4列金属旋转转盘——圆形平台因透视从上方看呈椭圆红金属杆从中心毂如辐条放射金属盘面顶面可见周边扶手杠从上方可见。
> 256×260像素精灵表，16个公园设施物件，斜45度顶视角，4×4排列，4px品红间隙，品红纯色背景(255,0,255)，NES红白机配色，硬边缘。行1：木制公园长椅带扶手（格1）、绿色金属垃圾桶（格2）、饮水台带弧形水柱（格3）、野餐桌连长凳（格1-2宽）。行2：小型石喷泉涌水（格2-3宽）、木制指路牌指两方向（格1）、灯柱带球形灯罩（格4）。行3：铁丝网垃圾桶立杆上（格1）、自行车停车架（格2）、柱上式狗便袋分发器（格3）、公园地图信息板（格4）。行4：混凝土步道边砖（格1）、花坛红黄花朵（格2）、低矮木栅栏段（格3）、扁平灰色踏步石（格4）。


---

## 运钞车（单帧物件，品红背景）

**EN:**
```
1024x1040 pixel art sprite sheet, 1x1 grid, single vehicle,
top-down 2D pixel art car sprite, facing left, side panel main surface,
1970s American armored cash transport truck, Brinks-style,
white body, blue front bumper, blue winged eagle logo on the side,
solid magenta background (RGB 255,0,255), NES limited palette,
clean hard pixel edges, flat shading, retro video game asset,
small bulletproof side windows,
front hood foreshortened on left, rear doors on right,
thick dark tires along bottom.
```

**ZH:**
> 1024×1040像素精灵序列帧表，1×1网格，单帧整车，2D俯视角像素车精灵，车头朝左，侧面为主体，1970年代美国装甲运钞车Brinks风格，白色车身，蓝色前保险杠，侧面蓝色飞鹰标志，品红纯色背景(RGB 255,0,255)，NES红白机配色，硬像素边缘，平面着色，复古游戏物件，小型防弹侧窗，左侧引擎盖透视缩短，右侧后门，底部厚轮胎。

---

## 马克卡车（单帧物件，品红背景）

**EN:**
```
1024x1040 pixel art sprite sheet, 1x1 grid, single vehicle,
top-down 2D pixel art car sprite, facing left, side panel main surface,
1970s Mack R Series American classic semi-truck, white cab with black front grille,
chrome bulldog hood ornament, tall vertical exhaust stack,
attached white cargo trailer with red logo,
solid magenta background (RGB 255,0,255), NES limited palette,
clean hard pixel edges, flat shading, retro video game asset,
small bulletproof side windows,
front hood foreshortened on left, rear doors on right,
thick dark tires along bottom.
```

**ZH:**
> 1024×1040像素精灵序列帧表，1×1网格，单帧整车，2D俯视角像素车精灵，车头朝左，侧面为主体，1970年代马克R系列美国经典半挂卡车，白色驾驶室配黑色前格栅，镀铬斗牛犬引擎盖立标，高耸竖排气排气管，后挂白色货柜带红色标志，品红纯色背景(RGB 255,0,255)，NES红白机配色，硬像素边缘，平面着色，复古游戏物件，小型防弹侧窗，左侧引擎盖透视缩短，右侧后门，底部厚轮胎。

---

## 保险箱（单帧物件，品红背景）

**EN:**
```
1024x1040 pixel art sprite sheet, 1x1 grid, single item,
top-down 2D pixel art, upper wider lower narrower,
heavy steel cash vault box, front face visible with top lid strip,
dark charcoal grey textured steel,
solid magenta background (RGB 255,0,255), NES limited palette,
clean hard pixel edges, flat shading, retro video game asset,
thick metallic corner reinforcement brackets on all visible corners,
large heavy-duty twin keyholes centered on front face,
sturdy metal folding handle on the visible side,
top lid panel foreshortened as narrow strip above front face.
```

**ZH:**
> 1024×1040像素精灵序列帧表，1×1网格，单帧物件，2D俯视角像素上宽下窄，重型钢制现金保险箱，正面可见顶部细条，深炭灰钢纹理，品红纯色背景(RGB 255,0,255)，NES红白机配色，硬像素边缘，平面着色，复古游戏物件，所有可见角厚金属加固包边，正面居中大型双钥匙孔，可见侧粗金属折叠把手，顶盖透视缩短为正面以上窄条。

---

## 四十八、绷带图标（单张，品红背景）

**EN:**
```
128x128 pixel art, single rolled gauze bandage icon,
inventory item style, top-down 45-degree view,
NES limited palette, clean hard pixel edges,
solid magenta background (RGB 255,0,255), no gradient.

A tightly rolled white gauze bandage cylinder, lying diagonally across the canvas,
creamy off-white color with faint beige undertone (#F5F0E0 to #E8DCC8 range),
the roll seen from a slight angle showing the spiral wrapped layers on the visible end face,
thin loose tail of bandage trailing off the roll by about 2-3 pixels,
subtle texture lines wrapping around the cylinder body indicating the gauze weave,
a tiny faded red cross symbol faintly printed near one edge of the roll,
compact, clean, basic first-aid supply look.
Fills the canvas, centered.
```

**ZH:**
> 128×128像素，单个卷状纱布绷带图标，背包物品风格，斜45度视角，NES红白机配色，硬像素边缘，品红纯色背景(255,0,255)，无渐变。紧卷白色纱布绷带圆柱体斜置于画布对角线，奶油白微带米黄底色(#F5F0E0至#E8DCC8范围)，轻微角度可见卷端面螺旋缠绕层，约2-3像素短绷带尾松脱垂下，柱体表面细微纹理线表现纱布织纹，卷端近缘处细小褪色红十字标记，紧凑整洁基础急救品感。撑满画面居中。

---

## 四十九、止痛药图标（单张，品红背景）

**EN:**
```
128x128 pixel art, single painkiller pill bottle icon,
inventory item style, top-down 45-degree view,
NES limited palette, clean hard pixel edges,
solid magenta background (RGB 255,0,255), no gradient.

A small amber prescription pill bottle, standing upright at a slight tilt,
classic 1970s brownish-orange pharmacy bottle with white child-proof screw cap on top,
translucent amber plastic body with visible pill silhouettes inside (2-3 small round tablets),
faded off-white prescription label wrapped around the bottle body,
label has a few tiny unreadable text lines and a faint red "Rx" symbol,
the bottle casting a subtle 2-pixel shadow to the bottom-right,
generic over-the-counter painkiller look, slightly worn label edges.
Fills the canvas, centered.
```

**ZH:**
> 128×128像素，单个止痛药瓶图标，背包物品风格，斜45度视角，NES红白机配色，硬像素边缘，品红纯色背景(255,0,255)，无渐变。小号琥珀色处方药瓶微倾斜直立，经典1970年代棕橙药房瓶身配白色防童开螺旋瓶盖，半透明琥珀塑料瓶身可见内部药片轮廓（2-3颗小圆片），褪色灰白处方标签裹于瓶身，标签上数行极小不可读文字和淡红"Rx"标记，瓶右下约2像素淡影，普通非处方止痛药感标签边缘微磨损。撑满画面居中。

---

## 五十、注射器图标（单张，品红背景）

**EN:**
```
128x128 pixel art, single medical syringe icon,
inventory item style, top-down 45-degree view,
NES limited palette, clean hard pixel edges,
solid magenta background (RGB 255,0,255), no gradient.

A disposable medical syringe, lying diagonally across the canvas,
clear plastic barrel with visible measurement markings (tiny black tick lines),
silver metallic needle at the tip, about 6-8 pixels long, sharp and thin,
the barrel filled about 2/3 with a pale greenish-yellow liquid (morphine/stimulant style),
dark grey rubber plunger stopper visible inside the barrel near the back end,
white plastic plunger rod extending from the rear,
transparent barrel showing slight light refraction and liquid meniscus line,
compact medical look, sterile and clinical.
Fills the canvas, centered.
```

**ZH:**
> 128×128像素，单个医用注射器图标，背包物品风格，斜45度视角，NES红白机配色，硬像素边缘，品红纯色背景(255,0,255)，无渐变。一次性医用注射器斜置于画布对角线，透明塑料针筒带可见刻度标记（细小黑色刻度线），针尖银色金属约6-8像素长细而尖锐，针筒内约2/3充浅黄绿色药液（吗啡/兴奋剂风格），深灰橡胶活塞塞可见于针筒内近末端，白色塑料推杆从末端伸出，透明针筒微折光可见液面弯月线，紧凑医疗风格无菌临床感。撑满画面居中。

---

## 五十一、医疗包图标（单张，品红背景）

**EN:**
```
128x128 pixel art, single field medkit bag icon,
inventory item style, top-down 45-degree view,
NES limited palette, clean hard pixel edges,
solid magenta background (RGB 255,0,255), no gradient.

A compact olive drab military-style canvas first aid pouch, viewed from slightly above,
rectangular shape with rounded corners, dark olive green (#4A5D23 to #3B4A1B range),
heavy-duty khaki zipper running across the top edge, zipper pull tab visible at one end,
bold white cross symbol centered on the front face, slightly weathered and chipped paint,
two small black metal D-ring attachment points on the sides,
a strip of dark brown leather reinforcement along the bottom edge,
the canvas showing subtle fabric texture and one or two faint scuff marks,
rugged field medic aesthetic, compact but substantial.
Fills the canvas, centered.
```

**ZH:**
> 128×128像素，单个野战医疗包图标，背包物品风格，斜45度视角，NES红白机配色，硬像素边缘，品红纯色背景(255,0,255)，无渐变。紧凑型橄榄绿军用风格帆布急救包微俯视，圆角矩形，深橄榄绿(#4A5D23至#3B4A1B范围)，重型卡其色拉链横贯顶缘一端可见拉链头，正面居中醒目白十字标记微风化剥落涂装，两侧各一小黑色金属D形环挂点，底缘深棕色皮革加固条，帆布显细微织物纹理和一两处淡擦痕，粗犷战地医护感紧凑但有分量。撑满画面居中。

---

## 五十二、医疗箱图标（单张，品红背景）

**EN:**
```
128x128 pixel art, single large medical crate icon,
inventory item style, top-down 45-degree view,
NES limited palette, clean hard pixel edges,
solid magenta background (RGB 255,0,255), no gradient.

A sturdy white metal medical supply case, viewed from a slight top-down angle showing
the top lid and the front face, rectangular hard-shell case,
bright white enameled metal body (#F0F0F0 to #D8D8D8 range) with slight grey shading,
prominent bold red cross emblem centered on the top lid, large and highly visible,
two silver metal latch clasps on the front face holding the lid shut,
sturdy black plastic handle on the top, molded and thick,
red cross symbol also printed smaller on the front face below the latches,
metal corner reinforcements on all visible corners, dark grey metal brackets,
the case slightly scuffed with one or two faint scratch marks on the white enamel,
heavy-duty ambulance or field hospital grade, looks like it holds significant supplies.
Fills the canvas, centered.
```

**ZH:**
> 128×128像素，单个大型医疗箱图标，背包物品风格，斜45度视角，NES红白机配色，硬像素边缘，品红纯色背景(255,0,255)，无渐变。坚固白色金属医疗补给箱微俯视角可观顶盖和正面，矩形硬壳箱体，亮白搪瓷金属(#F0F0F0至#D8D8D8范围)微灰阴影，顶盖居中醒目粗红十字标志大而高可见度，正面两银色金属搭扣锁住箱盖，顶部粗黑塑料提手模压厚实，正面搭扣下方较小红十字标志，所有可见角金属加固包边深灰金属角码，白色搪瓷表面微磨损带一两处细划痕，重型救护车或野战医院级别显然装载大量补给。撑满画面居中。
