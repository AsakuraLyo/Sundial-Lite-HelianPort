# Sundial Lite · Helian-MMCO 移植版（自用优化）

> [!IMPORTANT]
> **非官方的个人自用修改版。** 遇到问题请不要反馈给 Sundial Lite 或 Helian-MMCO 的原作者。
>
> *Unofficial personal-use edit. Please do not report issues from this edit to the upstream authors.*

以最新版 [Sundial Lite](https://github.com/GeForceLegend/Sundial-Lite)（作者 GeForceLegend）为底座，
移植了 [Helian-MMCO](https://github.com/MoAoXnX/Helian-mmco_Sundial-Lite_edit)（作者 MoAoXnX）里有价值的功能。

**默认调色与 Helian-MMCO 1.3.18 相同**：AgX 色调映射加 Helian 的自定义调色，以及 Helian 的曝光和暗角，其余画面默认与原版 Sundial Lite 一致。其他新功能都是可选项，集中在游戏内光影设置的「Helian-MMCO 移植」菜单里，按需开启。下面的 Flywheel 半透明修复修的是 bug，默认生效。

想要原版 Sundial 的调色：在「后期处理 → 色调映射」把曲线改回 uchimura，并把「暗角模式」改回原版。

## Bug 修复：机械动力 / Flywheel 结构半黑半透明

开着光影时，机械动力的移动结构（Flywheel 渲染、经 Colorwheel 兼容）会显示成半黑半透明，机械动力大炮（Create Big Cannons）的炮体发黑。原版 Sundial Lite 和 Helian-MMCO 都有这个问题。

原因是 Colorwheel 在半透明阶段画出的 Flywheel 几何体，被光影的“染色玻璃”半透明模型当成了玻璃处理。本修复给这类几何体单独标记材质，按不透明表面重新打光，并修正了 Colorwheel 的混合设置。不需要关闭 Flywheel。

## Bug 修复：玩家头颅等半透明实体半黑半透明

玩家头颅这类使用半透明渲染的实体和方块实体，Iris 会在延迟光照之后才绘制。原版 Sundial 没有为这个阶段准备程序，它们被当成染色玻璃，显示成半黑半透明。本修复新增 `gbuffers_block_translucent` 与 `gbuffers_entities_translucent`，按正常表面打光。开关：「Mod支持 → 半透明实体修复」，默认开启。

## Bug 修复：手持发光物品的拖影，以及结构、云盖在发光部分上

部分模组物品的发光层用的是类似“蜘蛛眼睛”的渲染方式。这一层拿在手上时，原版 Sundial 不会把它识别为手，而且它不写深度，于是出现两类问题：

- 转动视角时，TAA 和动态模糊按背景的运动推算它的位置，出现拖影。
- 之后才绘制的东西会画到它上面：机械动力结构（Flywheel 半透明阶段）、玻璃等半透明物体，以及天空和云。

本修复利用 Iris / OptiFine 提供的 `renderStage`，把手部阶段绘制的发光层标记为手：没有自己深度的发光像素速度设为 0；半透明阶段画在手部像素上的东西被忽略；发光层盖住天空的地方直接显示发光颜色。为了让天空像素上的材质标记可靠，开启时 colortex2 每帧清空。开关：「Mod支持 → 手持物品发光层修复」，默认开启。

## 调试选项

「实验性效果 → 调试: 标记渲染程序」：按绘制物体的渲染程序给物体涂纯色，用于排查模组物品的渲染问题。正常游玩请关闭。

## 新增功能

**光照**
- 主手 / 副手手持点光源，带屏幕空间阴影：拿光源的手不投影，另一只手会投影（仅 Iris）
- 太阳雨：下雨时保留一部分直射阳光

**雾与云**
- 体积雾的 Mie 前向散射：逆光看雾更亮、更有层次
- 方块云 / 写实云 / 平面云的 Mie 前向散射：朝太阳方向的云边发亮
- 日出日落时远处的泛光雾（山洞与室内不会出现）
- 反射中的写实云可单独降低画质，节省性能

**天空**
- 主世界夜空星星，随太阳轨迹旋转
- 可调的瑞利散射、臭氧吸收、大气标高与天空亮度（实验性）
- 可调的末地光色

**水与潮湿**
- 水浪区域变化：一些区域平静，一些区域浪大
- 实体和手的雨天潮湿效果

**调色**
- AgX 自定义调色：按 RGB 通道调节斜率、偏移、幂（ASC CDL）和饱和度

每项功能的实现方式、与 Helian 原版的区别、没有移植的内容，以及**如何调出接近 Helian 1.3.18 的观感**，见 [HELIAN_PORT.md](./HELIAN_PORT.md)。

## 安装

1. 安装 [Iris](https://modrinth.com/mod/iris)（推荐）或 OptiFine。
2. 下载本仓库（Code → Download ZIP）并**解压**，把解压出来的文件夹放进 `.minecraft/shaderpacks/`。
   - 放好后的结构应该是 `shaderpacks/<文件夹名>/shaders/...`。
   - 不要直接放 GitHub 下载的 ZIP：它多套了一层文件夹，光影加载器会认不出来。
3. 在游戏的光影设置中选择本光影包。

支持的游戏和加载器版本与原版 Sundial Lite 相同，见下方原版说明。

## 使用

- 新功能在：光影设置 → **Helian-MMCO 移植**，分为手持光源与太阳雨、雾的散射、云、星空与大气、水面与潮湿、AgX 自定义调色六组。
- AgX 自定义调色需要先在「后期处理 → 色调映射」中把曲线设为 AgX，并把 AgX 风格设为「自定义」。
- 手持点光源只在 Iris 下生效。

## 测试状态

- 所有着色器程序都在 Iris 与 OptiFine 两种模拟环境下做过编译检查，覆盖默认设置和全部功能同时开启的情况，相对原版没有新增编译错误。
- 默认设置下的画面与原版等价，已逐行核对预处理后的源码。
- **游戏内实测仍在进行中。** 手持光源阴影、星空旋转方向、大幅修改大气参数后的效果尤其需要实际确认。
- 移植代码在 AI 辅助下完成，本仓库仅供个人使用。原版作者在下方 README 中说明了社区与发布平台对 AI 修改作品的态度，请留意。

## 致谢与许可证

- [Sundial Lite](https://github.com/GeForceLegend/Sundial-Lite) © GeForceLegend
- [Helian-MMCO](https://github.com/MoAoXnX/Helian-mmco_Sundial-Lite_edit) © MoAoXnX；手持光源与阴影由 Han Wang（[LycanW](https://github.com/LycanW)）贡献

以上项目与本修改版均使用 [GNU General Public License 3.0](./LICENSE)。代码中所有改动处都标注了 `[Helian-MMCO port]`。

---

<details>
<summary><b>以下为原版 Sundial Lite 的 README（未修改）</b></summary>

# Sundial Lite

Sundial Lite is the free and open source version of Sundial, using [GNU General Public Licence 3.0](./LICENSE). It's designed to make the balance between quality, performance and compatibility. For the full version which is still not complete and need subscription for early testing versions, visit [Aifadian](https://afdian.com/a/geforcelegend). For legit issues, I'll try avoid using platforms blocked by GFW like Patreon, so sorry for some users having issue signing in this site.

[![Modrinth](https://img.shields.io/modrinth/dt/sundial-lite?color=00AF5C&label=Modrinth&logo=modrinth)](https://modrinth.com/shader/sundial-lite)
[![CurseForge](https://img.shields.io/curseforge/dt/1562387?color=F16436&label=CurseForge&logo=curseforge)](https://www.curseforge.com/minecraft/shaders/sundial-lite)

## Supported versions

Optifine released after 04.12.2019 (1.8.9 L5) is supported, however, latest Optifine (26.1 and above) becomes a bit buggy as the slow development speed cannot catch up with Minecraft's updating speed and lacks testing.

Theoretically can run on Iris 1.5.0 and above, but for less bugs, latest Iris is suggested.

Angelica (1.7.10) is reported to be mostly run, tho there still might be some bugs.

## Features

Sundial Lite contains most features from the full version and with some extra features, including but not limits to:

- Shadowmapping, including transparent shadow and water caustics
- Waving plants
- Full LabPBR support (LabPBR AO is disabled by default) and some optional builtin PBR material for certain blocks
- Builtin anisotropic filtering, does not need vanilla/Optifine's anisotropic enabled
- Smooth parallax for smoothed surface, and voxel parallax for exact cubic surface
- Parallax based normal for unified parallax and normal experience
- Percentage closer soft shadow, screen space shadow and cloud shadow
- Noisy SSGI and SSAO based on [screen space visibility bitmask from shadertoy (CC0)](https://www.shadertoy.com/view/XcdBWf)
- Screen space reflection with reflection filter
- Physical based atmosphere that considers player height
- Switchable blocky and realistic cloud, both can occlude ground if you fly high enough, and extra 2D plane cloud
- Vanilla weather rendering
- Switchable realistic and vanilla style water type
- Refraction based on one time offset
- Sunlight specular on transparent objects
- Water fog, nether fog and the end fog, also include galaxy for the end
- Volumetric light and volumetric fog
- Depth of Field
- Temporal anti aliasing
- Motion blur
- Bloom
- Average exposure
- Barrel/pincushion disortion
- Chromatic dispersion
- Tonemapping and some final color adjustments
- FidelityFX RCAS final sharpening
- Lots of configurable shader options for above features
- Correct held object support for SSGI, SSAO, Screen space shadow, reflection, DoF and TAA
- Compatible with Distant Horizons, Voxy, Vivecraft, Colorwheel, Super Resolution and Physics Mod Pro

As a compartion to the full version, it does not use voxelization and world space ray tracing, reducing volumetric light and reflection from computing 2 times to 1 time, losing multiple bounce reflection, but have much better performance and mod compatibility.

## Known issues

- As a deferred-rendering shaders, it does not work well on mods that use transparent objects without writing to depth, and can only see the closest transparent objects, like you cannot see water behind stained glass blocks
- Due to terrain culling in shadow and render distance limit, sometimes you may see sunlight leaks in caves and buildings, this is not that resolvable on shader side
- Minecraft 26.1's rendering order is very bad, causing some overlay designed to decorate solid object are rendering with transparent obejcts, causing enchantment glint, horse marking, banner pattern, spider/enderman eyes and so on cannot rendered correctly on deferred-rendering shaders, and very expensive to resolve on shader side
- Certain versions of Optifine (like 1.21.2 to 1.21.8 J6 Pre15) cannot use vanilla light texture in deferred pipeline correctly, disable `Mod support > Mod night vision compat` can fix it on those versions

## Notice for forks

Sundial Lite's opening source is not intended to let others make tons of forks at first. I just want to share my ideas and my code to the developer community, and let other developers take those ideas when they want if they open the source of their projects too (or ask my permission if GPL3 does not suit them). However, if this shader becomes the door of your shader developing experience, or helped a lot in your GLSL learning, I will be glad to hear that.

But please notice, AI edits are not welcomed in developer community. Modrinth will not receive works that all or mostly done by AI in the future, including fork with only or mostly AI edits, and CurseForge has the possibility to do it too. If you want to edit Sundial Lite and publish it, learning OpenGL Shading Language and do all the thing on your own is suggested, or your work may rejected by those platforms. Your work should be **YOUR** work, instead of something that only the AI worthes a credit.

</details>
