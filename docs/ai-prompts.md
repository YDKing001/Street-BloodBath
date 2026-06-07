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
Row 3: stand facing RIGHT (right profile, side view, holster clearly visible on right hip, short legs, body taller than legs — mirror to LEFT), 1 idle frame,
Row 4 (bottom): stand facing DOWN-RIGHT (diagonal toward bottom-right, body at 45° angle, short legs, body taller than legs — mirror to DOWN-LEFT), 1 idle frame.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。徒手无武器，双手自然垂于两侧，中立站立姿态。行1（顶行）向上站立（背面，夹克背面可见，枪套在右腰，短腿，身体比腿长），1帧待机；行2向下站立（正面，面部和胸部完全可见，双手垂于两侧，短腿，身体比腿长），1帧待机；行3向右站立（右侧影，侧面可见，枪套清晰可见于右腰，短腿，身体比腿长——镜像得左），1帧待机；行4（底行）向右下站立（斜向右下，身体呈45°，短腿，身体比腿长——镜像得左下），1帧待机。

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
Row 3: walk facing RIGHT (right profile, holster visible — mirror to LEFT), 4 frame walk cycle: frame1 - right foot forward legs apart, frame2 - feet together, frame3 - left foot forward legs apart, frame4 - feet together.
Row 4 (bottom): walk facing DOWN-RIGHT (diagonal — mirror to DOWN-LEFT), 4 frame walk cycle: frame1 - right foot diagonally forward legs apart, frame2 - feet together, frame3 - left foot diagonally forward legs apart, frame4 - feet together.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），每行严格4帧，全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。徒手无武器，双手自然摆动，身体微前倾呈行走动态。行1（顶行）向上行走（背面，保持整体高度紧凑确保脚不被裁），4帧行走循环：帧1左脚前迈，帧2双脚并拢，帧3右脚前迈，帧4双脚并拢。行2向下行走（正面），4帧行走循环：帧1右脚前迈，帧2双脚并拢，帧3左脚前迈，帧4双脚并拢。行3向右行走（右侧影，枪套可见——镜像得左），4帧行走循环：帧1右脚前迈双腿分开，帧2双脚并拢，帧3左脚前迈双腿分开，帧4双脚并拢。行4（底行）向右下行走（斜向——镜像得左下），4帧行走循环：帧1右脚斜向前迈双腿分开，帧2双脚并拢，帧3左脚斜向前迈双腿分开，帧4双脚并拢。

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

## 四、街头场景背景（1920×1080）

**EN:**
```
1920x1080 pixel art, 2.5D street front view, no perspective equal scale flat,
layout split 50/50 buildings top half road bottom half,
road area split 1/3 sidewalk 2/3 asphalt,
American city street, buildings fill top half edge to edge,
no sky visible, all elements same proportional size no vanishing point,
NES limited palette, clean hard pixel edges, no anti-aliasing, no gradient.

Top 50%: building facades floor to top edge, two to three story height,
ground floor shopfronts and entrances all equal height side by side:
- red brick apartment entrance with green door and fire escape zigzag,
- convenience store glass window with drink fridge inside and neon OPEN sign,
- pawn shop barred window with gold three-ball sign above,
- chrome diner front with red booth seats visible through window,
- liquor store brick wall with neon beer sign,
- butcher shop closed metal shutter with faded pig silhouette,
- laundromat large fogged windows with washing machines inside,
- abandoned storefront with plywood boards and graffiti tags.
Upper floors above shops: second and third floor apartment windows,
brick walls, AC units in windows, faded billboard, flat roof edge at very top.

Bottom 50%: road area, split horizontally into two:
Lower 2/3 (road): dark grey asphalt road surface, white dashed center line,
yellow curb line along sidewalk edge.
Upper 1/3 (sidewalk): clean grey concrete sidewalk running whole width,
smooth flat surface, curb edge separating from road below.
```

