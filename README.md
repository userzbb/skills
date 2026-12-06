# skills

个人维护的 agent skills 集合，私有仓库（含个人简历信息）。

## 包含

| skill | 用途 |
| --- | --- |
| [typst-resume](typst-resume/SKILL.md) | 中文单页技术简历的 Typst 排版：照片右置、无页码、首行缩进、技能图标行；个人信息写在 `assets/profile.yaml` |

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
