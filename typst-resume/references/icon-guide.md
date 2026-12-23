# 技能图标指南：怎么找、怎么改色、怎么保证渲染不出问题

本指南沉淀自嵌入式工程师简历的实际踩坑。核心原则：**纯 SVG、单色 `#1f4e79`、正方形画布只扩不裁、改完必须看渲染图**。

## 一、怎么找到合适的图标（按优先级查）

### 1. 先查本地 `assets/icons/` 已有图标

先 `ls icons/` 查已有文件，能复用就不重复下载。加载时按完整相对路径引用（不要只写 `si-` 前缀拼接的 `ti(name)`，否则非 `si-` 命名的图标加载不到）：

```typst
#let t(path, label) = box([
  #box(baseline: 0.06em, image(path, height: 0.8em))#h(0.22em)#label
])
// 用法：#t("icons/si-cmake.svg", [CMake]) · #t("icons/icon-verilog.svg", [Verilog])
```

### 2. Simple Icons 官方库（首选，`si-*`）

- 官方仓库：`https://github.com/simple-icons/simple-icons`，SVG 在 `icons/<slug>.svg`。
- **slug 规则坑**：Claude Code 的 slug 是 `claudecode`（`claude-code` 是 404）；CMake 是 `cmake`。拿不准时拉取官方元数据 `data/simple-icons.json`（`{"icons": [{"title": ..., "source": ...}]}`）按 `title` 模糊搜索。
- **同名品牌必须核对元数据里的 `source` 字段**：
  - `make` 的 `source` 是 `https://www.make.com`（自动化平台 Make.com，**不是 GNU Make**），不能拿来配 `Make`；
  - `pi` 的 `source` 是 `https://pi.dev/favicon.svg`，确认就是 pi.dev 编程助手后再用；
  - `claude` 与 `claudecode` 是两个不同图标。
- **字标与图形符号区分**：有些 Simple Icons 图标是横向字标（如 `arm` 是 `arm` 小字横标、`stmicroelectronics` 偏横向）。`arm` 图标旁再写 `Arm` 会出现“小字 + Arm”重复；字标塞进 `0.8em` 高也会显小。用户要图形符号或方形图标时，优先选带独立图形的条目。
- 下载与改色（与原 `si-*` 规范一致）：

```bash
curl -fsSL -o icons/si-xxx.svg \
  https://raw.githubusercontent.com/simple-icons/simple-icons/develop/icons/xxx.svg
sed -i 's|<path d=|<path fill="#1f4e79" d=|g' icons/si-xxx.svg
```

### 3. FontAwesome（通用符号，常与 Make / OpenOCD / GDB 搭配）

FontAwesome 官方 SVG 走干净的 `<path d="...">`，纯色矢量、小尺寸辨识度高，适合没有独立 logo 的工具符号：

- 下载地址：`https://raw.githubusercontent.com/FortAwesome/Font-Awesome/6.x/svgs/solid/<name>.svg`
- 文件默认无 `fill`（默认黑）：下载后写 `fill="#1f4e79"`（若该文件同时被标题用 `icon()` 引用，注意 `icon()` 只替换字面 `"path d"`；为避免影响标题引用，复制成 `icon-*.svg` 专用副本再写 `fill`），或交给 `t()` 原样加载已预填颜色的文件。

### 4. Iconify 聚合 API（查第三方图标集）

Iconify 聚合了 Devicon、File Icons、Material Icon Theme、Bootstrap Icons、SVG Logos 等开源图标库，**第三方做的图标也可以用**，但优先挑“单色专版 / 图形符号版”。

- 搜索：`GET https://api.iconify.design/search?query=<关键词>&limit=15` → 返回图标 ID 列表（如 `devicon-plain:gcc`、`bi:amd`、`material-icon-theme:simulink`）。
- 下载 SVG：`GET https://api.iconify.design/<prefix>/<name>.svg`（单色图标可带 `?color=%231f4e79`）。
- Iconify 偶发 `403 Forbidden`（限流）：降低并发、带 `User-Agent`、稍后重试；换 `web_search` 或官方仓库兜底。
- 挑选经验：
  - 优先 `*-plain` 或单 `<path>` 的纯单色版本（如 `devicon-plain:gcc`），不要直接拿多色叠层版改单色（多色路径全填同色后叠层糊成一团）；
  - 优先 `viewBox` 正方形（`0 0 24 24`、`0 0 128 128`）且内部留白小的图标；
  - `material-icon-theme` 有些文件型图标是通用小显示器/文件外形，放大图看不对就换 FontAwesome 符号（如 `fa-gears` 表示 Make 比小显示器直观）。