**ZH:**
> 1920×1080像素，2.5D街景正面视角，无透视等大比例，画面上半建筑下半路边，路边部分上1/3人行道下2/3马路，美国城市街道，建筑撑满上半部，看不到天空，所有元素同等大小无灭点，NES红白机配色，硬像素边缘，无抗锯齿无渐变。上半50%：建筑立面二层三层等高，底层店面并排——红砖公寓入口绿门带之字形消防梯、便利店玻璃窗内可见饮料冰柜挂霓虹OPEN灯牌、当铺铁栅窗上方金色三球招牌、镀铬餐馆前窗可见红色卡座、酒品店砖墙挂霓虹啤酒灯牌、肉铺拉下金属卷帘门上褪色猪头剪影、洗衣店大面积雾窗内可见洗衣机、废弃店面木板封窗涂鸦。店面上方楼层：二楼三楼公寓平窗、砖墙、窗口空调外机、褪色广告牌、顶部边缘平直屋檐。下半50%：路边区域，上1/3干净灰色混凝土人行道整宽平滑，下2/3深灰柏油路面白色虚线车道线黄色路缘线。

---

## 五、贫民窟场景背景（1920×1080）

**EN:**
```
1920x1080 pixel art, 2.5D street front view, no perspective equal scale flat,
layout split 50/50 buildings top half road bottom half,
road area split 1/3 sidewalk 2/3 asphalt,
American slum district, buildings fill top half edge to edge,
no sky visible, all elements same proportional size no vanishing point,
NES limited palette, darker dirtier tones, clean hard pixels, no anti-aliasing.

Top 50%: crumbling building facades floor to top edge, two story height,
ground floor all equal height side by side:
- brick tenement with broken windows and graffiti tags on wall,
- corrugated metal shack patched with different colored sheets,
- abandoned warehouse dented rolling door with large gang tag mural,
- homeless tents with blue tarps and shopping cart beside,
- cheap motel cracked stucco wall flickering VACANCY pink neon,
- slum pawn shop triple-barred windows cash neon sign,
- windowless cinderblock bar flickering BAR green neon missing letters,
- chainlink fence section with barbed wire top NO TRESPASSING sign.
Upper floors above: broken windows, peeling paint walls, boarded windows,
exposed brick patches, broken gutters, flat roof edge at very top.

Bottom 50%: road area, split horizontally into two:
Lower 2/3 (road): cracked dark asphalt, pothole puddles, broken concrete,
yellow curb line along sidewalk edge.
Upper 1/3 (sidewalk): cracked grey concrete sidewalk running whole width,
curb edge separating from road below.
```

**ZH:**
> 1920×1080像素，2.5D街景正面视角，无透视等大比例，画面上半建筑下半路边，路边部分上1/3人行道下2/3马路，美国贫民窟，建筑撑满上半部，看不到天空，所有元素同等大小无灭点，NES红白机配色，更深脏色调，硬像素边缘，无抗锯齿。上半50%：破建筑立面二层等高，底层并排——砖楼外墙脱落破窗涂鸦、彩色铁皮棚屋多色板材拼接、废弃仓库锈卷帘门帮派大字涂鸦、蓝橙帐篷流浪营地塑料布棚购物车、破汽车旅馆掉灰泥墙闪烁VACANCY粉霓虹、贫民窟当铺三重铁栅窗现金粉霓虹残字、无窗煤渣砖酒馆BAR绿霓虹缺字不全、铁链围栏倒刺铁丝网段歪挂NO TRESPASSING牌。上层：破窗、掉漆墙面、木板封窗、外露红砖、破落水管、顶部平直屋檐。下半50%：路边区域，上1/3灰色裂混凝土人行道整宽，下2/3龟裂深灰柏油路坑洞积水黄色路缘线。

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
NOTE: All 4 directions hand-drawn (no flip_h). Briefcase always in right hand — mirroring would switch hands.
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
NOTE: All 4 directions are hand-drawn (no flip_h mirroring). Asymmetric details —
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

Row 3 — Walk RIGHT (side profile — mirror to LEFT): rifle barrel forward-right-down.
Curved magazine prominent. In side view the leg alternation is very obvious: columns
1 and 3 must show different legs extending forward. If all columns show the same leg,
redraw. Both hands visible on rifle.

