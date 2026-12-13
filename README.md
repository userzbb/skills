# skills

个人维护的 agent skills 集合，私有仓库（含个人简历信息）。

## 包含

| skill | 用途 |
| --- | --- |
| [typst-resume](typst-resume/SKILL.md) | 中文单页技术简历的 Typst 排版：照片右置、无页码、首行缩进、技能图标行；个人信息写在 `assets/profile.yaml` |

## DevOps / SRE skills 安装脚本

本仓库不 vendor 第三方 skills。`scripts/install-devops-sre-skills.sh` 通过 `npx skills` 全局安装一套 DevOps/SRE skill（`wshobson/agents` + Anthropic + Grafana 官方），不会把 skills 克隆进仓库。脚本使用全局安装，CLI 自动检测 Claude Code，并在 `~/.claude/skills` 建立符号链接（实际文件在 `~/.agents/skills`）。

**前置依赖**：Node.js **>= 22.20.0**（含 `npx`）、Git、可访问 npm registry 与 GitHub；Claude Code 已安装时自动链接到 `~/.claude/skills`，否则装到 `~/.agents/skills`。Windows 需 WSL 或 Git Bash。完整说明见 [docs/devops-sre-skills.md](docs/devops-sre-skills.md)。

```bash
# 查看将执行的命令
bash scripts/install-devops-sre-skills.sh --dry-run

# 全局安装
bash scripts/install-devops-sre-skills.sh
```

验证：`npx skills list -g`，并确认 `~/.claude/skills` 下有对应链接。完整清单、审计说明和可选扩展见 [docs/devops-sre-skills.md](docs/devops-sre-skills.md)。

## 使用

把某个 skill 目录放到项目的 `.agents/skills/` 下，或直接引用本仓库：

```bash
git clone git@github.com:userzbb/skills.git
cp -r skills/typst-resume <project>/.agents/skills/
```

生成简历：

```bash
bash .agents/skills/typst-resume/scripts/new-resume.sh ~/resume
cd ~/resume && typst compile resume.typ resume.pdf
```

## 注意

- `typst-resume/assets/profile.yaml` 含手机号、邮箱等个人信息，**仓库保持 private**。
- 模板来源：[OrangeX4/Chinese-Resume-in-Typst](https://github.com/OrangeX4/Chinese-Resume-in-Typst)，图标来自 simple-icons 与 Font Awesome。
