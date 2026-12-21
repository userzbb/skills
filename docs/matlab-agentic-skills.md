# MathWorks MATLAB / Simulink Agentic Skills 安装说明

本仓库只保存安装脚本和说明，**不 vendor、不克隆第三方 skills**。MathWorks 官方的 Agentic Toolkit 体系包括：

| 上游 | 内容 | 本机状态 |
| --- | --- | --- |
| [matlab/matlab-agentic-toolkit](https://github.com/matlab/matlab-agentic-toolkit) | MATLAB Agentic Toolkit；上游当前发现 162 个 Skills | 未安装 |
| [matlab/simulink-agentic-toolkit](https://github.com/matlab/simulink-agentic-toolkit) | Simulink Agentic Toolkit（SATK）；上游当前发现 59 个 Skills | 已安装 `SATK-2026.12.c`，使用 18 个 Skills |
| [matlab/matlab-mcp-server](https://github.com/matlab/matlab-mcp-server) | MATLAB MCP Server，连接 Agent 与 MATLAB / Simulink | 已安装 `v0.17.0` |
| [matlab/agentic-toolkit-installer](https://github.com/matlab/agentic-toolkit-installer) | 官方安装器：下载工具包、安装 MATLAB 工具箱、配置 MCP 和 Skills | 本机安装来源 |

本机的 MATLAB Agentic Skills 是第三方的 MathWorks 官方工具包，不是本仓库自有 Skill；因此这里只保留安装说明和轻量安装脚本，上游源码和许可证仍归 MathWorks。许可说明见 [MathWorks PMRL License](https://www.mathworks.com/content/dam/mathworks/license/pmrl/license.md)；MATLAB MCP Server 只能按 MathWorks 软件许可与 MATLAB/Simulink 配合使用，不能共享给多个用户。

## 本机记录

以下是在本机检查到的实际状态，版本和数量会随上游更新变化：

- Windows，MATLAB **R2025b**，安装根目录 `D:\Program Files\Matlab2025b`
- 存储目录：`%APPDATA%\MathWorks\Agentic Toolkits\v1`
- `matlab-mcp-server.exe`：`github.com/matlab/matlab-mcp-server v0.17.0`
- `simulink-agentic-toolkit`：`SATK-2026.12.c`
- MATLAB 中已装工具箱：
  - MATLAB MCP Server Toolbox `0.5.0`
  - Simulink Agentic Toolkit `1.0.39`
- 已安装的 MathWorks Skills：**18 个**，来自 SATK 的以下分组：
  - `model-based-design-core`：12 个，必需组
  - `simulink-simulation`：4 个
  - `simulink-environment-fundamentals`：1 个
  - `signal-processing`：1 个
- MCP 由 **Magpie** 统一代理，服务名 `matlab`，stdio，经 Hub 向 omp 暴露 14 个 `matlab__*` 工具（如 `matlab__evaluate_matlab_code`、`matlab__run_matlab_file`、`matlab__model_read`、`matlab__model_edit`、`matlab__model_check`、`matlab__model_test` 等）。

## 前置依赖

| 依赖 | 要求 | 说明 |
| --- | --- | --- |
| MATLAB | 只使用 MATLAB：R2021a+；同时使用 MATLAB + Simulink：R2023a+ | 具体 Skill 还可能需要 Simulink Test、System Composer、Simscape、Stateflow、Requirements Toolbox 等，按 Skill 的 `manifest.yaml` 或工具包分组说明确认 |
| MCP 客户端 | 支持 stdio MCP 和 Agent Skills | Claude Code、Codex、Copilot CLI/VS Code、OpenCode 等可由官方安装器自动配置；omp 通过 Magpie 路由 |
| Magpie（当前采用） | 已启动，MCP Router 可用 | 统一管理 MCP 和 Skills，omp 只保留 Magpie 入口 |
| Node.js + npx | >= 22.20.0 | 仅在用 `scripts/install-matlab-agentic-skills.sh` 或 `npx skills add` 安装 Skills 时需要 |
| 官方 Agentic Toolkit Installer | Windows x64 / Linux x64 / macOS | 安装 MCP Server、MATLAB 工具箱和完整工具包时需要 |

## 安装 Skills

### 方式 A：使用本仓库脚本（只安装 SATK Skills）

脚本从上游 `matlab/simulink-agentic-toolkit` 获取 Skills，默认安装本机当前的 18 个；不会安装 MATLAB MCP Server、MATLAB 工具箱或 MCP 配置。

先克隆本仓库，在仓库根目录执行：

```bash
# 先预览
bash scripts/install-matlab-agentic-skills.sh --dry-run

# 只安装本机当前使用的 18 个 SATK Skills
bash scripts/install-matlab-agentic-skills.sh

# 安装 SATK 上游全部 59 个 Skills
bash scripts/install-matlab-agentic-skills.sh --all
```

脚本等价于：

```bash
npx --yes skills@latest add matlab/simulink-agentic-toolkit \
  --skill generate-mbd-algorithm-specification generate-plant-model-specification \
  simulink-arrange-model-layout simulink-author-input-signals simulink-build-model \
  simulink-build-streaming-dsp-model simulink-check-rapid-accelerator-compatibility \
  simulink-create-data-inspector-run simulink-curate-library-knowledge-graph \
  simulink-draft-requirements simulink-file-toolkit-bug-report simulink-find-example-model \
  simulink-manage-project simulink-run-parallel-simulations simulink-sanitize-model \
  simulink-setup-custom-libraries simulink-simulate-model stateflow-apply-layout \
  -g -y
```

查看上游清单：

```bash
npx skills add matlab/simulink-agentic-toolkit --list        # 发现 59 个
npx skills add matlab/matlab-agentic-toolkit --list         # 发现 162 个
```

### 方式 B：安装 MATLAB Agentic Toolkit 的全部 Skills

MATLAB Agentic Toolkit 上游有 162 个 Skills，本机当前未安装。需要时可直接用 Skills CLI：

```bash
npx skills add matlab/matlab-agentic-toolkit --all -g -y
```

也可以用 `--skill` 只选需要的 Skills，例如：

```bash
npx skills add matlab/matlab-agentic-toolkit --skill matlab-debug-code matlab-review-code -g -y
```

注意：`npx skills` 只安装 Skills，不会安装 MATLAB MCP Server 或 MATLAB 工具箱。Simulink Skill 中的 `model_*` 等工具依赖 MATLAB MCP Server 和 Simulink Agentic Toolkit 工具箱，必须另外用官方安装器安装。

### 方式 C：官方 Agentic Toolkit Installer（推荐完整安装）

下载官方安装器：

- [Windows 安装器](https://github.com/matlab/agentic-toolkit-installer/releases/latest/download/agentic-toolkit-installer.exe)
- 其他平台和完整选项见 [Agentic Toolkit Installer README](https://github.com/matlab/agentic-toolkit-installer)

Windows 示例：

```powershell
.\agentic-toolkit-installer.exe install --matlab-root "D:\Program Files\Matlab2025b"
```

安装器会下载 MATLAB MCP Server、MATLAB/Simulink Agentic Toolkit 和对应 MATLAB 工具箱，并按交互选择配置支持 Agent 的 Skills 与 MCP。常用管理命令：

```powershell
.\agentic-toolkit-installer.exe status
.\agentic-toolkit-installer.exe configure
.\agentic-toolkit-installer.exe uninstall
```

安装完成并重启 MATLAB 后，在 MATLAB 中验证：

```matlab
satk_doctor
```

如果准备配合 Magpie 统一代理，推荐让安装器只负责安装工具包和 MCP Server，跳过直接写入各 Agent 的 MCP 配置。例如使用 `--skip-configure`，然后按下一节在 Magpie 中配置 `matlab` MCP，并用上面的脚本或 `npx skills` 安装 Skills：

```powershell
.\agentic-toolkit-installer.exe install --skip-configure --matlab-root "D:\Program Files\Matlab2025b"
```

不要同时让 Agent 直连 `matlab` MCP，又让 Magpie 路由同一个服务；会出现重复工具或连接到错误配置。Magpie 当前的统一路由方式只需要在 Magpie Library 中保留一个 `matlab` 服务，并在 Agent 配置中保留 Magpie 入口。

### 本机已安装的 18 个 SATK Skills

| 分组 | 数量 | Skills |
| --- | ---: | --- |
| `model-based-design-core` | 12 | `generate-mbd-algorithm-specification`、`generate-plant-model-specification`、`simulink-arrange-model-layout`、`simulink-build-model`、`simulink-curate-library-knowledge-graph`、`simulink-draft-requirements`、`simulink-file-toolkit-bug-report`、`simulink-manage-project`、`simulink-sanitize-model`、`simulink-setup-custom-libraries`、`simulink-simulate-model`、`stateflow-apply-layout` |
| `simulink-simulation` | 4 | `simulink-author-input-signals`、`simulink-check-rapid-accelerator-compatibility`、`simulink-create-data-inspector-run`、`simulink-run-parallel-simulations` |
| `simulink-environment-fundamentals` | 1 | `simulink-find-example-model` |
| `signal-processing` | 1 | `simulink-build-streaming-dsp-model` |

## MCP 配置（Magpie 统一代理，当前采用）

本机所有 MCP 已交给 Magpie 管理。Magpie Library 中名为 `matlab` 的 MCP 服务负责启动 MATLAB MCP Server，Magpie 将工具经 Hub 路由给 omp；omp 自己的 `~/.omp/agent/mcp.json` 只保留 `magpie` HTTP 入口，不再直接添加 `matlab` 条目。

### 1. 在 Magpie 中添加 `matlab` MCP

在 Magpie 的 **Library → MCP** 新增 stdio 服务 `matlab`，按下表填写；也可以使用 `magpie library mcp add`（下方给出等价 CLI）：

| 字段 | 值（按本机实际路径修改） |
| --- | --- |
| 名称 | `matlab` |
| Transport | `stdio` |
| Command | `C:\Users\<you>\AppData\Roaming\MathWorks\Agentic Toolkits\v1\bin\matlab-mcp-server.exe` |
| 参数 1 | `--extension-file=C:\Users\<you>\AppData\Roaming\MathWorks\Agentic Toolkits\v1\toolkits\simulink-agentic-toolkit\tools\tools.json` |
| 参数 2 | `--matlab-root=D:\Program Files\Matlab2025b` |
| 环境变量 | `WINDIR=C:\Windows`（Windows 上必需） |
| 常驻 | `keepAlive: true`（Magpie CLI 用 `idle=never`） |
| 路由 Agent | 至少包含 `omp`；本机当前列出 `claude,codex,copilot,omp,opencode,pi,zed` |
| 调用超时 | 官方建议较长的 MATLAB 操作使用 600 秒；可在 Magpie 添加时加 `call-timeout=600`，或在客户端设置 `timeout: 600000` |

当前 Magpie Library 中实际配置（`magpie library mcp show matlab` 的输出，用户路径已泛化）：

```json
{
  "name": "matlab",
  "transport": "stdio",
  "command": "C:\\Users\\<you>\\AppData\\Roaming\\MathWorks\\Agentic Toolkits\\v1\\bin\\matlab-mcp-server.exe",
  "args": [
    "--extension-file=C:\\Users\\<you>\\AppData\\Roaming\\MathWorks\\Agentic Toolkits\\v1\\toolkits\\simulink-agentic-toolkit\\tools\\tools.json",
    "--matlab-root=D:\\Program Files\\Matlab2025b"
  ],
  "env": {
    "WINDIR": "C:\\Windows"
  },
  "agents": ["claude", "codex", "copilot", "omp", "opencode", "pi", "zed"],
  "keepAlive": true
}
```

等价的 Magpie CLI（在 Git Bash / 支持 Bash 的终端中；路径按实际替换）：

```bash
magpie library mcp add matlab \
  "C:/Users/<you>/AppData/Roaming/MathWorks/Agentic Toolkits/v1/bin/matlab-mcp-server.exe" \
  "--extension-file=C:/Users/<you>/AppData/Roaming/MathWorks/Agentic Toolkits/v1/toolkits/simulink-agentic-toolkit/tools/tools.json" \
  "--matlab-root=D:/Program Files/Matlab2025b" \
  agents=omp \
  env=WINDIR=C:/Windows \
  idle=never \
  call-timeout=600
```

要点：

- `--matlab-root` 必须是 MATLAB 安装根目录，不能包含 `\bin`。
- `--extension-file` 使用绝对路径；路径里有空格时整个参数必须加引号。Windows JSON 配置中反斜杠要写成 `\\`，或统一使用 `/`。
- `WINDIR` 必须传给 MCP Server（Windows 上启动 MATLAB/Simulink 需要）；Magpie 的 `env=WINDIR=C:\Windows` 等价于 Library 中的 `env` 字段。
- 本地目前只安装了 Simulink Agentic Toolkit，所以只有一个 `--extension-file`。如果以后同时安装 MATLAB Agentic Toolkit，请查看 `%APPDATA%\MathWorks\Agentic Toolkits\v1\state.yaml` 中 `mcp-servers.matlab.extensions`，按其中登记的扩展路径追加第二个 `--extension-file`；MATLAB MCP Server 支持多个 `--extension-file` 参数。
- 不需要在这里启动 MATLAB；Server 默认在第一次工具调用时连接已共享的 MATLAB 会话，或按 `--matlab-root` 启动新会话。要连接已经打开的 MATLAB 会话，在 MATLAB 中运行 `shareMATLABSession()`。

### 2. 开启路由并验证 Magpie 配置

```bash
# 查看当前配置
magpie library mcp show matlab

# 确保只路由给需要的 Agent（示例：只给 omp）
magpie library mcp agents matlab omp

# 开启 Magpie 的 MCP Router（让 omp 只看到一个 magpie 入口）
magpie library mcp router on

# 同步并查看配置
magpie library sync
magpie library mcp show matlab
```

omp 的 `~/.omp/agent/mcp.json` 只保留 Magpie 入口（或项目级 `.omp/mcp.json` 保持同样原则）：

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

修改后重启 Magpie/omp（客户端只在启动时发现 MCP 时，必须重启才能刷新工具目录）。如果之前已经在 omp 或其他客户端直接配置过 `matlab`，请删除该直连条目，只保留 Magpie 路由。

### 3. 验收

1. 在终端检查 MCP Server 版本：

   ```powershell
   & "$env:APPDATA\MathWorks\Agentic Toolkits\v1\bin\matlab-mcp-server.exe" --version
   # 本机输出：github.com/matlab/matlab-mcp-server v0.17.0
   ```

2. 检查 Magpie 工具目录：`magpie library mcp show matlab` 应包含上面的命令、参数、`env` 和 `agents`。经 Magpie Hub 查看工具列表时，本机能看到 14 个 `matlab__*` 工具，包括：

   ```text
   matlab__evaluate_matlab_code
   matlab__run_matlab_file
   matlab__run_matlab_test_file
   matlab__check_matlab_code
   matlab__detect_matlab_toolboxes
   matlab__model_overview
   matlab__model_read
   matlab__model_edit
   matlab__model_check
   matlab__model_test
   matlab__model_query_params
   matlab__model_read_diagnostics
   matlab__model_resolve_params
   matlab__model_scan
   ```

   工具数量会随 MATLAB MCP Server / 扩展更新变化。

3. 在 MATLAB 中运行 `satk_doctor`，预期结果 `PASS`；再在 Agent 中要求描述当前打开的 Simulink 模型，确认能调用 `matlab__model_overview` / `matlab__model_read`。

## 不使用 Magpie 时的直连配置（备选）

如果不使用 Magpie 路由，可在 omp 的 `~/.omp/agent/mcp.json` 中直接添加 `matlab`（不要与 Magpie 中的 `matlab` 同时启用）：

```json
{
  "$schema": "https://raw.githubusercontent.com/can1357/oh-my-pi/main/packages/coding-agent/src/config/mcp-schema.json",
  "mcpServers": {
    "matlab": {
      "type": "stdio",
      "command": "C:\\Users\\<you>\\AppData\\Roaming\\MathWorks\\Agentic Toolkits\\v1\\bin\\matlab-mcp-server.exe",
      "args": [
        "--extension-file=C:\\Users\\<you>\\AppData\\Roaming\\MathWorks\\Agentic Toolkits\\v1\\toolkits\\simulink-agentic-toolkit\\tools\\tools.json",
        "--matlab-root=D:\\Program Files\\Matlab2025b"
      ],
      "env": {
        "WINDIR": "C:\\Windows"
      },
      "timeout": 600000
    }
  }
}
```

Codex 直连时还需要在 `~/.codex/config.toml` 的 `[mcp_servers.matlab]` 中设置 `env_vars = ["WINDIR"]`，并可把 `tool_timeout_sec` 设为 600；Magpie 路由场景下由 Magpie 的 `env` 传递 `WINDIR`。使用 Magpie 时不要再设置这些直连项。

## 常见问题

| 现象 | 原因 / 处理 |
| --- | --- |
| Agent 列出 MATLAB 工具但没有 Simulink 工具 | `--extension-file` 路径错误或未传；指向 `...\toolkits\simulink-agentic-toolkit\tools\tools.json`，重启客户端 |
| 报 `no valid MATLAB environments found` | 没有共享 MATLAB 会话且缺少 `--matlab-root`；补上 MATLAB 根目录参数，或在 MATLAB 运行 `shareMATLABSession()` |
| MCP Server 启动失败或连接断开 | 检查命令是绝对路径、参数路径无 `~`/环境变量；Windows 显式传 `WINDIR`；检查 `--matlab-root` 是否正确 |
| `satk_doctor` 未定义或 `model_*` 工具报 undefined | MATLAB 工具箱未安装或安装后未重启 MATLAB；重新运行官方安装器，安装到正确的 `--matlab-root`，然后重启 MATLAB |
| 调用长时间仿真/测试超时 | 提高工具超时；官方建议 600 秒（Magpie 可用 `call-timeout=600`，直连客户端可用 `"timeout": 600000`） |
| Agent 里 `matlab` 工具出现两份 | 同时保留了直连 `matlab` MCP 和 Magpie 路由，或两个 scope 都注册了 `matlab`；只保留一种配置 |
| Skills 出现两份或过时 | 同时安装到多个 Agent 目录或共享 `~/.agents/skills`；保留一份，更新后重启 Agent。官方安装器的 `status` 可检查安装状态，`satk_doctor` 检查 MATLAB 侧 |
| `npx skills` 克隆 GitHub 失败 | 检查网络/代理和 Git URL 重写配置后重试；完整安装可改用官方 Agentic Toolkit Installer |