Row 4 — Walk DOWN-RIGHT (diagonal front-right — mirror to DOWN-LEFT):
This is a 3/4 angle — character faces 45° between front and right. Body is ASYMMETRIC:
right shoulder appears larger/closer, left shoulder recedes. Rifle held at 45° across body,
NOT horizontal like Row 1. One side of face visible, not both eyes equally.
Handguard and magazine visible at an angle. Walk cycle alternates lead leg.

```

**ZH:**
> 每帧192×196像素，4行×5列网格，斜45度顶视角，像素风格，NES红白机配色，品红纯色背景(255,0,255)，无渐变，硬像素边缘，帧间4px品红间隔，全帧同一角色。角色：完全相同的年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，黑色运动鞋，二头身。武器：AK风格突击步枪，深色金属机匣枪管，红棕木质护木和枪托，弧形黑色弹匣，准星座。双手低姿持握：左手握护木，右手握把握扳机，步枪斜跨胸前如"/"，枪托近右肩/腋下，枪管指左下前方。这是自然战斗持枪姿态——枪在身体前方横跨胸前。每行一个方向，每列一个行走帧（每方向5帧）。4个手绘方向（另4个flip_h镜像）：行走循环规则：每行的5帧必须像5张不同时刻的定格照片——不是同一姿态的复制品。从左到右扫视：前腿必须明显变化至少两次。如果5帧都是同一条腿在前、或腿几乎不动，行走循环就是错的。想象摄影：列1=右脚着地（腿前伸）、列2=双腿交叉（中步、膝盖靠近）、列3=左脚着地（与列1反向前腿——应明显不同）、列4=双腿再次交叉（与列2反向）、列5=右脚着地类似列1但手部或身高略有不同以形成平滑循环。列1与列3互为镜面对称（不同前腿），列2与列4互为镜面对称（不同交叉方向），列1与列5相似但不是复制品。行1—向下走（正前）：步枪横持腰间弹匣居中，脸胸全可见，5帧腿位明显不同，脚左右交替。行2—向上走（正后）：步枪斜跨胸前如"/"右肩到左髋，左手护木右手握把，背后视角身体部分遮挡枪——木枪托从右肩后露出、枪管尖从左腰侧露出。枪在身前（远离镜头）不是背在背上。5帧腿交替背后可见。行3—向右走（侧影→镜像得左）：步枪枪管指前右下，弧形弹匣突出。侧影下腿交替非常明显——列1和列3必须展示不同前腿。双手可见。行4—右下走（前斜→镜像得左下）：3/4前右视角，步枪45°斜跨身体，护木弹匣可见。腿交替变化明显。注意：右上和左上不手绘，从正上微调近似。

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

Row 3 — Walk RIGHT (side profile — mirror to LEFT): rifle barrel forward-right-down.
Curved magazine prominent. In side profile the leg alternation is unmistakable —
columns 1 and 3 MUST show different legs extending forward. RIGHT → CROSS → LEFT → CROSS.

Row 4 — Walk DOWN-RIGHT (diagonal front-right — mirror to DOWN-LEFT):
3/4 angle, body ASYMMETRIC: right shoulder larger/closer, left shoulder recedes.
Rifle at 45° across body, NOT horizontal. One side of face visible, not both eyes.
RIGHT forward → CROSS → LEFT forward → CROSS.
```

**ZH:**
> 1024×1040像素精灵表，固定4行×4列（16格），斜45度顶视角，像素风格，NES红白机配色，品红纯色背景(255,0,255)，无渐变，硬像素边缘，帧间4px品红间隔，全帧同一角色。禁止增减行列。角色+武器同十八A。每行一个方向，每列一个行走帧（每方向4帧）。4帧行走循环：4帧步态无歧义。列1=右腿前迈（着地）、列2=双腿交叉（中步膝盖靠近）、列3=左腿前迈（着地，与列1反向前腿）、列4=双腿反向交叉（与列2反向）。列4→回列1自然循环，刚好一整个步幅。列1与列3必须明显不同（不同前腿/不同摆臂），列2与列4必须明显不同（不同交叉方向）。相邻两列同腿在前就算错。行1—向下走（正前非斜角）：两肩等宽双眼可见左右对称，步枪水平横持腰间弹匣居中枪管指左。行2—向上走（正后）：步枪斜跨胸前如"/"右肩到左髋，身体遮挡枪中间，枪在身前非背后。行3—向右走（侧影→镜像得左）：步枪枪管指前右下，侧影下腿交替无歧义。行4—右下走（前斜→镜像得左下）：3/4前右视角身体不对称，步枪45°斜持非水平。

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

