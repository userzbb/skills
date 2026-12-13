# DevOps / SRE Skills 安装说明

本仓库只保存安装脚本和说明，**不 vendor、不克隆第三方 skills**。脚本通过 `npx skills` 把 skill 安装到用户级目录（默认 `~/.agents/skills`），再链接到本机检测到的 agent。这样多个项目共享同一套 skill，仓库里不会出现第三方代码。

## 前置依赖

| 依赖 | 要求 | 说明 |
| --- | --- | --- |
| Node.js | **>= 22.20.0** | 当前 `skills@latest`（1.10.1）的 `engines` 要求；安装 Node 时自带 `npm`/`npx` |
| npx | 随 Node 安装 | 不需要预先全局安装 Skills CLI，`npx` 会临时拉取 |
| Git | 可用即可 | Skills CLI 使用 `git` 克隆/解析 skill 仓库 |
| 网络 | npm registry + GitHub | 需要访问 `registry.npmjs.org`、`github.com`、`api.github.com`；GitHub API 触发限流时会回退到 `git clone`，速度较慢 |
| Claude Code | 已安装且存在 `~/.claude` | 用于生成 `~/.claude/skills` 软链接；未安装时仍会安装到 `~/.agents/skills` |
| Bash | 3.2+ | Linux/macOS 默认 bash 即可；Windows 需 WSL 或 Git Bash |
| 权限 | 对 `$HOME` 有写权限 | 写入 `~/.agents/skills` 和 `~/.claude/skills`，不需要 root |
| 仓库访问 | 公开仓库可直接访问 | 可直接 clone；只需脚本时单独下载 `scripts/install-devops-sre-skills.sh` |

## 安装

```bash
# 先看会执行哪些命令
bash scripts/install-devops-sre-skills.sh --dry-run

# 全局安装
bash scripts/install-devops-sre-skills.sh
```

脚本等价于对每个 skill 执行：

```bash
npx skills add <owner/repo@skill> -g -y
```

`-g` 表示用户级安装，`-y` 跳过确认提示。安装完成后用下面的命令验证：

```bash
npx skills list -g
```

### Claude Code 安装位置

脚本不带 `-a`，Skills CLI 会自动检测 `~/.claude`：skill 实际安装在 `~/.agents/skills`，并在 `~/.claude/skills` 建立符号链接。验证：

```bash
npx skills list -g          # Agents 一列应包含 Claude Code
ls -l ~/.claude/skills
```

## 包含的 skills（20 个）

安装量来自 skills.sh，查询时间：2026-12-13。

### CI/CD、GitOps、Kubernetes、数据库

| skill | 安装量 | 用途 |
| --- | ---: | --- |
| `wshobson/agents@deployment-pipeline-design` | 15.1K | 多阶段流水线、审批门禁、蓝绿/金丝雀、自动回滚 |
| `wshobson/agents@gitlab-ci-patterns` | 14.4K | GitLab CI stages、缓存、Runner、K8s 部署、GitOps 接入 |
| `wshobson/agents@gitops-workflow` | 12.8K | ArgoCD + Flux、App of Apps、同步策略、多集群 |
| `wshobson/agents@helm-chart-scaffolding` | 13.2K | Helm chart 结构、模板、values、校验脚本 |
| `wshobson/agents@k8s-manifest-generator` | — | Deployment/Service/ConfigMap/Secret 生产级清单 |
| `wshobson/agents@secrets-management` | 14.5K | Vault、AWS Secrets Manager、CI secrets、轮换 |
| `wshobson/agents@database-migration` | 19.0K | Sequelize/TypeORM/Prisma、零停机、回滚 |

### 可观测性与 SRE 闭环

| skill | 安装量 | 用途 |
| --- | ---: | --- |
| `wshobson/agents@prometheus-configuration` | 12.3K | 抓取、recording rules、告警规则、服务发现 |
| `wshobson/agents@grafana-dashboards` | 14.3K | 生产级 Grafana 看板 |
| `wshobson/agents@slo-implementation` | 11.5K | SLI/SLO、错误预算、SLO 告警（Snyk Warn） |
| `wshobson/agents@distributed-tracing` | 11.8K | 分布式追踪、服务网格可观测性 |
| `anthropics/knowledge-work-plugins@runbook` | 3.5K | 可重复执行的操作 Runbook；三项审计 Pass |
| `wshobson/agents@on-call-handoff-patterns` | 11.3K | 值班交接、升级路径、上下文传递 |
| `wshobson/agents@postmortem-writing` | 11.9K | 无责复盘、时间线、根因、行动项 |

