# KiCad 分析与 PCB 工具（第三方 Skills / 编辑器 / MCP）

本页说明 KiCad 相关的**第三方** Skills、编辑器与 MCP 配置。它们都不随本仓库 vendoring，按需安装。

## 1. KiCad 分析与 PDF 原理图：`aklofas/kicad-happy`

- 上游：<https://github.com/aklofas/kicad-happy>（MIT，2.1K stars，1.7K installs）
- 性质：纯 Python 3.10+ 的 Skills，**不需要安装 KiCad**；直接解析 `.kicad_sch`、`.kicad_pcb`、Gerber，或读取 PDF 原理图作为参考设计。
- 安全审计：`kicad` 在 skills.sh 上为 Gen **Safe**、Socket **Critical（gptAnomaly）**、Snyk **Medium**。启用前查看 `SKILL.md` 与 `scripts/`。

安装（本仓库脚本，全局安装到 `~/.agents/skills`，直接安装上游全部 11 个 Skills）：

```bash
# 先预览
bash scripts/install-kicad-happy-skills.sh --dry-run

# 安装上游全部 Skills
bash scripts/install-kicad-happy-skills.sh
```

不使用脚本时等价命令：

```bash
npx skills add aklofas/kicad-happy --skill kicad -g -a universal -y
```

上游各 skill 分工：

| Skill | 用途 |
| --- | --- |
| `kicad` | 解析原理图/PCB/Gerber，读 PDF 参考设计；网表追踪、BOM 提取、ERC/DRC/DFM 检查、电源树/稳压电路分析 |
| `spice` | 为识别出的子电路生成 SPICE testbench，验证滤波器/增益/分压比 |
| `emc` | EMC 预合规规则检查（辐射、PDN、差分对偏斜、ESD 等） |
| `datasheets` | 从 datasheet PDF 提取引脚、电气特性、外设、拓扑 |
| `bom` | BOM 分析、比价、采购跟踪 CSV、按供应商生成订单文件 |
| `digikey` / `mouser` / `lcsc` / `element14` | 元件搜索与 datasheet 获取 |
| `jlcpcb` / `pcbway` | 打样/贴片设计规则与下单流程 |

用法：装好后直接对 Agent 说「用 kicad skill 评审 `board.kicad_pcb` 和它的原理图」「从 `ax7z010_ax7z020_SCH.pdf` 第 8 页提取 PHY 周边元件和网络」。

注意：`kicad` skill 只做分析与参考提取，**不会把 PDF 转成 `.kicad_sch` 工程**；它也不包含 EMC/SPICE（那是独立的 `emc`/`spice` skill）。

## 2. Kelvin 编辑器、CLI 与 MCP：`hridaya423/kelvin`

- 上游：<https://github.com/hridaya423/kelvin>（GPL-3.0，1.0K stars，v0.2.3 beta）
- 性质：Rust 写的独立 KiCad 10 编辑器，直接打开/保存 KiCad 10 文件，**不需要安装 KiCad**；带 CLI 与 MCP server。
- 支持 Altium / Allegro / PADS / EasyEDA / Eagle 等导入，**不支持 PDF**。
- Beta 注意：只打开项目副本；KiCad 与 Kelvin 的规则检查可能有差异，见上游 `docs/deviations.md`。

Windows 安装（manual）：

