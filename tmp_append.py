import os
path = r'd:\GodotStudy\game-001\docs\ai-prompts.md'
with open(path, 'a', encoding='utf-8') as f:
    f.write("""

---

# 🎯 M4A1

## 二十八、主角持 M4A1 站立射击（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid, same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.

both hands holding M4A1 carbine shouldered,
dark charcoal grey metal receiver with flat top Picatinny rail,
medium-dark grey polymer handguard with heat shield ribs,
darker grey thin barrel with A2 flash hider at muzzle tip,
collapsible CAR-15 style stock: black metal arms + medium-light grey polymer buttpad,
straight STANAG magazine (NOT curved) in grey-brown distinct from receiver black,
black triangular front sight post with bayonet lug,
overall rifle silhouette noticeably longer and slimmer than AK, modern tactical look,
clear color separation: receiver darkest > handguard medium > stock buttpad lightest > magazine warm grey-brown.

Row 1 (top): shoot facing STRAIGHT UP (rear view, barrel points directly upward, both hands holding rifle,
only muzzle tip visible just above the head, keep character height compact,
muzzle flash at barrel tip), 4 recoil frames.
Row 2: shoot facing DOWN (front view, both hands holding rifle shouldered, barrel points down toward viewer,
straight magazine clearly visible, muzzle flash at barrel tip), 4 recoil frames.
Row 3: shoot facing RIGHT (right profile, both hands holding rifle shouldered pointing right,
collapsible stock and straight magazine visible in side view,
muzzle flash at barrel tip — mirror to LEFT), 4 recoil frames.
Row 4 (bottom): shoot facing DOWN-RIGHT (diagonal toward bottom-right, both hands holding rifle shouldered,
barrel points diagonally down-right, muzzle flash at barrel tip — mirror to DOWN-LEFT), 4 recoil frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格，斜45度顶视角，品红纯色背景(255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。角色同前。双手持M4A1卡宾枪抵肩，深炭灰金属机匣平顶皮卡汀尼导轨，中深灰聚合物护木带散热罩肋纹，深灰细枪管配A2消焰器，伸缩托（黑金属臂+中浅灰聚合物底板），直弹匣STANAG（非弧形）灰棕色区别于机匣黑色，黑三角准星座刺刀挂耳，整枪比AK更长更细现代战术感，颜色分离明确。行1正上射击（背面透视压缩），4帧后座；行2正下射击（正面直弹匣清晰），4帧后座；行3向右射击（侧影伸缩托直弹匣可见，镜像得左），4帧后座；行4右下射击（斜角，镜像得左下），4帧后座。

---

## 二十九、主角持 M4A1 行走（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid, same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.

both hands holding M4A1 carbine at low-ready,
dark charcoal grey receiver, medium-dark grey polymer handguard with heat shield,
collapsible stock (black arms + light grey buttpad), straight grey-brown STANAG magazine,
dark grey thin barrel with A2 flash hider.
Rifle held diagonally across body from right shoulder to left hip.

Row 1 (top): walk facing UP (rear view, rifle low-ready, barrel points up and away,
only muzzle tip and stock butt visible — body blocks middle), 4 walk frames.
Row 2: walk facing DOWN (front view, rifle low-ready horizontal across waist,
straight magazine centered, modern handguard clearly visible), 4 walk frames.
Row 3: walk facing RIGHT (right profile, full rifle with collapsible stock in side view — mirror to LEFT), 4 walk frames.
Row 4 (bottom): walk facing DOWN-RIGHT (3/4 angle, rifle at 45 degrees — mirror to DOWN-LEFT), 4 walk frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格，斜45度顶视角，品红纯色背景(255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。角色同前。双手持M4A1低姿，深炭灰机匣中深灰护木伸缩托灰棕直弹匣深灰细管A2消焰器，步枪斜跨胸前。行1正上走（背后仅见枪口和托底板），4行走帧；行2正下走（正面直弹匣居中），4行走帧；行3向右走（侧影全枪伸缩托可见，镜像得左），4行走帧；行4右下走（3/4斜角，镜像得左下），4行走帧。

---

## 三十、主角持 M4A1 站立 idle（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid, same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.

both hands holding M4A1 carbine at low-ready idle,
dark charcoal grey receiver, medium-dark grey polymer handguard,
collapsible stock, straight grey-brown STANAG magazine, dark grey barrel.
Standing upright, feet shoulder-width, rifle stable.
Subtle idle breathing variation across 4 columns, rifle motionless.

Row 1: idle facing UP (rear view, body blocks middle, muzzle and stock visible), 4 idle frames.
Row 2: idle facing DOWN (front view, straight magazine centered), 4 idle frames.
Row 3: idle facing RIGHT (right profile, full rifle side view — mirror to LEFT), 4 idle frames.
Row 4: idle facing DOWN-RIGHT (3/4 angle — mirror to DOWN-LEFT), 4 idle frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格，斜45度顶视角，品红纯色背景(255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。角色同前。双手持M4A1低姿站立，双脚开立步枪稳定。4列微呼吸变体，枪不动。行1正上、行2正下、行3正右（镜像得左）、行4右下（镜像得左下），各4帧。

---

## 三十一、主角持 M4A1 换弹（4行×4列，4方向）

**EN:**
```
1024x1040 pixel art sprite sheet, 4x4 grid, same character throughout,
top-down 45-degree view, all frames same character,
solid magenta background (RGB 255,0,255), 4px magenta gap between frames,
NES limited palette, 2-heads-tall, clean hard pixel edges, no gradient.

young athletic Caucasian male, short neat brown hair, determined expression,
dark grey tactical jacket, white crew neck t-shirt, dark blue slim jeans,
pure black sneakers (#1a1a1a, no green tint), black gun holster on right hip.

both hands working M4A1 reload, dark charcoal grey receiver, straight STANAG magazine visible.

4-frame reload — rifle stays in right hand on grip, left hand operates:
frame 1: left hand reaches for empty straight magazine on rifle, right hand holds grip,
frame 2: empty straight magazine pulled out and dropped, mag well empty on receiver,
frame 3: left hand grabs fresh straight STANAG magazine from belt, inserting into mag well,
frame 4: left hand slaps bolt catch/release on left side of receiver, reload complete.

Row 1 (top): reload facing UP (rear view, partial arm motion, rifle mostly hidden), 4 frames.
Row 2: reload facing DOWN (front view, hands and straight magazine clearly visible), 4 frames.
Row 3: reload facing RIGHT (right profile, full side view of reload — mirror to LEFT), 4 frames.
Row 4 (bottom): reload facing DOWN-RIGHT (3/4 diagonal — mirror to DOWN-LEFT), 4 frames.
```

**ZH:**
> 1024×1040像素精灵序列帧表，4×4网格，斜45度顶视角，品红纯色背景(255,0,255)，帧间4px品红间隔，NES红白机配色，二头身，硬像素边缘，无渐变。角色同前。双手操作M4A1换弹，深炭灰机匣直弹匣可见。4帧：帧1左手伸向空直弹匣、帧2拔出丢弃弹匣井空、帧3左手从腰间取新直STANAG弹匣插入、帧4左手拍机匣左侧空挂释放钮完成。行1正上、行2正下、行3正右（镜像得左）、行4右下（镜像得左下），各4帧。
""")
print('M4A1 done')
