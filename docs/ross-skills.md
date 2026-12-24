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

**配置 MCP：直接装 Ross MCP Server Bundle**（一个压缩包含 chipscope / pdm / vivado-mcp-server / xsdb 四个服务器，Windows + Linux）：

```bash
bash scripts/install-ross-mcp-bundle.sh --dry-run
bash scripts/install-ross-mcp-bundle.sh
```

脚本从 AMD OMS 下载 `ross-mcp-bundle-<version>.tar.gz`（默认 `2026.12.1`，与 [Ross release](https://github.com/Xilinx/ross-ai-assistant/releases/tag/2026.12.1) 对应），解压后把四个 MCP 注册到 Magpie。详细参数、AMD token 和本地文件用法见 [Ross MCP Server Bundle 安装说明](ross-mcp-bundle.md)。也可以使用 Ross 自带的 `ross-setup` Skill 修复/升级现有配置；两种方式不要同时跑。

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

## MCP 配置步骤

以下流程按 Windows、AMD 工具 2026.2、Ross 2026.12.1 记录；其他版本替换对应路径和文件名。AMD 工具根目录以本机 `F:\AMDDesignTools\2026.2` 为例，MCP 文件放在 `%USERPROFILE%\amd-mcp`。Linux/macOS 把 `.exe`/`.bat`、路径分隔符和目录换成对应平台版本即可。

> 不要把 AMD 账号密码、下载令牌或签名下载链接写进聊天记录或仓库。令牌只在用户自己的终端中生成，下载脚本会自动读取。

### 1. 准备 AMD 工具和下载令牌

1. 安装并确认 Vivado / Vitis / PDM 可用。本机示例：

   ```powershell
   & "F:\AMDDesignTools\2026.2\Vivado\bin\vivado.bat" -version
   & "F:\AMDDesignTools\2026.2\Vitis\bin\vitis.bat" --version
   ```

2. 在**管理员 CMD 或 PowerShell** 中运行安装器自带的令牌工具，按提示登录 AMD 账号。不要把账号密码发给 Agent：

   ```cmd
   F:\AMDDesignTools\.xinstall\2026.2\bin\xsetup.bat -b AuthTokenGen
   ```

   成功后会写入 `%USERPROFILE%\.Xilinx\wi_authentication_key`，有效期约 7 天。令牌过期时重新运行上面的命令。

3. 如果已经安装 Ross Skills，可以直接使用 `ross-setup` Skill 的下载脚本；先检查令牌并只请求下载链接：

   ```powershell
   $py = "F:\AMDDesignTools\2026.2\tps\win64\python-3.13.0\python.exe"
   $dl = "$env:USERPROFILE\.agents\skills\ross-setup\scripts\oms_download.py"
   & $py -I $dl --version 2026.12.1 --links-only `
     vivado-mcp-server-oms-windows-amd64-2026.12.1.exe `
     chipscope-mcp-onefile-win-2026.12.1.zip `
     pdm-mcp-server-windows-amd64-2026.12.1.zip `
     xsdb-mcp-server-2026.12.1-windows-amd64.zip
   ```

   这里的 `--version` 是 **Ross 发布版本**（例如 `2026.12.1`），不是 Vivado 版本。没有 `oms_download.py` 时，也可以从 AMD 官网的 [Ross Agentic AI 下载页](https://www.amd.com/en/support/downloads/ross-agentic-ai.html) 手动下载同名文件。

### 2. 下载、校验和解压

```powershell
$out = "$env:USERPROFILE\amd-mcp"
New-Item -ItemType Directory -Force $out | Out-Null

& $py -I $dl --version 2026.12.1 --out $out `
  vivado-mcp-server-oms-windows-amd64-2026.12.1.exe `
  chipscope-mcp-onefile-win-2026.12.1.zip `
  pdm-mcp-server-windows-amd64-2026.12.1.zip `
  xsdb-mcp-server-2026.12.1-windows-amd64.zip
```

下载后核对每个文件的 SHA-256 与 AMD 页面/脚本输出，并解除 Windows 下载阻止、解压归档：

```powershell
Get-ChildItem $out -Filter *.zip | ForEach-Object {
  Expand-Archive -Path $_.FullName -DestinationPath $out -Force
}
Get-ChildItem $out -Recurse -File | Unblock-File
```

整理后的目录应包含：

```text
%USERPROFILE%\amd-mcp\
├── vivado-mcp-server-oms-windows-amd64-2026.12.1.exe
├── chipscope-mcp\chipscope-mcp-onefile-win\chipscope-mcp.exe
├── pdm-mcp\pdm-mcp-server-windows-amd64-2026.12.1.exe
└── xsdb-mcp-server-2026.12.1-windows-amd64\xsdb-mcp-server.exe
```

`xsdb-mcp-server-...` 目录中的 `scripts\` 必须和 `xsdb-mcp-server.exe` 放在一起；`pdm-mcp` 目录中的 `pdm-mcp-*.exe` 保持原路径即可。

### 3. 连接前自检

```powershell
$mcp = "$env:USERPROFILE\amd-mcp"
$amd = "F:\AMDDesignTools\2026.2"

# Vivado MCP 版本
& "$mcp\vivado-mcp-server-oms-windows-amd64-2026.12.1.exe" --version

# PDM MCP 必须显式指定 pdm launcher
& "$mcp\pdm-mcp\pdm-mcp-server-windows-amd64-2026.12.1.exe" `
  --verify --pdm-bin "$amd\PDM\bin\pdm.bat"
# 预期最后一行：[pdm-mcp] ready

# ChipScope 的只读预检；指定 cs_server，避免依赖客户端继承 PATH
$env:CHIPSCOPE_MCP_CS_SERVER = "$amd\Vivado\bin\cs_server.bat"
& "$mcp\chipscope-mcp\chipscope-mcp-onefile-win\chipscope-mcp.exe" `
  doctor --dry-run --dir "E:\path\to\workspace"
# 预期最后一行：DRY RUN: PASSED -- install would succeed

# XSDB MCP
& "$mcp\xsdb-mcp-server-2026.12.1-windows-amd64\xsdb-mcp-server.exe" --help
```

实际验证结果：Vivado MCP Server `2026.12.1`、PDM `ready`、ChipScope `2026.12.1` / `DRY RUN: PASSED`、XSDB MCP 列出 9 个工具。未连接板卡时，`chipscope_version` 和 `vivado_list_sessions` 仍应正常返回。

### 4. 五个 MCP 入口

| 名称 | 传输 | 命令 / URL | 参数和环境变量 |
| --- | --- | --- | --- |
| `amd-doc-search` | HTTP | `https://ross.amd.com/mcp/doc-search` | 无需凭据 |
| `vivado-mcp-server` | stdio | `vivado-mcp-server-oms-windows-amd64-2026.12.1.exe` | `args: ["--stdio"]`；`VIVADO_PATH` 指向 `Vivado\bin\vivado.bat` |
| `chipscope` | stdio | `chipscope-mcp-onefile-win\chipscope-mcp.exe` | `args: ["start"]`；`CHIPSCOPE_MCP_CS_SERVER` 指向 `Vivado\bin\cs_server.bat`；`CHIPSCOPE_MCP_OUTPUT_DIR` 指向输出目录 |
| `pdm` | stdio | `pdm-mcp\pdm-mcp-server-windows-amd64-2026.12.1.exe` | `args: ["--pdm-bin", "...\\PDM\\bin\\pdm.bat"]` |
| `xsdb` | stdio | `xsdb-mcp-server-...\xsdb-mcp-server.exe` | `args: ["--xsdb-path", "<Vitis 安装根目录>"]` |

注意：`--xsdb-path` 是 Vitis 安装根目录（包含 `bin\xsdb.bat` 的目录），不要再加 `bin\xsdb`。`VIVADO_PATH` 是 launcher 的完整路径，不是 `Vivado` 目录。客户端通常不继承终端 PATH，所以这四项路径都应显式写入配置。

### 5. 方式 A：Magpie 统一路由（当前采用）

Magpie 中可以统一管理五个 MCP 服务，并启用 MCP 路由。做法是：

1. 在 Magpie 的 MCP 设置中添加上述五个服务，按第 4 节的命令、参数和 `env` 填写，并确认每个服务能启动。
2. 开启 Magpie 的 MCP 路由，把五个服务路由给 omp。
3. omp 的 `~/.omp/agent/mcp.json` 只保留 Magpie HTTP 入口，不再重复添加五个直连服务：

   ```json
   {
     "$schema": "https://raw.githubusercontent.com/can1357/oh-my-pi/main/packages/coding-agent/src/config/mcp-schema.json",
     "mcpServers": {
       "magpie": {
         "type": "http",
         "url": "http://127.0.0.1:3425/mcp/magpie/hub/omp"
       }
     }
   }
   ```

4. 重启 Magpie/omp，确认 Magpie Hub 的工具列表包含 `amd-doc-search__*`、`vivado-mcp-server__*`、`chipscope__*`、`pdm__*`、`xsdb__*`。本机配置完成后 Hub 返回 190 个工具，其中 AMD 相关 55 个。

如果 omp 仍显示路由开启前的工具数量，重启 omp 让 MCP 重新发现工具；不要同时保留直连条目，否则会出现重复工具。

### 6. 方式 B：直接配置给 omp（不使用 Magpie 路由时）

如果不通过 Magpie，可以在 `~/.omp/agent/mcp.json` 中直接放入五个服务。以下示例路径按本机默认值，按实际用户名和安装盘修改：

```json
{
  "$schema": "https://raw.githubusercontent.com/can1357/oh-my-pi/main/packages/coding-agent/src/config/mcp-schema.json",
  "mcpServers": {
    "amd-doc-search": {
      "type": "http",
      "url": "https://ross.amd.com/mcp/doc-search"
    },
    "vivado-mcp-server": {
      "type": "stdio",
      "command": "C:/Users/<you>/amd-mcp/vivado-mcp-server-oms-windows-amd64-2026.12.1.exe",
      "args": ["--stdio"],
      "env": {
        "VIVADO_PATH": "F:/AMDDesignTools/2026.2/Vivado/bin/vivado.bat"
      },
      "timeout": 7200000
    },
    "chipscope": {
      "type": "stdio",
      "command": "C:/Users/<you>/amd-mcp/chipscope-mcp/chipscope-mcp-onefile-win/chipscope-mcp.exe",
      "args": ["start"],
      "env": {
        "CHIPSCOPE_MCP_OUTPUT_DIR": "C:/Users/<you>/chipscope-mcp-out",
        "CHIPSCOPE_MCP_CS_SERVER": "F:/AMDDesignTools/2026.2/Vivado/bin/cs_server.bat"
      },
      "timeout": 180000
    },
    "pdm": {
      "type": "stdio",
      "command": "C:/Users/<you>/amd-mcp/pdm-mcp/pdm-mcp-server-windows-amd64-2026.12.1.exe",
      "args": ["--pdm-bin", "F:/AMDDesignTools/2026.2/PDM/bin/pdm.bat"]
    },
    "xsdb": {
      "type": "stdio",
      "command": "C:/Users/<you>/amd-mcp/xsdb-mcp-server-2026.12.1-windows-amd64/xsdb-mcp-server.exe",
      "args": ["--xsdb-path", "F:/AMDDesignTools/2026.2/Vitis"]
    }
  }
}
```

不要同时使用方式 A 和方式 B：否则同一批工具会被加载两遍。直接配置 stdio 服务时，如果首次发现阶段服务尚未启动完毕，可以在 omp 中增大 `mcp.startupTimeoutMs`（例如设为 `15000`），或者重启 omp；ChipScope 工具数量较多时，omp 可能以 `mcp-chipscope` 子命令而不是单个 `mcp__` 工具形式展示，这是正常行为。

### 7. 在客户端验收

重启客户端后，检查以下工具：

- `vivado_doc_search`：查询 `connect_hw_server default URL`，应返回 `docs.amd.com` 的 UG835 结果；Magpie 中工具名带前缀 `amd-doc-search__vivado_doc_search`。
- `vivado_list_sessions`：应返回空会话列表或现有会话；随后调用 `vivado_start`（`working_dir` 为工程目录，`session_type` 为 `general` 或 `ipi`），在 `vivado_execute` 中执行 `puts [version -short]; puts [info nameofexecutable]`，最后 `vivado_stop`。本机验证到 `2026.2`。
- `chipscope_version`：应返回 `chipscope_mcp_version: 2026.12.1` 和 bundled `chipscopy` 版本。
- `pdm_diag`：应返回 `server_version: 2026.12.1`、`tool_count: 11`；首次使用前 `session_state` 为 `not running` 是正常的。
- `xsdb_session_info`（参数 `info: "list"`）：无会话时返回无活动会话，或返回已创建的 XSDB 会话。

常见问题：

- **Vivado 路径不对或找不到版本**：在配置中显式设置 `VIVADO_PATH`，使用完整 `vivado.bat` 路径，并重启客户端。
- **XSDB 报路径错误**：`--xsdb-path` 填 Vitis 根目录，不能包含 `bin/xsdb`。
- **ChipScope 找不到 `cs_server`**：设置 `CHIPSCOPE_MCP_CS_SERVER`；`cs_server` 必须与 Vivado 版本匹配。
- **OMS 返回 403/404 或 token 错误**：重新运行 `xsetup.bat -b AuthTokenGen`；检查 `--version` 和文件名是否与 AMD 页面一致。
- **工具重复或数量异常**：确认只使用 Magpie 路由或直连配置中的一种，然后重启客户端。

以上流程在 Windows 11、AMD 工具 2026.2、Ross MCP `2026.12.1` 上验证；技能和 MCP 版本升级后按相同步骤重新检查工具清单。
