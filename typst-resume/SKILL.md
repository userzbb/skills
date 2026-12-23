---
name: typst-resume
description: 中文单页技术简历的 Typst 排版与生成：照片右置、无页码、首行缩进、技能图标行、通用支柱名要点。用户要求按当前版式生成或更新 Typst 简历时使用。
---

# /typst-resume：中文单页技术简历

把 [OrangeX4/Chinese-Resume-in-Typst](https://github.com/OrangeX4/Chinese-Resume-in-Typst) 的版式固化为可直接复用的模板：A4 单页、照片右上、姓名与联系信息左置、无页码、项目段落首行缩进、技能段带图标。

## 何时使用

- 用户要求“按这个排版”生成一份新的中文技术简历；
- 需要在已有 Typst 简历上继续改内容；
- 要求导出可投递的 PDF。

只改经历措辞、不改文件时，先走 `/great-resume`；本 skill 只负责版式与成稿。

## 目录

```
assets/
  template.typ          # 版式母版（只读，不要在用户副本里改）
  resume-example.typ    # 已填好的示例，含所有版式写法
  icons/                # fa-*.svg、si-*.svg 及已收录的工具专用 SVG 图标
references/
  style-guide.md        # 版式、写作与校验规则
  icon-guide.md         # 技能图标查找来源、单色改色、正方形取景防错与验收规范
scripts/
  new-resume.sh         # 复制模板到目标目录并生成 resume.typ
```

## 快速开始

个人信息已写在 `assets/profile.yaml`（姓名、电话、邮箱、GitHub、学校/专业/成绩、校园经历、照片路径）。生成时自动带入，不用重复交代：

```bash
bash .agents/skills/typst-resume/scripts/new-resume.sh ~/resume-demo
cd ~/resume-demo
typst compile resume.typ resume.pdf
```

要换名字或换人时，改 `assets/profile.yaml`；临时覆盖姓名可传第二个参数。

生成的 `resume.typ` 顶部会 `#import "template.typ": *`，图标路径为 `icons/…`，三者必须在同一目录。

## 版式规则（改内容时不要破坏）

| 项 | 约定 |
| --- | --- |
| 纸张 | A4，页边距上下 0.9/0.8cm，左右 1.6cm |
| 字号 | 正文 9.2pt，标题主题蓝 `#1f4e79` |
| 照片 | 右上，宽 `8em`，3:4 裁剪；`photograph-width` 调大到 10em 会溢到第二页 |
| 页码 | 关闭，模板里已移除 `numbering` |
| 联系方式 | 左栏两行，`#info` 分两次调用；不加等宽字体 |
| 段落缩进 | 仅项目/经历描述段落，用 `#prose[...]`（左缩进 2em） |
| 加粗 | 只允许标题；要点与正文不加粗 |
| 要点 | 每条一个“支柱名：问题 → 机制 → 结果”，不用 markdown 列表以外的符号 |
| 技能 | 最后一段纯文字，格式 `图标 + 名称`，按系统→语言→容器→IaC→交付→观测顺序 |
| 字体 | 拉丁 `IBM Plex Serif` / `IBM Plex Mono`，中文回落 `Noto Serif CJK SC` |
| 技术名词 | 不使用行内代码（反引号 / raw）或等宽字体；路径、命令、字段名直接按正文排版 |

## 内容规则

完整规则见 [references/style-guide.md](references/style-guide.md)，核心约束：

- 一页；超过时先删要点，不缩字号、不加页。
- 项目条目字段顺序：加粗标题 → 灰色可点仓库地址 → 日期 → 灰色技术栈 → 一句话说明 → 要点。
- 校园/组织经历用同一套字段。
- **正文不加粗**；要点前缀用普通文字 `标签：`。
- 每条要点 = 通用支柱名 + 问题 + 机制 + 结果；不用第一人称，不写口语旁白。
- 日期取自仓库 commit；技术名词必须能在仓库里找到。
- 不写“精通/主导/负责一切”，不编造指标

## 字体安装

```bash
mkdir -p ~/.local/share/fonts/ibm-plex && cd ~/.local/share/fonts/ibm-plex
base=https://raw.githubusercontent.com/google/fonts/main/ofl
curl -fsSLO $base/ibmplexserif/IBMPlexSerif-Regular.ttf
curl -fsSLO $base/ibmplexserif/IBMPlexSerif-Bold.ttf
curl -fsSLO $base/ibmplexmono/IBMPlexMono-Regular.ttf
base_cjk=https://raw.githubusercontent.com/notofonts/noto-cjk/main/Serif/OTF/SimplifiedChinese
curl -fsSLO $base_cjk/NotoSerifCJKsc-Regular.otf
curl -fsSLO $base_cjk/NotoSerifCJKsc-Bold.otf
fc-cache -f
```

缺字体时 Typst 会告警并回落，版式仍可用，但观感会变。Windows 可把上述字体安装到 `%LOCALAPPDATA%\Microsoft\Windows\Fonts`（或编译时加 `--font-path fonts`），并用 `typst fonts` 确认能识别 `IBM Plex Serif`、`IBM Plex Mono`、`Noto Serif CJK SC`。

## 品牌图标

`assets/icons/si-*.svg` 来自 simple-icons，已把 `fill` 写成主题蓝。新增图标：

```bash
curl -fsSL -o icons/si-xxx.svg \
  https://raw.githubusercontent.com/simple-icons/simple-icons/develop/icons/xxx.svg
sed -i 's|<path d=|<path fill="#1f4e79" d=|g' icons/si-xxx.svg
```

使用非 `si-` 命名的图标（含 `fa-*` 与专用图标）时，把 `resume.typ` 里的 `t(path, label)` 定义为按完整相对路径加载 `image(path, height: 0.8em)`（如 `#t("icons/icon-make.svg", [Make])`），不要用只拼 `icons/si-<name>.svg` 的 `ti(name)`。

**新增或修改技能图标前必读 [references/icon-guide.md](references/icon-guide.md)**（怎么按来源找到合适图标、单色改色只改色值不剥 class、正方形 viewBox 只取长边扩边不裁切、禁止手工描边转矢量，以及改完必须渲染大图+实际尺寸图做五看验收）。核心规则：图标用纯 SVG、单色 `#1f4e79`（保留白色镂空）、尺寸统一 `0.8em`；无官方图标时可用第三方图标库的图形符号配明确标签，但绝不用假 logo 冒充官方 logo。

## 校验

```bash
typst compile resume.typ resume.pdf
pdfinfo resume.pdf | grep -E 'Pages|Page size'   # 必须是 1 页 A4
pdftotext -bbox resume.pdf - | head              # 确认没有内容被裁掉
```

交付前人工检查：照片未拉伸、日期靠右、仓库链接可点、无页码、正文没有加粗。

## 可选：PDF 与照片

- 照片：把 `profile.jpg` 放进目录，编译时传 `--input photo=profile.jpg`；不传则无照片、姓名居中。
- 需要 LaTeX 版本时另走 `/make-resume` 的 `.tex` 分支，本 skill 只产 Typst。