### 5. 官方仓库 / 官网 / 维基共享资源 / `web_search`

当图标库都没收录时：

- **官方 GitHub 仓库**：用 GitHub API 查文件树 `GET /repos/<owner>/<repo>/git/trees/<branch>?recursive=1`，筛 `.svg` 或含 `logo`/`icon` 的路径。
  - 例：Zephyr 官方矢量 `doc/_static/images/logo.svg`（前 8 个 `<polygon>` 是折翼符号，后面 `<path>` 是文字）；Chisel 官网直接有独立图形 SVG `https://www.chisel-lang.org/img/chisel-tool-icon.svg`。
- **维基共享资源（Wikimedia Commons）**：直接下原文件 `https://commons.wikimedia.org/wiki/Special:FilePath/<文件名.svg>`。
  - 例：`KiCad_logo_square.svg`（方形 KiCad 徽章，改蓝保留白字效果很好）。
  - 若文件只有 `width`/`height` 没有 `viewBox`：补上 `viewBox="0 0 <width> <height>"` 并删掉 `width`/`height` 属性，保证缩放可控。
- **`web_search` 用法**：
  - 直接搜 `<工具名> logo svg github` 或 `raw.githubusercontent.com`；`filetype:svg` 在该搜索引擎常因无精确匹配被放宽，不如直接查官方仓库树或 Iconify。
  - **严防同名干扰**：搜 `Amaranth logo svg` 出来的 `Amaranth Advisors` 是对冲基金，不是 Amaranth HDL；核对域名和项目归属再下载。

### 6. 官方没有图形 logo / 语言标准无 logo 时怎么办

- 先**证实官方确实没有**再决定替代，不要凭空猜：
  - 例：Ninja-build 官网 `ninja-build.org` 首页只有纯文字 `<h1>Ninja</h1>`、官方仓库 `ninja-build/ninja` 文件树无任何图片/SVG 文件——官方确实无 logo。
- 替代优先级：
  1. **贴切的单色图形符号**：Ninja 用手里剑（Iconify `mdi:shuriken`，方形单 path）比闪电更贴名字；OpenOCD 用插头 `fa-plug`；GDB 用调试虫 `fa-bug`；STM32CubeMX 用立方体 `fa-cube`（若与 `STM32` 合并为一项 `ST`，直接用 ST 官方标 + `ST` 标签）。
  2. **同属项目的官方子品牌符号**：Vivado 用 AMD 官方箭头符号（Bootstrap Icons `bi:amd`，纯箭头不带字母；AMD 已收购 Xilinx）；Clang 用 LLVM 龙标（Simple Icons `llvm` 或单图标 SVG）；GCC 用 GNU 官方羊头（Simple Icons `gnu`）。
  3. **语言标准本身无品牌 logo（Verilog / SystemVerilog）**：用同一套社区图标集里的专用符号成对使用（如 Devicon `devicon:verilog` 芯片+V、`devicon:systemverilog` 芯片+SV），改单色后风格统一，不拿不相关的品牌 logo 冒充当官方 logo。
  4. **官方 logo 本身复杂，单色化后认不出**（典型：MATLAB 三色叠层膜曲面、GCC 蛋形细线）：改单色后若在大图检查中认不出形状，改用专门单色化过的版本（MATLAB 用 `file-icons:matlab`，自带白色折痕镂空）或 GNU 羊头配 `GCC`，**可辨识度优先于硬贴官方原图**。
- **禁止手工描边矢量化**：只有官方 PNG（如 Amaranth `docs/_static/logo.png`）时，不要写脚本做边缘检测/轮廓追踪转 SVG（内孔丢失变齿轮团块、多轮廓当多个实心 path 互盖、平滑把窄白缝抹平）。没有官方 SVG 就用 FontAwesome / Simple Icons 的近似图形符号并配清楚文字标签（如 Amaranth 配 `fa-spa` 花形图标）。

## 二、单色改色与 SVG 处理防错规则

### 1. 只改颜色值，绝不破坏 SVG 内部结构

最常见的图标变实心方块事故，来自“剥掉 `class`/`style` 再统一填蓝”：

