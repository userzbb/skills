# AMD Ross MCP Server Bundle 安装说明

AMD 在每个 Ross 版本里发布 **Ross MCP Server Bundle**（`ross-mcp-bundle-<version>.tar.gz`），一个压缩包包含 Windows 和 Linux 两套、共四个 MCP 服务器：

| 服务器 | 压缩包内路径（Windows / Linux） | 用途 |
|---|---|---|
| `chipscope` | `chipscope/windows-amd64/chipscope-mcp.exe` · `chipscope/linux-amd64/chipscope-mcp` | ILA / VIO / 调试核 |
| `pdm` | `pdm/windows-amd64/pdm-mcp.exe` · `pdm/linux-amd64/pdm-mcp` | Power Design Manager 功耗 |
| `vivado-mcp-server` | `vivado/windows-amd64/vivado-mcp-server-oms-windows-amd64-<ver>.exe` · `vivado/linux-amd64/vivado-mcp-server-oms-linux-amd64-<ver>` | Vivado 工程、仿真、实现、报告 |
| `xsdb` | `xsdb/windows-amd64/xsdb-mcp-server.exe` · `xsdb/linux-amd64/xsdb-mcp-server`（带 `scripts/*.tcl`） | JTAG / XSDB / hw_server |

当前脚本默认版本：**2026.12.1**，对应发布页：
<https://github.com/Xilinx/ross-ai-assistant/releases/tag/2026.12.1>。

> 下载说明：发布页上的 Bundle 链接会打开 AMD 下载表单（需要 AMD 账号）。脚本使用 AMD 官方 OMS 通道下载同一个文件：
> 先由 `xsetup -b AuthTokenGen`（装过 AMD 2025.1+ 安装器即可，Vivado 自带 `xsetup`）生成
> `~/.Xilinx/wi_authentication_key`，再调用 Ross `ross-setup` skill 自带的 `oms_download.py` 下载。
> 没有 token 也可以在浏览器里从 [Ross 下载页](https://www.amd.com/en/support/downloads/ross-agentic-ai.html) 下载后，用 `ROSS_BUNDLE_FILE` 指向本地文件。

## 安装

先确保已安装 Ross skills（里面有 `oms_download.py`）：

```bash
bash scripts/install-ross-skills.sh
```

然后在仓库根目录执行：

```bash
# 先看会做什么
bash scripts/install-ross-mcp-bundle.sh --dry-run

# 下载 2026.12.1 bundle → 解压到 ~/.local/share/ross-mcp-bundle →
# 把 4 个服务器注册到 Magpie（7 个 agent）并同步
bash scripts/install-ross-mcp-bundle.sh
```

脚本完成后 Magpie 的四个 Ross 服务都指向 bundle 内的二进制：

```
chipscope          ~/.local/share/ross-mcp-bundle/chipscope/windows-amd64/chipscope-mcp.exe start
pdm                ~/.local/share/ross-mcp-bundle/pdm/windows-amd64/pdm-mcp.exe --pdm-bin <PDM>
vivado-mcp-server  ~/.local/share/ross-mcp-bundle/vivado/windows-amd64/vivado-mcp-server-oms-windows-amd64-2026.12.1.exe --stdio
xsdb               ~/.local/share/ross-mcp-bundle/xsdb/windows-amd64/xsdb-mcp-server.exe --xsdb-path <Vitis>
```

### 常用选项 / 环境变量

| 名称 | 作用 | 默认 |
|---|---|---|
| `ROSS_VERSION` | Ross 版本（决定压缩包和 vivado 二进制文件名） | `2026.12.1` |
| `ROSS_MCP_DIR` | 解压根目录 | `~/.local/share/ross-mcp-bundle` |
| `ROSS_BUNDLE_FILE` | 直接用本地 `.tar.gz`，不下载 | — |
| `ROSS_MCP_AGENTS` | 注册到哪些 Magpie agent | `claude,codex,copilot,omp,opencode,pi,zed` |
| `VIVADO_ROOT` | Vivado 安装根（设置 `VIVADO_PATH` 与 `CHIPSCOPE_MCP_CS_SERVER`） | 不设置（服务器自行探测） |
| `VITIS_ROOT` | Vitis 安装根（`bin/xsdb` 的上级目录），写进 `--xsdb-path` | 不设置 |
| `PDM_BAT` | PDM 启动器（`pdm.bat` / `pdm`），写进 `--pdm-bin` | 不设置 |
| `--no-download` | 只用已有压缩包 | — |
| `--no-extract` | 不重新解压 | — |
| `--no-mcp` | 只下载/解压，不动 Magpie | — |
| `--dry-run` | 只打印要执行的命令 | — |

示例（把 AMD 工具路径一并写进 MCP 配置）：

```bash
VIVADO_ROOT="F:/AMDDesignTools/2026.2/Vivado" \
VITIS_ROOT="F:/AMDDesignTools/2026.2/Vitis" \
PDM_BAT="F:/AMDDesignTools/2026.2/PDM/bin/pdm.bat" \
bash scripts/install-ross-mcp-bundle.sh
```

## 验证

```bash
magpie library | sed -n '/MCP servers/,/Skills/p'
magpie library mcp show xsdb
```

用新会话测试（本会话 MCP 工具列表在启动时固定）：让 agent 调 `xsdb_session_info` 或 `vivado-mcp-server` 的版本工具。若 Vivado/Vitis 路径写错，服务器启动不会报错但会连到错误的环境，见 `ross-setup` 的说明。

## 与 ross-setup skill 的关系

- `ross-setup`（Ross 自带）能自动检测已装服务器、逐个下载并写各客户端配置，适合修复/升级/多客户端；
- 本脚本更直接：**固定从 Ross MCP Server Bundle 一次下载四个服务器，只写 Magpie**，适合本仓库的 Magpie 统一管理流程。
- 两者不要同时运行造成重复条目；重复时先 `magpie library mcp rm <name>` 再跑一次本脚本。

## 备注

- 脚本不安装 Vivado/Vitis/PDM，也不安装 skills（用 `install-ross-skills.sh`）。
- `amd-doc-search` 是远程 HTTP MCP（`https://ross.amd.com/mcp/doc-search`），不在 bundle 里，需在 Magpie 单独配置（`magpie library mcp add amd-doc-search https://ross.amd.com/mcp/doc-search`）。
- bundle 里同时有 `linux-amd64/`，也可以把同一压缩包拷到 Ubuntu 上，用同样脚本（Linux 分支）注册到那边的客户端；本脚本注册 Magpie，不写别的客户端。