### Grafana 官方监控包

| skill | 安装量 | 用途 |
| --- | ---: | --- |
| `grafana/skills@promql` | 10.5K | PromQL 写法、校验、性能优化、SLO burn-rate |
| `grafana/skills@dashboarding` | 10.3K | 通过 HTTP API 创建/修改 Grafana 看板 JSON |
| `grafana/skills@loki` | 9.7K | Loki 与 LogQL、日志管道、结构化元数据 |
| `grafana/skills@opentelemetry` | 7.8K | OTel SDK/Collector/Alloy、采样、K8s 注入 |
| `grafana/skills@alerting-irm` | 6.1K | 告警与 Incident Response Management |
| `grafana/skills@oncall-irm` | 4.9K | On-call 排班与事件响应流程 |

## 质量与审计

- 安装布局：真实文件在 `~/.agents/skills`，`~/.claude/skills` 为符号链接；Claude Code 直接读取这些链接。
- `wshobson/agents`：GitHub 43.5K stars、4.6K forks；默认清单中除 `slo-implementation` 为 **Snyk Warn（Medium）** 外，抽查的 `gitlab-ci-patterns`、`gitops-workflow`、`deployment-pipeline-design`、`database-migration`、`prometheus-configuration`、`secrets-management` 均为 Agent Trust Hub / Socket / Snyk 三项 Pass。
- `anthropics/knowledge-work-plugins`：GitHub 37.9K stars；`runbook` 为三项 Pass。
- `grafana/skills`：Grafana 官方仓库；抽查 `promql` 为三项 Pass。
- `wshobson/agents@incident-runbook-templates` **不在默认清单**：Snyk 为 **Fail / CRITICAL**（E004 提示注入；原因是包含未限定的批量终止后端、反向 NetworkPolicy、把 `VACUUM FULL` 当常规步骤等危险示例）。需要时单独安装，并先审阅其命令。
- 低于 1K 安装量的仓库没有放进默认清单，只作为可选扩展。

## 为什么是组合而不是一个“全流程”skill

- 单个 all-in-one skill 往往覆盖面广但深度不足，而且审计风险更高。例如 `jeffallan/claude-skills@devops-engineer`（13.2K 安装量，12.7K stars）的 Snyk 审计为 **Fail**，`sre-engineer` 的 Agent Trust Hub 为 **Fail**，因此没有作为默认项。
- `incident-runbook-templates` 内容实用但有 Snyk Critical 风险，默认换成 Anthropic 官方的 `runbook`；前者保留在可选扩展里。
- 专门的 ArgoCD skill 普遍安装量偏低（最高约 500），默认用 `gitops-workflow` 覆盖 ArgoCD + Flux；需要更深时再单独加装。
- 同一仓库的 skill 命名、结构和更新节奏一致，维护成本低于拼装多个来源。

## 更新与卸载

```bash
# 更新所有全局 skills
npx skills update -g

# 查看已安装的全局 skills
npx skills list -g

# 按名称卸载（示例）
npx skills remove promql -g -y
```

## 可选扩展

按实际技术栈追加，不影响默认清单：

```bash
# 生产数据库变更（PostgreSQL/Prisma/Drizzle/Kysely/Django/golang-migrate）
npx skills add affaan-m/ecc@database-migrations -g -y

# PostgreSQL / MySQL 专项
npx skills add planetscale/database-skills@postgres -g -y
npx skills add planetscale/database-skills@mysql -g -y

# ArgoCD 深入（1.3K stars，三项审计 Pass）
npx skills add bagelhole/devops-security-agent-skills@argocd-gitops -g -y

# 事故 Runbook 模板（注意：Snyk Fail / CRITICAL，安装前先审阅）
npx skills add wshobson/agents@incident-runbook-templates -g -y
```

## 注意

- 第三方 skill 会以 agent 的完整权限运行；安装前建议先阅读对应 `SKILL.md`。
- `slo-implementation` 为 Snyk Warn（Medium）；`incident-runbook-templates` 为 Snyk Fail（Critical），不在默认清单。
- 脚本使用 `npx skills@latest`；需要可复现版本时可指定，例如 `SKILLS_CLI_VERSION=1.10.1 bash scripts/install-devops-sre-skills.sh`。