Row 3 — Walk RIGHT (5 frames — mirror to LEFT): side profile, short thick barrel
and brass bead sight prominent, pump forend visible.

Row 4 — Walk DOWN-RIGHT (5 frames — mirror to DOWN-LEFT): 3/4 front-right,
shotgun at 45° angle, pump forend and thick body clearly visible.

NOTE: UP-RIGHT and UP-LEFT NOT drawn, approximated from UP.
```

**ZH:**
> 每帧192×196像素，4行×5列网格，规格同上。角色同主角，泵动式霰弹枪：深色金属机匣，深胡桃木色木质泵动护木和枪托，粗短枪管，枪口黄铜珠准星。双手低姿持握：右手握把，左手握泵动护木，枪身明显比步枪更粗更短。行1—向下走（5帧）：霰弹枪横持腰间，粗枪管和泵动护木正面清晰，比步枪轮廓更粗短。行2—向上走（5帧）：身后可见，胡桃木枪托背影可辨，比步枪轮廓更粗。行3—向右走（5帧→镜像得左）：侧影，短粗枪管和黄铜珠准星突出，泵动护木可见。行4—右下走（5帧→镜像得左下）：3/4前右，霰弹枪斜45°，泵动护木和粗枪身清晰。注意：右上左上不手绘，从正上近似。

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

Row 3 — Idle RIGHT (side profile — mirror to LEFT): rifle barrel forward-right-down.
Curved magazine prominent. Standing upright, feet slightly apart, both hands on rifle.

Row 4 — Idle DOWN-RIGHT (diagonal front-right — mirror to DOWN-LEFT):
3/4 angle, body asymmetric: right shoulder larger/closer, left shoulder recedes.
Rifle at 45° across body, NOT horizontal. One side of face visible, not both eyes.
```

