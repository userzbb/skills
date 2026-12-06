#!/usr/bin/env bash
# 生成一份新的 Typst 简历工作目录
# 用法: new-resume.sh <目标目录> [姓名覆盖]
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "usage: $0 <target-dir> [name-override]" >&2
  exit 1
fi

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/assets"
DEST="$1"
NAME="${2:-}"

mkdir -p "$DEST/icons"
cp "$SRC/template.typ" "$DEST/template.typ"
cp "$SRC"/icons/*.svg "$DEST/icons/"
cp "$SRC/resume-example.typ" "$DEST/resume.typ"

python3 - "$DEST/resume.typ" "$SRC/profile.yaml" "$NAME" <<'PY'
import sys
import yaml

resume_path, profile_path, override = sys.argv[1], sys.argv[2], sys.argv[3]
p = yaml.safe_load(open(profile_path))
name = override or p.get("name", "你的姓名")

s = open(resume_path).read()
# 只替换已知的示例值，其余内容保持原样
repl = {
    "= 张忠波": "= " + name,
    "13355215411": p.get("phone", ""),
    "zizimiku@outlook.com": p.get("email", ""),
    "github.com/userzbb": p.get("github", ""),
    "男 · 2004.11 · 湖北武汉": "{} · {} · {}".format(
        p.get("gender", ""), p.get("birth", ""), p.get("hometown", "")
    ).strip(" ·"),
}
for old, new in repl.items():
    if new:
        s = s.replace(old, new)
# 没有照片就不启用照片模式
s = s.replace('default: "profile.jpg"', 'default: ""')
open(resume_path, "w").write(s)
print("profile:", p.get("name"), p.get("school"), p.get("major"))
PY

# 复制照片（如果存在）
PHOTO="$(python3 -c "import yaml,sys;print(yaml.safe_load(open('$SRC/profile.yaml')).get('photo') or '')")"
# 照片路径优先按 assets 目录解析，其次按当前目录
if [[ -n "$PHOTO" && ! -f "$PHOTO" && -f "$SRC/$PHOTO" ]]; then
  PHOTO="$SRC/$PHOTO"
fi
if [[ -n "$PHOTO" && -f "$PHOTO" ]]; then
  cp "$PHOTO" "$DEST/profile.jpg"
  python3 - "$DEST/resume.typ" <<'PY'
import sys
path = sys.argv[1]
s = open(path).read().replace('default: ""', 'default: "profile.jpg"', 1)
open(path, 'w').write(s)
PY
  echo "photo: $PHOTO -> $DEST/profile.jpg"
fi

echo "created: $DEST"
echo "next: cd $DEST && typst compile resume.typ resume.pdf"
