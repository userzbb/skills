# Agent Skills

本仓库提供两个可独立安装的 Skill。点击名称查看使用说明，或在项目目录运行对应的安装命令。

| Skill | 用途 | 安装命令 |
| --- | --- | --- |
| [ax7z020](ax7z020/SKILL.md) | ALINX 黑金 AX7Z020 非 B 版板级资料，含引脚表、MIO、启动、供电与连接器信息 | `npx skills add userzbb/skills --skill ax7z020` |
| [typst-resume](typst-resume/SKILL.md) | 用 Typst 生成和排版中文单页技术简历，支持照片、技能图标和 PDF 导出 | `npx skills add userzbb/skills --skill typst-resume` |

## 通过 skills.sh 安装

准备 Node.js 22.20.0 或更高版本（含 `npx`）和 Git，确保能访问 npm 和 GitHub。[skills.sh CLI](https://skills.sh/docs/cli) 可直接从 GitHub 仓库安装，无需先克隆仓库或在网站上搜索。

**只安装一个**，按需复制其中一条命令。

```bash
npx skills add userzbb/skills --skill ax7z020
```

```bash
npx skills add userzbb/skills --skill typst-resume
```

**两个都安装**，运行下面的命令并按提示选择 Agent。

```bash
npx skills add userzbb/skills --skill ax7z020 typst-resume
```

默认安装到当前项目。要在多个项目中使用，可在安装命令末尾加 `-g`。要指定 Agent，可加 `--agent codex` 或 `--agent claude-code`。

```bash
# 预览仓库中可用的 Skills，不执行安装
npx skills add userzbb/skills --list

# 分别查看当前项目和用户全局已安装的 Skills
npx skills list
npx skills list -g
```

## 安装后怎么用

### ax7z020

可以直接对 Agent 说「用 ax7z020 查 LED1 和 KEY1 的球位，写一个按键控制 LED 的 Verilog 模块和 XDC，并说明怎么上板验证」。

也可直接查看[板卡接线与启动](ax7z020/references/board.md)、[芯片球位表](ax7z020/references/pins.csv)和[连接器表](ax7z020/references/connectors.csv)。这些文件随 Skill 一起安装。

### typst-resume

可以让 Agent 按[排版指南](typst-resume/references/style-guide.md)生成简历。也可以用 Bash、Python 3（需 PyYAML）和 Typst 手动生成。以下命令以项目安装在 `.agents/skills/` 为例，目标目录请选用新目录。

```bash
bash .agents/skills/typst-resume/scripts/new-resume.sh ~/resume-demo
cd ~/resume-demo
```

脚本会带入示例资料。先在生成目录中替换 `resume.typ` 里的姓名、联系方式和经历，替换或移除示例照片，再编译并检查 PDF。

```bash
typst compile resume.typ resume.pdf
```

模板源自 [OrangeX4/Chinese-Resume-in-Typst](https://github.com/OrangeX4/Chinese-Resume-in-Typst)，图标来自 Simple Icons 与 Font Awesome。

## 可选工具 · 批量安装第三方 DevOps / SRE Skills

[安装脚本](scripts/install-devops-sre-skills.sh) 从 `wshobson/agents`、`anthropics/knowledge-work-plugins` 和 `grafana/skills` 拉取 20 个第三方 Skills。上面的两条单项安装命令都不会运行此脚本。完整清单、依赖和审计说明见[安装指南](docs/devops-sre-skills.md)。Windows 可使用 WSL 或 Git Bash。

先克隆仓库并预览命令。已有仓库副本时，直接在仓库根目录运行最后一行。

```bash
git clone https://github.com/userzbb/skills.git
cd skills
bash scripts/install-devops-sre-skills.sh --dry-run
```

确认清单后再执行。脚本会**全局安装并跳过逐项确认**。

```bash
bash scripts/install-devops-sre-skills.sh
npx skills list -g
```

## 可选工具 · 安装 AMD Ross 硬件 Skills

[AMD Ross Skills](docs/ross-skills.md) 是 AMD 官方的 FPGA/SoC 开发 Skills，上游为 [Xilinx/ross-ai-assistant](https://github.com/Xilinx/ross-ai-assistant)。它与上面的 DevOps / SRE 安装分开维护，使用单独的 [安装脚本](scripts/install-ross-skills.sh)：

```bash
# 先预览
bash scripts/install-ross-skills.sh --dry-run

# 全局安装 Ross Skills（101 个）
bash scripts/install-ross-skills.sh
```

脚本只安装 Skills，不安装 Vivado、Vitis、PDM 或 MCP 服务器。Ross 的 MCP 服务器直接用 [Ross MCP Server Bundle 安装脚本](scripts/install-ross-mcp-bundle.sh) 下载并注册到 Magpie（一个包带 chipscope / pdm / vivado-mcp-server / xsdb）：

```bash
bash scripts/install-ross-mcp-bundle.sh --dry-run
bash scripts/install-ross-mcp-bundle.sh
```

前置要求、MCP 配置和完整清单见 [Ross Skills 安装说明](docs/ross-skills.md)，bundle 参数见 [Ross MCP Server Bundle 安装说明](docs/ross-mcp-bundle.md)。

## 可选工具 · 安装 MathWorks MATLAB / Simulink Agentic Skills

[MathWorks Agentic Skills](docs/matlab-agentic-skills.md) 是 MathWorks 官方的 MATLAB / Simulink AI Skills 与 MATLAB MCP Server，上游为 [matlab/matlab-agentic-toolkit](https://github.com/matlab/matlab-agentic-toolkit) 和 [matlab/simulink-agentic-toolkit](https://github.com/matlab/simulink-agentic-toolkit)。使用独立的[安装脚本](scripts/install-matlab-agentic-skills.sh)直接安装两个上游仓库的全部 Skills：

```bash
# 先预览
bash scripts/install-matlab-agentic-skills.sh --dry-run

# 安装上游全部 Skills
bash scripts/install-matlab-agentic-skills.sh
```

脚本只安装 Skills 到 `~\.agents\skills`，不安装 MATLAB MCP Server 或 MATLAB 工具箱；使用 Magpie 时，Library 接管与启用由用户在 Magpie 中手动完成。完整安装、MATLAB/Simulink Agentic Toolkit 的区别，以及通过 Magpie 统一代理 `matlab` MCP 的配置步骤，见 [MathWorks Agentic Skills 安装说明](docs/matlab-agentic-skills.md)。

## 可选工具 · 安装 KiCad 分析与 PCB 工具

[KiCad 工具说明](docs/kicad-tools.md) 汇总第三方 KiCad 分析 Skills（上游 [aklofas/kicad-happy](https://github.com/aklofas/kicad-happy)）、KiCad 9/10 MCP（[mixelpixx/KiCAD-MCP-Server](https://github.com/mixelpixx/KiCAD-MCP-Server)）、Kelvin 编辑器/CLI/MCP 配置，以及可选的 PDF→KiCad 导入工具。

安装 kicad-happy 全部 Skills 到 `~\.agents\skills`（不安装 KiCad、Kelvin 或 MCP 服务器）：

```bash
# 先预览
bash scripts/install-kicad-happy-skills.sh --dry-run

# 安装上游全部 Skills
bash scripts/install-kicad-happy-skills.sh
```

安装 mixelpixx/KiCAD-MCP-Server（KiCad 9/10 MCP，需要本机 KiCad 9/10、Node.js 与 KiCad Python；脚本会构建并注册到 Magpie 的 `kicad` 服务）：

```bash
# 先预览
bash scripts/install-kicad-mcp-server.sh --dry-run

# 安装并注册到 Magpie
bash scripts/install-kicad-mcp-server.sh
```

Kelvin（KiCad 10 编辑器 + MCP）、PDF 导入（`lucatib/kicad-mcp`，`uvx qbtapp-kicad-mcp`）的安装和 MCP 配置步骤见 [KiCad 工具说明](docs/kicad-tools.md)。

## 延伸阅读

[userzbb/personal-skills](https://github.com/userzbb/personal-skills) 是独立维护的中文学习手册，涵盖 CI/CD、Kubernetes、可观测性、故障处理和 Linux 服务等主题，可直接在线阅读。