- 很多官方 SVG 用 `class` 或 `style` 指定**白色镂空路径**（如 `fill:#ffffff`）。剥掉 `class` 后统一给 `<path>` 补 `#1f4e79`，镂空路径也被填成蓝色 → 图标变成一块实心色板。
- **安全做法（纯字符串/正则替换）**：
  - 普通单色图标：只把 `fill="currentColor"` 换成 `fill="#1f4e79"`，或 `<path d=` 前插入 `fill="#1f4e79" d=`；
  - 多色官方 SVG：只替换具体色值字符串（`s.replace('#314cb0', '#1f4e79')` 等），**保留 `#ffffff` 白色与 `fill="none"` 不变**；不要删 `class`、不要剥 `<style>`、不要给所有元素强行补 `fill`；
  - 渐变填充 `fill="url(#...)"` 或 `style` 里的颜色：单独立项处理或换成带渐变链接引用，别全局把 `url(#...)` 粗暴替成颜色字符串破坏引用语法；
  - 背景色块要删时只按精确特征删对应元素（如删掉 `<rect\b[^>]*#fcfbfd[^>]*/>`），不要连坐其它 `<rect>`。

### 2. 绝不拆散带 `<g transform>` 的图层

官方复合 SVG 的多边形坐标往往在局部坐标系，外层 `<g transform="matrix(a,0,0,d,e,f)">` 才决定它在页面上的位置。

- 不要只把 `<polygon>` 抽出来另写 `<svg>`（丢了外层矩阵，三角形就会散成一堆碎点）。
- 保留整个 `<g transform>` 原封不动，在**根 SVG 的 viewBox（变换后的页面坐标系）**上框住符号区域：`X = a*x + e`，`Y = d*y + f`（更复杂的变换链按嵌套矩阵依次计算）。取景框上边界不能超过文字起点，否则会圈进半截文字。

### 3. 正方形画布“只扩不裁”铁律

用户常要求图标“尽量正方形”，统一用 `viewBox` 对称扩边实现，**绝不改 path 几何、绝不拉伸**：

```
原 viewBox = x y w h
side = max(w, h)          // 必须取长边！
新 viewBox = (x + (w - side)/2)  (y + (h - side)/2)  side  side
```

- **为什么必须取 `max(w, h)`**：新方框完整包住原画布。若拿短边 `h` 当边长去框宽图形（如宽 `w=628`、高 `h=375` 却取 `side=375`），左右两端会被硬生生裁掉。
- **禁止手写正则解析 `path d` 估算外接框后裁紧**：相对命令、曲线控制点、隐式重复参数极易算错，算错就裁掉图标一部分（Simulink 箭头/方块被裁就是这么发生的）。原生 viewBox 留白大时，优先换内边距小的图标；只有路径坐标非常简单且能精确核对时才收紧，并必须按下一节渲染放大图验收。
- 技能图标全部使用 `.svg`（不用 PNG），配合 `height: 0.8em` 加载，所有图标高严格一致。

### 4. 合并/精简重复技能项

- 同一品牌/生态不要堆两个近义标签导致重复图标和重复字样：如 `STM32` 与 `STM32CubeMX` 可合并为一项 `ST`（ST 官方 logo + `ST`）；Arm 官方字标旁别再重复写 `Arm`。
- 用户明确不要的工具（如 Keil、Java）确认 `resume.typ` 和同步后的图标目录里都不残留。

## 三、改完后的强制视觉验收

**只看 `typst compile` 返回 0 不能证明图标没坏。** 每次新增或修改图标必须做视觉验收：

1. **先用 Typst 单独渲染“实际尺寸 + 大图”对照图**（快速定位问题，几秒出图）：

```typst
#set page(width: 17cm, height: 4.5cm, margin: 0.3cm)
#set text(font: ("IBM Plex Serif", "Noto Serif CJK SC"), size: 9.2pt)
#stack(spacing: 0.5em,
  [#t("icons/icon-simulink.svg", [Simulink]) · #t("icons/logo-zephyr.svg", [Zephyr])],  // 简历实际 0.8em
  grid(columns: (2.5cm, 2.5cm),
    box(height: 40pt, image("icons/icon-simulink.svg", height: 40pt)),                  // 大图看结构
    box(height: 40pt, image("icons/logo-zephyr.svg", height: 40pt))),
)
```

2. **再跑整份简历导出并放大技能区**（Windows 上可用 Python `subprocess` 调命令避免终端编码问题；`pdfinfo` 输出按 `bytes` 解码）：

```bash
typst compile resume.typ resume.pdf
pdfinfo resume.pdf | grep -E 'Pages|Page size'    # 必须 Pages: 1 且 A4
pdftoppm -png -r 300 -singlefile resume.pdf output-300dpi
# 用 pdftoppm 的 -x -y -W -H（300 DPI 下 A4 宽 2481、高 3508 px）裁出技能段放大图
pdftoppm -png -r 300 -f 1 -l 1 -singlefile -x 140 -y <技能区y像素> -W 2220 -H 480 resume.pdf skills-check
```