1. 从 [Releases](https://github.com/hridaya423/kelvin/releases) 下载 `Kelvin-windows-x64.exe` 和 `SHA256SUMS`，校验 SHA256。
2. 该 exe 是 7z 自解压包，解压后可得到 `Kelvin.exe` 与 `kelvin-cli.exe`；可解压到 `F:\Program Files\Kelvin`。
3. 安装目录需要当前用户写权限（`state\running-0.2.3` 锁文件与自带更新），例如：
   `icacls "F:\Program Files\Kelvin" /grant "<user>:(OI)(CI)M" /T`
4. 验证：`"F:\Program Files\Kelvin\kelvin-cli.exe" version` → `0.2.3`。

CLI 常用命令：

```text
kelvin-cli.exe version
kelvin-cli.exe pcb fab BOARD --preset ...     # 制造包
kelvin-cli.exe pcb ibom BOARD                 # 交互式 HTML BOM
kelvin-cli.exe pcb autoroute BOARD            # 自动布线
kelvin-cli.exe mcp                            # stdio MCP server
kelvin-cli.exe mcp --attach                   # 连到已打开的 Kelvin GUI
kelvin-cli.exe mcp --full-tools               # 展开全部 690 个工具
```

MCP 配置（stdio JSON，任意 MCP client）：

```json
{
  "mcpServers": {
    "kelvin": {
      "command": "F:\\Program Files\\Kelvin\\kelvin-cli.exe",
      "args": ["mcp"]
    }
  }
}
```

使用 Magpie 时：

```bash
magpie library mcp add kelvin "F:\Program Files\Kelvin\kelvin-cli.exe" mcp --local
magpie library mcp show kelvin
```

默认 4 个工具：`open`、`search`、`do`、`render`（上下文友好）；需要全量工具时把 args 改为 `["mcp","--full-tools"]`。`kelvin-cli.exe mcp --attach` 可连接到 Kelvin GUI 中打开的工程，由 GUI 的 Review 面板逐条批准修改。

GUI 用法：运行 `Kelvin.exe`，打开项目副本，`Ctrl+J` 调出内置 agent（Review 模式）。

## 3. KiCad 9/10 MCP：`mixelpixx/KiCAD-MCP-Server`

- 上游：<https://github.com/mixelpixx/KiCAD-MCP-Server>（MIT，4.1K stars，stable 分支 v2.10.0）
- 性质：Python（KiCad SWIG `pcbnew`）+ TypeScript 的 MCP server，约 260 个工具：项目管理、PCB/元件/布线（17）、原理图（46）、ERC/DRC、导出（Gerber/PDF/STEP）、封装与符号库、封装/符号创建、datasheet、JLCPCB 元件库、Freerouting 自动布线、IPC 实时 UI 等。
- 前置：KiCad 9/10（含自带 Python 与 `pcbnew`）、Node.js 18+、npm、git、KiCad Python 依赖（脚本自动安装）。
- **不导入 PDF 原理图**；PDF 需要下一节的 `lucatib/kicad-mcp`。

安装（本仓库脚本）：

```bash
# 先预览
bash scripts/install-kicad-mcp-server.sh --dry-run

# 安装（默认 $HOME/KiCAD-MCP-Server，自动注册到 Magpie，名称 kicad）
bash scripts/install-kicad-mcp-server.sh

# 指定目录与 KiCad Python
INSTALL_DIR="F:\Program Files\KiCAD-MCP-Server" \
KICAD_PYTHON="F:\Program Files\KiCad\10.0\bin\python.exe" \
  bash scripts/install-kicad-mcp-server.sh
```

脚本等价于：

```bash
git clone --depth 1 --branch stable https://github.com/mixelpixx/KiCAD-MCP-Server.git "$INSTALL_DIR"
( cd "$INSTALL_DIR" && npm install && npm run build )
"$KICAD_PYTHON" -m pip install -r "$INSTALL_DIR/requirements.txt"
magpie library mcp add kicad node "$INSTALL_DIR/dist/index.js" \
  env=KICAD_PYTHON="$KICAD_PYTHON" env=LOG_LEVEL=error env=PYTHONUTF8=0 --local
magpie library sync
```

MCP 配置（任意 MCP client）：

```json
{
  "mcpServers": {
    "kicad": {
      "command": "node",
      "args": ["F:\\Program Files\\KiCAD-MCP-Server\\dist\\index.js"],
      "env": {
        "KICAD_PYTHON": "F:\\Program Files\\KiCad\\10.0\\bin\\python.exe",
        "LOG_LEVEL": "error",
        "PYTHONUTF8": "0"
      }
    }
  }
}
```

上游也提供 `setup-windows.ps1`（会改写 Claude Desktop 等客户端配置，按需使用）。升级：`git pull && npm install && npm run build`。

注意（Windows 中文系统）：如果父进程环境设置了 `PYTHONUTF8=1`（如某些 agent 默认），`kicad-cli` 的本地化输出（GBK）会解码失败，导致工具报 `'NoneType' object has no attribute 'strip'`。配置里保留 `"PYTHONUTF8": "0"` 可避免。

## 4. PDF 原理图转为 KiCad 工程：`lucatib/kicad-mcp`

- 上游：<https://github.com/lucatib/kicad-mcp>（5 stars，很新，v0.6.0）
- 包名：`qbtapp-kicad-mcp`，通过 uv 运行；要求 KiCad 10（实测 10.0.6–10.0.9）。
- 能力：`import_pdf` 从 CAD 打印出的**矢量 PDF**（Altium/KiCad/OrCAD/Eagle）重建 KiCad 工程（原理图 `.kicad_sch` + 项目符号库 + 多页 root 子树），校验网表并列出 `to_review`；`import_pdf_image` 处理扫描 PDF（需 `[image]` 额外依赖）；`import_orcad` 读 OrCAD `.DSN`；另有约 174 个工具。
- 使用前审阅代码，转换后人工核对（尤其引脚/位号/网络名）。

```bash
uvx qbtapp-kicad-mcp doctor              # 检测 KiCad 10 并准备运行时
uvx qbtapp-kicad-mcp                     # 作为 stdio MCP server 运行
```

Magpie 注册（可选）：

```bash
magpie library mcp add kicad-pdf uvx qbtapp-kicad-mcp env=PYTHONUTF8=0 --local
```

注意（Windows 中文系统）：同第 3 节，父进程若 `PYTHONUTF8=1`，`import_pdf` 读取 KiCad 版本时会被 `kicad-cli` 的 GBK 输出打断；实测加 `PYTHONUTF8=0` 后正常。

## 5. 推荐组合

| 目标 | 组合 |
| --- | --- |
| 审阅/检查 KiCad 工程、读 PDF 参考设计 | `kicad-happy`（`scripts/install-kicad-happy-skills.sh`） |
| 直接编辑、布局布线、DRC、渲染 KiCad 10 工程 | Kelvin GUI + Kelvin MCP |
| KiCad 9/10 原生深度自动化（含 Freerouting/JLCPCB） | `mixelpixx/KiCAD-MCP-Server`（`scripts/install-kicad-mcp-server.sh`） |
| PDF 原理图转 `.kicad_sch` | `lucatib/kicad-mcp` 的 `import_pdf`，逐项人工核对 |
| 手工从零画板 | Kelvin `kelvin.build({parts,nets,...})` 或 KiCAD-MCP-Server |

对 AX7Z020：官方 PDF 是矢量 PDF；转换后必须用 `pins.csv` 逐球核对，重点是 PHY straps（地址 1）、VCCIO35 跳线（J28/J29 不能同时短接）、LED/KEY。
