# Sundial Lite + Helian-MMCO 移植版（自用优化）

> 个人自用的非官方修改版，不代表 Sundial Lite 或 Helian-MMCO 原作者。

以最新版 [Sundial Lite](https://github.com/GeForceLegend/Sundial-Lite)（`21367d1`，2026-11-29）为底座，
移植了 [Helian-MMCO](https://github.com/MoAoXnX/Helian-mmco_Sundial-Lite_edit)（1.3.18，对应 Git 提交 `010f386`）中有价值的功能。

- **默认调色与 Helian-MMCO 1.3.18 相同**（见下方「默认调色」）。除此之外，所有新选项的默认值都与原版 Sundial Lite 一致（已用预处理后的源码逐行核对，唯一差异是大气散射常量写法不同导致的浮点舍入，最多 1 ulp）。
- 所有移植过来的选项都在游戏内菜单 **「Helian-MMCO 移植」** 里，原版菜单没有改动（`sunPathRotation` 仍在「阴影」菜单）。
- 代码中所有改动处都标注了 `[Helian-MMCO port]`，方便以后同步上游。

## 移植的功能

| 功能 | 新选项 | 对应 Helian 选项 | 与 Helian 的区别 |
|---|---|---|---|
| 体积雾 Mie 前向散射 | `VOLUMETRIC_FOG_MIE_STRENGTH` `VOLUMETRIC_FOG_MIE_G` | 同名 | 直接复用上游已有的 `miePhase()`（与 Helian 的 `cloudMiePhase()` 公式相同）；保留上游的 ×5 雾亮度系数 |
| 云 Mie 前向散射（方块云、写实云、平面云） | `CLOUD_MIE_STRENGTH` `CLOUD_MIE_G` | `CLOUD_REALISTIC_MIE_*` | 改名，因为它对三种云都生效 |
| 云的阳光强度 | `CLOUD_SUNLIGHT_STRENGTH`（默认 10） | 同名（Helian 默认 7） | — |
| 反射中写实云的单独画质 | `CLOUD_REALISTIC_*_REFLECTION` | 同名 | 默认 0 / -1 = 跟随主设置；改用内部标记 `CLOUD_REFLECTION_PASS`，不再借用用户开关 `CLOUD_IN_REFLECTION` |
| AgX 自定义调色（ASC CDL） | `AGX_LOOK = 3` + `AGX_CUSTOM_*` | `AGX_LOOK = 3` + `SLOPE_*` `OFFSET_*` `POWER_*` `SAT_1` | power 使用标准 CDL 含义（Helian 是 `2 - POWER`）；负 offset 时加了下限保护，避免 NaN |
| 大气散射参数（实验性） | `ATMOSPHERE_RAYLEIGH_*` `ATMOSPHERE_OZONE_*` `ATMOSPHERE_RAYLEIGH_HEIGHT` `SKY_BRIGHTNESS` | `SKYC_*`、写死的臭氧与标高、`SKYBRIGHTNESS` | 臭氧与标高也做成了选项；`SKY_BRIGHTNESS` 是倍率（Helian 的 `SKYBRIGHTNESS` 是替换阳光亮度的绝对值） |
| 末地光色 | `END_LIGHT_COLOR_R/G/B` | `END_FOG_COLOR_R/G/B` | 替换了上游全部 10 处写死的 `vec3(0.5, 0.2, 0.8)` |
| 太阳雨 | `SUNSHOWER_STRENGTH`（下雨时保留的阳光比例） | `SUNLIGHTINRAIN`（下雨时削减的比例） | 含义相反；Helian 还把基础阳光从 9.5 降到 8.0，这里不改 |
| 水浪区域变化 | `WATER_WAVE_REGION_STRENGTH` | `WATER_WAVE1_STRENGTH` | 强度为 0 时不采样噪声，没有额外开销 |
| 实体与手的雨天潮湿 | `RAIN_PUDDLE_ENTITY` | 同名 | — |
| 主世界星空 | `OVERWORLD_STARS` `OVERWORLD_STARS_BRIGHTNESS` | 无开关（总是开启） | 星空只在主世界旋转（Helian 会让末地星空也转到一个固定角度）；加了亮度选项 |
| 日出日落雾泛光 | `SUNSET_FOG_BLOOM_STRENGTH` | `VOLUMETRIC_FOG_BLOOM` + `_STRENGTH` | **额外乘上玩家能看到的天空比例**，山洞和室内不再发光 |
| 主副手手持点光源 + 屏幕空间阴影 | `HELD_LIGHT_POINT` `HELD_LIGHT_RANGE` `HELD_LIGHT_SHADOW` `HELD_LIGHT_SHADOW_SAMPLES` | 同名（无总开关，总是开启） | 加了总开关；**仅在 Iris 下生效**（上游原有的手持光源增亮也仅限 Iris，避免 OptiFine 下重复计算） |

为了让星空能读取太阳轨迹角度，`sunPathRotation` 从 `Composite13.frag` 移到了 `settings/GlobalSettings.glsl`（选项名和默认值不变）。Helian 自 1.2.13 起就是这样做的。

## 默认调色（与 Helian-MMCO 1.3.18 相同）

| 选项 | 原版 Sundial Lite | 现在的默认值（= Helian） |
|---|---|---|
| 色调映射曲线 `TONEMAPPING` | uchimura | AgX |
| AgX 风格 `AGX_LOOK` | 默认 (0) | 自定义 (3) |
| AgX 最大曝光 `AGX_EV_MAX` | 6.0 | 5.0 |
| 曝光值 `EXPOSURE_VALUE` | 0.0 | -0.2 |
| 平均曝光强度 `AVERAGE_EXPOSURE_STRENGTH` | 0.60 | 0.56 |
| 自定义斜率 R / G / B | — | 1.02 / 1.00 / 1.00 |
| 自定义偏移 R / G / B | — | 0.02 / 0.02 / 0.02 |
| 自定义幂 R / G / B | — | 1.15 / 1.10 / 1.15（即 Helian 的 `POWER` 0.85 / 0.9 / 0.85，Helian 实际使用 `2 - POWER`） |
| 自定义饱和度 | — | 0.90 |
| 暗角模式 `VIGNETTE_STYLE` | 原版：色调映射后施加 | Helian：色调映射前对 HDR 施加，衰减为两倍 |

暗角不能只靠默认值复现：Helian 把暗角挪到了色调映射之前，并把指数写成 `exp2(-2·log2(e)·d·强度)`，即 `exp(-2·强度·d)`，所以新增了「暗角模式」选项。

没有改动的相关设置：泛光强度（原版 1.2，Helian 1.0）以及 Helian 对雨雾泛光混合的改动不属于调色，保持原版。

想换回原版调色：色调映射曲线改回 uchimura，暗角模式改回原版。

## Colorwheel / Flywheel 半透明修复（默认生效）

**症状**：开光影时，机械动力移动结构半黑半透明，机械动力大炮炮体发黑。

**原因**：Colorwheel 在半透明阶段绘制的 Flywheel 几何体，在延迟渲染管线里被当成染色玻璃处理；同时 Sundial 在 colortex1/2 的 alpha 通道里存的是打包数据，而 Colorwheel 对它们做了 alpha 混合。

**改动**（移植自你在另一个项目里修好的 Helian 1.3.14 ColorwheelFix 补丁，并适配了最新版管线）：
- `libs/Materials.glsl`：新增材质 `MAT_CLRWL_TRANSLUCENT = 6`。
- `programs/gbuffers/Textured.frag`：把 Colorwheel 半透明阶段的几何体标记为该材质。
- 新增 `clrwl_gbuffers_translucent.fsh/.vsh`，主世界、下界、末地各一份。
- `colorwheel.properties`：`clrwl_gbuffers` 与 `clrwl_gbuffers_translucent` 关闭 colortex1/2 的混合，colortex0 保留正常 alpha 混合。
- `programs/composite/Composite1.frag`（对应 Helian 的 Composite4）：这类像素不做折射，完全遮住背后的内容，环境光照使用与上游 `Deferred12.frag` 相同的公式。原补丁用的是 Helian 改写过的环境光公式，这里改成了上游公式，让 Flywheel 结构与普通方块亮度一致。
- `programs/composite/Composite5.frag`（对应 Helian 的 Composite4 反射部分）：反射按粗糙度加权，与不透明表面相同。

**验证**：Colorwheel 的 API 由模组在运行时注入，离线检查时用一个按调用方式推断类型的替身代替；所有 `clrwl_*` 程序（计算着色器除外）在 Iris 与 OptiFine 两种模拟下都能编译。实际效果仍需在游戏里确认，尤其是使用 PBR 材质包时会不会发白。

## 半透明实体修复（默认开启，`TRANSLUCENT_ENTITY_FIX`）

- 症状：玩家头颅等半透明方块实体或实体显示成半黑半透明。
- 原因：Iris 在延迟光照之后用 `gbuffers_block_translucent` / `gbuffers_entities_translucent` 绘制它们。上游没有定义这两个程序，Iris 退回到普通程序，结果在 Composite1 里被当成染色玻璃。
- 改动：新增这两个程序（主世界、下界、末地各一份），定义 `TRANSLUCENT_PHASE` 并打上 `MAT_CLRWL_TRANSLUCENT` 材质，沿用 Colorwheel 修复的打光路径；在 `shaders.properties` 中关闭这两个程序的混合。只对 Iris 生效，OptiFine 没有这两个程序。

## 手持物品发光层修复（默认开启，`HELD_ITEM_GLOW_FIX`）

- 症状：拿着某些模组的发光武器转动视角时出现拖影；机械动力的传动杆、粉碎轮等结构，以及云和天空，画在发光部分上面。
- 原因：发光层使用“蜘蛛眼睛”式渲染，由 `gbuffers_spidereyes` / `gbuffers_entities_glowing` 绘制，没有被标记为手，而且不写深度。原版游戏最后才画手，不写深度也没关系；在延迟渲染里，之后的半透明阶段和合成阶段会画到它上面。
- 改动：
  - `Textured.frag`：非手部程序在 `renderStage` 为手部阶段时，把材质标记为 `MAT_HAND`。
  - `Composite13.frag`：开启时每帧把 colortex2 清空为 0。天空不写 colortex2，不清空的话天空像素上是旧数据，无法判断发光层这一帧有没有画在那里。这和 BSL、Complementary 一样，把缓冲区常量放在选项的条件编译里。
  - `Composite0.frag`：实心深度和半透明深度都是天空、但被标记为手的像素，直接输出发光颜色，不画天空和云。
  - `Composite1.frag`：Deferred0 已标记为手（colortex6 中深度加 1）的像素上，忽略不是手本身的半透明层。
  - `Composite6.frag`：判断是否为手时，同时读取 G-Buffer 中的材质标记（Composite2 只在前景深度不是天空且开启反射时才记录）。
  - `Composite7.frag`：被标记为手、但深度不在手部范围内的像素，速度设为 0。
- 已知限制：发光层盖在天空上、背后还有远处的水或玻璃时，半透明层仍可能画在它上面（Deferred0 不会标记天空像素）。

## 调试：标记渲染程序（`DEBUG_PROGRAM_COLORS`，默认关闭）

按绘制物体的程序给物体涂纯色：红 = 实心手，品红 = 半透明手，蓝 = 实体，青 = 发光实体，黄 = 发光层，橙 = 信标光束，白 = 粒子，棕 = 方块实体，绿 = Colorwheel，紫 = 附魔光效与叠加层，灰 = 其他。

## 没有移植的内容

- **纯审美的默认值改动**：AgX 替代 uchimura、更厚更均匀的体积雾、更淡的雨雪雾、6 倍夜晚亮度、方块光颜色、泛光强度等。需要的话可以按下表手动调整。
- **近似技巧**：地面阳光高光（`GROUND_SUN_GLINT`）、逆光透叶光晕（`SUN_SSS_GLOW`）、改写的环境光公式（`ENVIROMENT_DARKNESS`、`SKY_LIGHT_OVERRIDE`、`SKY_LIGHT_GI`）。
- **写死的小改动**：月光偏蓝（`MOONLIGHT_TINT`）、云的风向、Physics Mod 雪的光滑度、原版 AO 选项。
- 调试残留的 `SLSR_TEST1`。

## 想接近 Helian 1.3.18 的观感

在「Helian-MMCO 移植」菜单中设置：

| 选项 | 值 |
|---|---|
| 体积雾前向散射 / 各向异性 | 0.1 / 0.7 |
| 云的前向散射 / 各向异性 | 0.06 / 0.7 |
| 云的阳光强度 | 7.0 |
| 反射中云的采样数 / 光照采样数 / 噪声层数 / 光照噪声层数 | 6 / 3 / 4 / 2 |
| 主世界星空 | 开 |
| 天空亮度 | 2.2 |
| 瑞利散射 R / G / B | 4.5 / 10.1 / 29.6 |
| 臭氧吸收 R / G / B | 4.0 / 6.0 / 0.2 |
| 瑞利散射标高 | 10500 |
| 末地光色 R / G / B | 1.0 / 1.0 / 0.7 |
| 太阳雨 | 0.05 |
| 水浪区域变化 | 1.0 |
| 日出日落雾泛光 | 0.1 |
| 手持点光源 / 范围 / 阴影 / 采样数 | 开 / 16 / 开 / 16 |

调色部分（AgX 与自定义调色、曝光、暗角）已经是默认值，不用再设置。

## 测试情况

- 用 glslang 编译检查了所有 275 个程序（模拟 Iris 和 OptiFine 的宏注入与 `#include` 展开），测试了默认设置、每个功能单独开启、全部功能同时开启这几种组合，相对原版没有新增编译错误。
  - 原版本身就有 13 个 Colorwheel 模组程序在这种离线检查下无法编译（依赖模组运行时注入的函数），不计入。
- **没有在游戏内实际运行过**，画面效果需要进游戏确认。特别需要留意：
  - 手持点光源的阴影与亮度。
  - 主世界星空的旋转方向是否与太阳一致。
  - 大幅修改大气散射参数时的天空颜色。

## 许可证与致谢

- Sundial Lite © GeForceLegend，GPL-3.0。
- Helian-MMCO 的改动 © MoAoXnX；手持光源与阴影由 Han Wang (LycanW) 贡献；均为 GPL-3.0。
- 本移植版同样以 GPL-3.0 发布，见 `LICENSE`。再分发时请保留以上署名并公开源码。
