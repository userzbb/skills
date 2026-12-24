#!/usr/bin/env bash
# Install mixelpixx/KiCAD-MCP-Server (KiCad 9/10 MCP server) and register it in Magpie.
# Upstream: mixelpixx/KiCAD-MCP-Server (third-party, MIT, not vendored here).
# Prerequisites: KiCad 9/10 (with Python + pcbnew), Node.js 18+, npm, git.
# This script does not install KiCad or Node.js. It does not import PDF schematics.

set -euo pipefail

DRY_RUN=0
HOME_DIR="${HOME:-${USERPROFILE:-$PWD}}"
INSTALL_DIR="${INSTALL_DIR:-$HOME_DIR/KiCAD-MCP-Server}"
MCP_NAME="${MCP_NAME:-kicad}"
REPO="${KICAD_MCP_REPO:-https://github.com/mixelpixx/KiCAD-MCP-Server.git}"

usage() {
  cat <<'EOF'
Usage: scripts/install-kicad-mcp-server.sh [--dry-run]

Clones the stable branch of mixelpixx/KiCAD-MCP-Server into INSTALL_DIR,
runs `npm install`, `npm run build`, installs requirements.txt into KiCad's
Python, and registers the server in Magpie as MCP_NAME (default: kicad):

  node <INSTALL_DIR>/dist/index.js  (env KICAD_PYTHON=<KiCad python>)

Options:
  --dry-run   Print the steps without running them.
  -h, --help  Show this help.

Environment:
  INSTALL_DIR   Target folder (default: ~/KiCAD-MCP-Server).
  KICAD_PYTHON  KiCad's python (default: auto-detect in Program Files/KiCad/*).
  MCP_NAME      Magpie MCP server name (default: kicad).
  KICAD_MCP_REPO  Upstream git URL.

PDF schematic import is a separate tool (lucatib/kicad-mcp, uvx qbtapp-kicad-mcp).
See docs/kicad-tools.md.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

find_kicad_python() {
  local c
  if [[ -n "${KICAD_PYTHON:-}" ]]; then printf '%s\n' "$KICAD_PYTHON"; return 0; fi
  for c in \
    "/c/Program Files/KiCad"/*/bin/python.exe \
    "/d/Program Files/KiCad"/*/bin/python.exe \
    "/f/Program Files/KiCad"/*/bin/python.exe \
    "$HOME_DIR/AppData/Local/Programs/KiCad"/*/bin/python.exe; do
    [[ -x "$c" ]] || continue
    if "$c" -c "import pcbnew" >/dev/null 2>&1; then printf '%s\n' "$c"; return 0; fi
  done
  return 1
}

winpath() {
  if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1" 2>/dev/null || printf '%s\n' "$1"; else printf '%s\n' "$1"; fi
}

for tool in git node npm; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "$tool not found." >&2
    exit 1
  fi
done

KPY="$(find_kicad_python || true)"
if [[ -z "$KPY" ]]; then
  echo "KiCad Python with pcbnew not found. Set KICAD_PYTHON to <KiCad>/bin/python(.exe)." >&2
  exit 1
fi

POST_INSTALL=$([[ -d "$INSTALL_DIR"/.git ]] && echo update || echo clone)
INDEX="$(winpath "$INSTALL_DIR/dist/index.js")"
KPY_WIN="$(winpath "$KPY")"

if (( DRY_RUN )); then
  echo "[dry-run] git clone --depth 1 --branch stable $REPO $INSTALL_DIR  (or git pull if present)"
  echo "[dry-run] (cd $INSTALL_DIR && npm install --no-audit --no-fund && npm run build)"
  echo "[dry-run] \"$KPY\" -m pip install -r $INSTALL_DIR/requirements.txt"
  echo "[dry-run] magpie library mcp add $MCP_NAME node \"$INDEX\" env=KICAD_PYTHON=\"$KPY_WIN\" env=LOG_LEVEL=error env=PYTHONUTF8=0 --local"
  echo "[dry-run] magpie library sync"
  exit 0
fi

if [[ -d "$INSTALL_DIR/.git" ]]; then
  git -C "$INSTALL_DIR" pull --ff-only
else
  git clone --depth 1 --branch stable "$REPO" "$INSTALL_DIR"
fi

( cd "$INSTALL_DIR" && npm install --no-audit --no-fund && npm run build )
"$KPY" -m pip install -r "$INSTALL_DIR/requirements.txt"

if command -v magpie >/dev/null 2>&1; then
  # PYTHONUTF8=0: localised kicad-cli output (e.g. Chinese Windows GBK) fails to decode when the parent env sets PYTHONUTF8=1.
  magpie library mcp add "$MCP_NAME" node "$INDEX" env=KICAD_PYTHON="$KPY_WIN" env=LOG_LEVEL=error env=PYTHONUTF8=0 --local
  magpie library sync
else
  echo "magpie not found. Add this MCP server to your client manually:"
  printf '{"mcpServers":{"%s":{"command":"node","args":["%s"],"env":{"KICAD_PYTHON":"%s","LOG_LEVEL":"error","PYTHONUTF8":"0"}}}}\n' "$MCP_NAME" "$INDEX" "$KPY_WIN"
fi

echo "Installed $MCP_NAME from $INSTALL_DIR. Restart your agent/Magpie session to load the kicad__* tools."