3. **五看验收清单**：
   - [ ] **看完整**：无实心色块（白色镂空被填）、无裁切残缺（箭头没尾巴、翅膀少半截）、无缩成细棍；
   - [ ] **看大小**：所有图标在 `0.8em` 下大小均匀，没有某个因原画布留白大而缩成芝麻，也没有横向挤占相邻文字；
   - [ ] **看颜色**：全部 `#1f4e79` 单色（允许白色镂空），无紫/橙/彩色残留；
   - [ ] **看对应与辨识**：图标和标签一一对应，无同名错标（如 Make.com 配 GNU Make），无两个图标一样分不清，无字标重复（如 `arm Arm`）；
   - [ ] **看整页**：`pdfinfo` 仍 `Pages: 1` A4；技能项变多超页时按 `style-guide.md` 删次要项或合并重复项，不缩字号、不加页。

## 四、图标同步到 skill 库（用户要求同步时）

1. 同时写入**仓库副本**与**本地生效的 skill 目录**（先确认本地目录是否是软链接，写到真实落点，避免改了一个副本另一个没生效）。
2. 清理废弃图标：只保留 `style-guide` 原始 39 个图标 + 当前简历 `resume.typ` 实际引用的图标文件；已从简历移除的图标若之前推进过库，一并删除。
3. 用 `git add -A <icons目录>` 包含新增与删除，核对 `git status` **只含图标文件变更**（不含 `profile.yaml` 等用户隐私或无关改动）再 commit、`git push`。
4. 推送后用 GitHub API `GET /repos/<owner>/<repo>/commits/main` 核对远端 `sha` 与本地 `HEAD` 一致。

## 五、本库当前可用的工具专用图标速查

以下图标已收录在 `assets/icons/`，技能行直接 `#t("icons/<文件名>", [标签])` 复用（均已预填 `#1f4e79`、正方形 viewBox）：

| 标签建议 | 文件名 | 图标内容与说明 |
| --- | --- | --- |
| `C` | `si-c.svg` | Simple Icons C 六边形 |
| `Python` / `Rust` / `Shell` | `si-python.svg` / `si-rust.svg` / `si-gnubash.svg` | Python / Rust / GNU Bash |
| `GCC` | `si-gnu.svg` | GNU 官方羊头（代表 GNU GCC；比蛋形细线在小尺寸下清楚） |
| `Clang` | `icon-clang.svg` | LLVM 龙标（Clang 属 LLVM 项目） |
| `Make` | `icon-make.svg` | FontAwesome `gears` 双齿轮（勿用 Simple Icons 的 `make`，那是 Make.com） |
| `CMake` | `si-cmake.svg` | Simple Icons 官方 CMake 三角标 |
| `Ninja` | `icon-ninja.svg` | `mdi:shuriken` 手里剑（Ninja-build 官方无 logo） |
| `Verilog` / `SystemVerilog` | `icon-verilog.svg` / `icon-sv.svg` | Devicon 芯片+V / 芯片+SV，成对风格一致 |
| `Amaranth` | `fa-spa.svg` | FA 花形符号（Amaranth HDL 官方只有 PNG，无官方 SVG，不用对冲基金标） |
| `Chisel` | `logo-chisel.svg` | 官网 `chisel-tool-icon.svg` 去 `#fcfbfd` 白底改蓝（细高凿子造型） |
| `Vivado` | `icon-amd.svg` | Bootstrap Icons `bi:amd`，AMD 纯箭头不带字母 |
| `MATLAB` | `icon-matlab.svg` | `file-icons:matlab` 单色版（保留膜曲面折痕白缝） |
| `Simulink` | `icon-simulink.svg` | `material-icon-theme:simulink` 三角+箭头+方块单色版（viewBox `0.48 0.48 3.28 3.28` 已精确收紧） |
| `KiCad` | `kicad-logo-square.svg` | 维基 `KiCad_logo_square.svg` 单色蓝+白字方形徽章（比横向 `si-kicad` 更清晰） |
| `ST` | `si-stmicroelectronics.svg` | ST 官方标（合并 `STM32`/`STM32CubeMX` 时标签写 `ST`） |
| `PlatformIO` | `si-platformio.svg` | Simple Icons PlatformIO |
| `Zephyr` | `logo-zephyr.svg` | 官方折翼 8 多边形保留 `<g transform>`（左尾小三角是原标造型，取景框 `5.21 4.13 627.92 375.07` 避开文字） |
| `OpenOCD` / `GDB` | `fa-plug.svg` / `fa-bug.svg` | 探针插头 / 调试虫符号（OpenOCD 无官方单色图标） |
| `Claude Code` / `Pi` | `si-claudecode.svg` / `si-pi.svg` | Simple Icons 官方 Claude Code（slug `claudecode`）与 pi.dev 图标 |
