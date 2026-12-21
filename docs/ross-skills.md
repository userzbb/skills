# AMD Ross Skills 安装说明

本仓库只保存安装脚本和说明，**不 vendor、不克隆第三方 skills**。AMD Ross（[Xilinx/ross-ai-assistant](https://github.com/Xilinx/ross-ai-assistant)）是 AMD 官方的 FPGA / Adaptive SoC 开发 Skills 集合，覆盖 Vivado、Vitis、HLS、AI Engine、Versal、PetaLinux 和硬件调试等硬件相关任务。

它和 [DevOps / SRE Skills](devops-sre-skills.md) 属于不同领域，因此使用单独的安装脚本：`scripts/install-ross-skills.sh`。

## 前置依赖

| 依赖 | 要求 | 说明 |
| --- | --- | --- |
| Node.js | **>= 22.20.0** | 当前 `skills@latest` 的 `engines` 要求；安装 Node 时自带 `npm`/`npx` |
| npx | 随 Node 安装 | 不需要预先全局安装 Skills CLI |
| Git | 可用即可 | Skills CLI 使用 `git` 克隆/解析上游仓库 |
| 网络 | npm registry + GitHub | 需要访问 `registry.npmjs.org`、`github.com`、`api.github.com` |
| Bash | 3.2+ | Linux/macOS 默认 bash；Windows 使用 WSL 或 Git Bash |
| 权限 | 对 `$HOME` 有写权限 | 默认写入 `~/.agents/skills`，并按本机检测到的 Agent 建立链接 |

脚本只安装 Skills，**不会安装 Vivado、Vitis、PDM、Vitis Model Composer，也不会配置 MCP 服务器**。很多 Ross Skills 需要相应 AMD 工具和 MCP 才能执行实际操作：

- [Vivado MCP Server](https://github.com/Xilinx/ross-ai-assistant/blob/main/docs/getting-started/vivado-mcp.md)
- [ChipScope MCP Server](https://github.com/Xilinx/ross-ai-assistant/blob/main/docs/getting-started/chipscope-mcp.md)
- [PDM MCP Server](https://github.com/Xilinx/ross-ai-assistant/blob/main/docs/getting-started/pdm-mcp.md)
- [XSDB MCP Server](https://github.com/Xilinx/ross-ai-assistant/blob/main/docs/getting-started/xsdb-mcp.md)
- `amd-doc-search`：AMD 文档搜索，按[官方说明](https://ross.amd.com/chat#setup)配置
- AMD 工具下载：[Ross Agentic AI 下载页](https://www.amd.com/en/support/downloads/ross-agentic-ai.html)

需要配置或修复这些 MCP 时，可以使用 Ross 自带的 `ross-setup` Skill。

## 安装

先克隆本仓库，在仓库根目录执行：

```bash
# 先看会执行什么命令
bash scripts/install-ross-skills.sh --dry-run

# 全局安装 Ross Skills
bash scripts/install-ross-skills.sh
```

脚本等价于：

```bash
npx --yes skills@latest add Xilinx/ross-ai-assistant --all -g -y
```

`--all` 会安装上游仓库当前发现的全部 **101 个** Skills，并安装到本机检测到的 Agent；`-g` 表示用户级安装，`-y` 跳过确认。安装完成后验证：

```bash
npx skills list -g
```

### 只安装其中一个 Skill

如果不需要整套 Ross Skills，可以直接指定名称：

```bash
npx skills add Xilinx/ross-ai-assistant --skill hls-optimize -g -y
npx skills add Xilinx/ross-ai-assistant --skill vivado-rtl-lint -g -y
```

查看上游清单：

```bash
npx skills add Xilinx/ross-ai-assistant --list
```

## 包含的 Skills（101 个）

以下按名称前缀分类，统计时间：2026-12-22。上游会更新，完整清单以 `npx skills add Xilinx/ross-ai-assistant --list` 和上游仓库为准。

| 类别 | 数量 | 代表性 Skills | 用途 |
| --- | ---: | --- | --- |
| `vivado-*` | 13 | `vivado-rtl-lint`、`vivado-simulate-rtl`、`vivado-timing-closure`、`vivado-ip-configurator` | Vivado RTL 检查、仿真、时序、IP 和版本控制 |
| `vitis-*` | 14 | `vitis-embedded`、`vitis-aie`、`vitis-create-aie-kernel`、`vitis-functional-sim` | Vitis 嵌入式平台、AI Engine、仿真和性能分析 |
| `hls-*` | 21 | `hls-architect`、`hls-optimize`、`hls-pipeline`、`hls-synth-report` | Vitis HLS 架构、流水线、综合报告和代码转换 |
| `vai-*` | 21 | `vai-quantization-guide`、`vai-compiler-options`、`vai-custom-op`、`vai-perf-analysis` | Vitis AI、模型量化、自定义算子和性能分析 |
| `hw-*` | 10 | `hw-ila-debug`、`hw-vio-debug`、`hw-ddrmc-debug`、`hw-xsdb-debug` | 硬件调试、ILA/VIO、DDR、NoC、PCIe 和 XSDB |
| `esw-*` | 7 | `esw-yocto-build`、`esw-gen-machine-conf`、`esw-jtag-boot`、`esw-program-flash` | 嵌入式 Linux、Yocto、设备树、JTAG 启动和烧录 |
| `segcfg-*` | 7 | `segcfg-overview`、`segcfg-design-check`、`segcfg-pl-reload` | Versal Segmented Configuration |
| `vmc-*` | 5 | `vmc-hub-configuration`、`vmc-aie-block-library`、`vmc-hdl-block-library` | Vitis Model Composer / Simulink |
| `pdm-*` | 2 | `pdm-estimate-power`、`pdm-what-if-analysis` | PDM 功耗估算和 what-if 分析 |
| `ross-*` | 1 | `ross-setup` | Ross MCP 服务配置、检查和修复 |

## 与 ax7z020 Skill 的关系

本仓库的 [`ax7z020`](../ax7z020/SKILL.md) Skill 提供 ALINX 黑金 AX7Z020 非 B 版的板级事实：引脚、MIO、连接器、启动、供电、Bank 电压和板载外设接线。它不包含通用例程源码。

两者可以同时使用：

- `ax7z020` 提供板卡特有的硬件事实；
- Ross Skills 提供 Vivado / Vitis / HLS / PetaLinux 等通用工作流和工具调用方法。

## 质量与注意事项

- **不要同时使用插件和脚本安装。** 如果已经在 Claude Code、Codex 或其他客户端安装了 `amd-ross-ai-assistant` 插件，不要再运行 `npx skills add`，否则每个 Skill 会被加载两次。
- **Skills 不等于工具链。** 安装后仍需准备对应版本的 Vivado、Vitis、PDM、Vitis Model Composer 和 MCP Server；每个 Skill 的最低版本要求见上游 README。
- **第三方代码以 Agent 权限运行。** 某些 Skill 会通过 MCP 执行 Tcl 或 Python；安装前建议先阅读对应 `SKILL.md`，不要在无授权的工程或板卡上自动运行未知命令。
- **Windows 环境。** 使用 Git Bash 或 WSL；确保 `git` 能正常访问 GitHub。若本机配置了 Git URL 重写或 SSH 端口受限，可先检查 `git ls-remote https://github.com/Xilinx/ross-ai-assistant.git`。
- 上游许可见 [Xilinx/ross-ai-assistant](https://github.com/Xilinx/ross-ai-assistant) 仓库。

## 更新与卸载

```bash
# 更新所有全局 skills
npx skills update -g

# 查看已安装的全局 skills
npx skills list -g

# 按名称卸载（示例）
npx skills remove hls-optimize -g -y
npx skills remove vivado-rtl-lint -g -y
```

如果使用脚本安装并希望保留可复现的 CLI 版本：

```bash
SKILLS_CLI_VERSION=1.10.1 bash scripts/install-ross-skills.sh
```