**ZH:**
> 1024×1040像素精灵表，固定4行×4列（16格），斜45度顶视角，像素风格，NES红白机配色，品红纯色背景(255,0,255)，无渐变，硬像素边缘，帧间4px品红间隔，禁止增减行列。比例铁律：二头身=头顶到脚底=恰好2个头部高度，腿占下半身（不低于总高40%），否则就错了。角色+武器同十八A。每行一个方向，每列一个idle帧（4帧）。静态站立双脚开立与肩同宽，不是走路。腿脚在所有列中完全不移动——完全一致。仅躯干4帧微变：帧1自然呼气、帧2微吸气（身体升1px肩微抬）、帧3微左移重心、帧4微右移重心回落。步枪全程不动物。行1正下（纯正面非斜）、行2正上（背后）、行3正右（侧影→镜像得左）、行4右下（3/4斜→镜像得左下）。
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
Row 3: shoot facing RIGHT (right profile, both hands holding rifle shouldered pointing right, muzzle flash at barrel tip — mirror to LEFT), 4 recoil frames,
Row 4 (bottom): shoot facing DOWN-RIGHT (diagonal toward bottom-right, both hands holding rifle shouldered, barrel points diagonally down-right, muzzle flash at barrel tip — mirror to DOWN-LEFT), 4 recoil frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持AK风格突击步枪抵肩，深色金属机匣和枪管，红棕木质护木和枪托，弧形黑色弹匣，枪口有火光。行1（顶行）向上射击（背面，枪管指正上方，双手持步枪，仅见枪口在头顶上方——步枪大幅透视缩短，保持整体高度紧凑确保脚不被裁，枪口火光），4帧后座；行2向下射击（正面，双手持步枪抵肩，枪管指向下方朝向镜头——步枪透视缩短，枪口正对镜头可见，枪口火光），4帧后座；行3向右射击（右侧影，双手持步枪抵肩指向右，枪口火光——镜像得左），4帧后座；行4（底行）向右下射击（斜向右下，双手持步枪抵肩，枪管斜指右下，枪口火光——镜像得左下），4帧后座。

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
Row 3: walk facing RIGHT (right profile, rifle held low-ready pointing forward-right, full rifle visible in side view — mirror to LEFT), 4 walk frames,
Row 4 (bottom): walk facing DOWN-RIGHT (diagonal toward bottom-right, rifle held low-ready at 45° angle across body — mirror to DOWN-LEFT), 4 walk frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持AK风格突击步枪低姿，深色金属机匣和枪管，红棕木质护木和枪托，弧形黑色弹匣。步枪斜跨胸前如"/"从右肩到左髋。行1（顶行）向上走（背面，步枪低姿，枪管指向上方远处，仅见枪口和枪托——身体遮挡步枪中间），4行走帧；行2向下走（正面，步枪低姿水平横持腰间，弹匣居中），4行走帧；行3向右走（右侧影，步枪低姿指前右下，全枪侧影可见——镜像得左），4行走帧；行4（底行）向右下走（斜向右下，步枪低姿45°斜跨身体——镜像得左下），4行走帧。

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
Row 3: reload facing RIGHT (right profile, full side view of reload motion — mirror to LEFT), 4 reload frames,
Row 4 (bottom): reload facing DOWN-RIGHT (diagonal toward bottom-right, 3/4 angle — mirror to DOWN-LEFT), 4 reload frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持AK风格突击步枪，深色金属机匣和枪管，红棕木质护木和枪托，弧形黑色弹匣。4帧换弹序列——右手始终握把，左手操作：帧1左手伸向步枪空弹匣，帧2空弹匣拔出丢弃弹匣井空虚可见，帧3左手从腰间取新弧形弹匣插入弹匣井，帧4右手上伸拉机匣右侧拉机柄完成换弹。行1（顶行）向上换弹（背面，仅见上背和部分手臂动作，步枪大部分被遮挡），4换弹帧；行2向下换弹（正面，手和弹匣在身前清晰可见，弧形弹匣突出），4换弹帧；行3向右换弹（右侧影，换弹动作全侧可见——镜像得左），4换弹帧；行4（底行）向右下换弹（斜向右下，3/4斜角——镜像得左下），4换弹帧。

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
Row 3: shoot facing RIGHT (right profile, both hands holding carbine shouldered pointing right, muzzle flash at barrel tip — mirror to LEFT), 4 recoil frames,
Row 4 (bottom): shoot facing DOWN-RIGHT (diagonal toward bottom-right, both hands holding carbine shouldered, barrel points diagonally down-right, muzzle flash at barrel tip — mirror to DOWN-LEFT), 4 recoil frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持M4A1卡宾枪抵肩，全黑金属机匣和枪管，黑色聚合物护木带散热孔，可折叠黑色枪托，直形黑色弹匣，护木下方垂直前握把，枪口有火光。行1（顶行）向上射击（背面，枪管指正上方，双手持卡宾枪，仅见枪口在头顶上方——步枪大幅透视缩短，保持整体高度紧凑确保脚不被裁，枪口火光），4帧后座；行2向下射击（正面，双手持卡宾枪抵肩，枪管指向下方朝向镜头——步枪透视缩短，枪口正对镜头可见，枪口火光），4帧后座；行3向右射击（右侧影，双手持卡宾枪抵肩指向右，枪口火光——镜像得左），4帧后座；行4（底行）向右下射击（斜向右下，双手持卡宾枪抵肩，枪管斜指右下，枪口火光——镜像得左下），4帧后座。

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
Row 3: walk facing RIGHT (right profile, carbine held low-ready pointing forward-right, full rifle visible in side view, legs foreshortened from top-down angle keeping thighs visible and upper body prominent, pronounced walk stride with feet clearly apart and alternating — mirror to LEFT), 4 walk frames: frame1 - right foot strides forward, legs wide apart, weight shifted, frame2 - left foot meets right, legs closer, frame3 - left foot strides forward, legs wide apart, frame4 - right foot meets left, legs closer,
Row 4 (bottom): walk facing DOWN-RIGHT (diagonal toward bottom-right, carbine held low-ready at 45° angle across body, legs foreshortened from top-down diagonal angle keeping thighs visible and upper body prominent, pronounced diagonal walk stride with feet clearly apart and alternating — mirror to DOWN-LEFT), 4 walk frames: frame1 - right foot strides forward diagonally, legs wide apart, frame2 - left foot meets right, legs closer, frame3 - left foot strides forward diagonally, legs wide apart, frame4 - right foot meets left, legs closer.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持M4A1卡宾枪低姿戒备，全黑金属机匣和枪管，黑色聚合物护木带散热孔，可折叠黑色枪托，直形黑色弹匣，护木下方垂直前握把。卡宾枪斜挎身体如"/"从右肩到左腰。行1（顶行）向上行走（背面，卡宾枪低姿戒备，枪管指向上方远离身体，仅见枪口和枪托——身体遮挡枪身中部），4帧行走；行2向下行走（正面，卡宾枪低姿戒备横于腰间，弹匣居中），4帧行走；行3向右行走（右侧影，卡宾枪低姿戒备指向前右方，侧面可见完整枪身——镜像得左），4帧行走；行4（底行）向右下行走（斜向右下，卡宾枪低姿戒备45°横跨身体——镜像得左下），4帧行走。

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
Row 3: shoot facing RIGHT (right profile, both hands holding shotgun shouldered pointing right, full shotgun visible in side view, pump forend and stock clearly visible, wide muzzle flash at barrel tip — mirror to LEFT), 4 recoil frames,
Row 4 (bottom): shoot facing DOWN-RIGHT (diagonal toward bottom-right, both hands holding shotgun shouldered, barrel points diagonally down-right, wide muzzle flash at barrel tip — mirror to DOWN-LEFT), 4 recoil frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持泵动霰弹枪抵肩，粗黑金属枪管，黑色聚合物泵动前握把带防滑纹，深色金属机匣，木质枪托，枪管下方管状弹仓，枪口有宽大火光（比步枪枪火更爆裂）。行1（顶行）向上射击（背面，枪管指正上方，双手持霰弹枪，泵动前握把可见，仅见枪口和枪托——霰弹枪大幅透视缩短，保持整体高度紧凑确保脚不被裁，宽大火光），4帧后座；行2向下射击（正面，双手持霰弹枪抵肩，枪管指向下方朝向镜头——霰弹枪透视缩短，枪口正对镜头可见，宽大火光），4帧后座；行3向右射击（右侧影，双手持霰弹枪抵肩指向右，侧面可见完整枪身，泵动前握把和枪托清晰可见，宽大火光——镜像得左），4帧后座；行4（底行）向右下射击（斜向右下，双手持霰弹枪抵肩，枪管斜指右下，宽大火光——镜像得左下），4帧后座。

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
Row 3: walk facing RIGHT (right profile, shotgun held low-ready pointing forward-right, full shotgun visible in side view, pump forend and wooden stock clearly visible — mirror to LEFT), 4 walk frames,
Row 4 (bottom): walk facing DOWN-RIGHT (diagonal toward bottom-right, shotgun held low-ready at 45-degree angle across body — mirror to DOWN-LEFT), 4 walk frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格（4列×4行），全帧同一角色，斜45度顶视角，品红纯色背景(RGB 255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。年轻矫健白人男性，棕短发神情坚毅，深灰战术夹克，白T恤，深蓝修身牛仔裤，纯黑运动鞋(#1a1a1a无绿色偏色)，右腰黑色枪套。双手持泵动霰弹枪低姿戒备，粗黑金属枪管，黑色聚合物泵动前握把带防滑纹，深色金属机匣，木质枪托，枪管下方管状弹仓。霰弹枪斜挎身体如"/"从右肩到左腰。行1（顶行）向上行走（背面，霰弹枪低姿戒备，枪管指向上方远离身体，仅见枪口和枪托——身体遮挡枪身中部），4帧行走；行2向下行走（正面，霰弹枪低姿戒备横于腰间，机匣居中），4帧行走；行3向右行走（右侧影，霰弹枪低姿戒备指向前右方，侧面可见完整枪身，泵动前握把和木质枪托清晰可见——镜像得左），4帧行走；行4（底行）向右下行走（斜向右下，霰弹枪低姿戒备45°横跨身体——镜像得左下），4帧行走。
