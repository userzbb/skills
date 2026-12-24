#!/usr/bin/env bash
# Download the AMD Ross MCP Server Bundle for one release and register its four
# MCP servers (chipscope, pdm, vivado-mcp-server, xsdb) with Magpie.
#
# Upstream release: https://github.com/Xilinx/ross-ai-assistant/releases
# The bundle archive itself is served by AMD's OMS (same download as the AMD
# download form). This script fetches it with the AMD token that `xsetup -b
# AuthTokenGen` writes to ~/.Xilinx/wi_authentication_key, using the OMS
# downloader that ships with the ross-setup skill.
#
# This script does NOT install Vivado, Vitis or PDM, and does not install the
# Ross skills (use install-ross-skills.sh for those).

set -euo pipefail
HOME="${HOME:-${USERPROFILE:-}}"
if [[ -z "$HOME" ]]; then
  echo "HOME is not set" >&2
  exit 1
fi

VERSION="${ROSS_VERSION:-2026.12.1}"
INSTALL_ROOT="${ROSS_MCP_DIR:-$HOME/.local/share/ross-mcp-bundle}"
AGENTS="${ROSS_MCP_AGENTS:-claude,codex,copilot,omp,opencode,pi,zed}"
BUNDLE_FILE="${ROSS_BUNDLE_FILE:-}"
OMS_DOWNLOAD="${OMS_DOWNLOAD:-$HOME/.agents/skills/ross-setup/scripts/oms_download.py}"
VIVADO_ROOT="${VIVADO_ROOT:-}"
VITIS_ROOT="${VITIS_ROOT:-}"
PDM_BAT="${PDM_BAT:-}"

DRY_RUN=0
NO_DOWNLOAD=0
NO_MCP=0
NO_EXTRACT=0

usage() {
  cat <<'EOF'
Usage: scripts/install-ross-mcp-bundle.sh [options]

Downloads ross-mcp-bundle-<version>.tar.gz from AMD and extracts it, then
registers these MCP servers with Magpie from the extracted bundle:
  chipscope, pdm, vivado-mcp-server, xsdb

Options:
  --dry-run      Print what would happen, run nothing.
  --no-download  Require an already available archive (ROSS_BUNDLE_FILE or
                 <install-root>/ross-mcp-bundle-<version>.tar.gz).
  --no-extract   Do not extract (archive already extracted).
  --no-mcp       Only download/extract; do not touch Magpie.
  -h, --help     Show this help.

Environment:
  ROSS_VERSION     Ross release (default: 2026.12.1).
  ROSS_MCP_DIR     Extraction root (default: ~/.local/share/ross-mcp-bundle).
  ROSS_BUNDLE_FILE Local .tar.gz to use instead of downloading.
  ROSS_MCP_AGENTS  Magpie agent list (default: all seven agents).
  OMS_DOWNLOAD     Path to ross-setup's oms_download.py (default:
                   ~/.agents/skills/ross-setup/scripts/oms_download.py).
  VIVADO_ROOT      Vivado install root; sets VIVADO_PATH and ChipScope's
                   CHIPSCOPE_MCP_CS_SERVER if provided.
  VITIS_ROOT       Vitis install root (contains bin/xsdb); sets --xsdb-path.
  PDM_BAT          PDM launcher (pdm.bat / pdm); sets --pdm-bin.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --no-download) NO_DOWNLOAD=1 ;;
    --no-extract) NO_EXTRACT=1 ;;
    --no-mcp) NO_MCP=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

run() {
  if (( DRY_RUN )); then
    printf '+ %q' "$1"; shift
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

# Mixed path (C:/...) for Windows executables when running under Git Bash/MSYS.
to_win() {
  if command -v cygpath >/dev/null 2>&1; then
    cygpath -m "$1"
  else
    # /c/foo -> C:/foo when cygpath is unavailable (e.g. plain MSYS shells)
    printf '%s' "$1" | sed -E 's#^/([A-Za-z])/#\U\1:/#'
  fi
}

case "$(uname -s)" in
  Linux*)  PLATFORM=linux-amd64 ;;
  Darwin*) echo "This bundle ships Windows and Linux binaries only." >&2; exit 1 ;;
  MINGW*|MSYS*|CYGWIN*|Windows_NT) PLATFORM=windows-amd64 ;;
  *) echo "Unsupported platform: $(uname -s)" >&2; exit 1 ;;
esac

BUNDLE_NAME="ross-mcp-bundle-${VERSION}.tar.gz"
ARCHIVE="$INSTALL_ROOT/$BUNDLE_NAME"
if [[ -n "$BUNDLE_FILE" ]]; then
  ARCHIVE="$BUNDLE_FILE"
fi
SRC_DIR="$INSTALL_ROOT"

# 1. Download (unless told not to, or the archive is already there).
if (( NO_DOWNLOAD )); then
  [[ -f "$ARCHIVE" ]] || { echo "Archive not found: $ARCHIVE" >&2; exit 1; }
elif [[ -f "$ARCHIVE" ]]; then
  echo "==> Using existing archive: $ARCHIVE"
else
  if [[ ! -f "$OMS_DOWNLOAD" ]]; then
    cat >&2 <<EOF
AMD OMS downloader not found: $OMS_DOWNLOAD
Run scripts/install-ross-skills.sh first (it provides ross-setup), or either:
  - download the bundle from https://www.amd.com/en/support/downloads/ross-agentic-ai.html
    and pass ROSS_BUNDLE_FILE=/path/to/$BUNDLE_NAME
  - generate an AMD token with: xsetup -b AuthTokenGen
EOF
    exit 1
  fi
  if (( DRY_RUN )); then
    run python3 "$OMS_DOWNLOAD" --version "$VERSION" --out "$INSTALL_ROOT" "$BUNDLE_NAME"
  else
    mkdir -p "$INSTALL_ROOT"
    python3 "$OMS_DOWNLOAD" --version "$VERSION" --out "$INSTALL_ROOT" "$BUNDLE_NAME"
    ARCHIVE="$INSTALL_ROOT/$BUNDLE_NAME"
  fi
fi

# 2. Extract.
if (( ! NO_EXTRACT )); then
  run mkdir -p "$INSTALL_ROOT"
  run tar -xzf "$ARCHIVE" -C "$INSTALL_ROOT"
fi

# 3. Verify binaries.
case "$PLATFORM" in
  windows-amd64)
    CHIPSCOPE_BIN="$SRC_DIR/chipscope/windows-amd64/chipscope-mcp.exe"
    PDM_BIN="$SRC_DIR/pdm/windows-amd64/pdm-mcp.exe"
    VIVADO_BIN="$SRC_DIR/vivado/windows-amd64/vivado-mcp-server-oms-windows-amd64-${VERSION}.exe"
    XSDB_BIN="$SRC_DIR/xsdb/windows-amd64/xsdb-mcp-server.exe"
    ;;
  linux-amd64)
    CHIPSCOPE_BIN="$SRC_DIR/chipscope/linux-amd64/chipscope-mcp"
    PDM_BIN="$SRC_DIR/pdm/linux-amd64/pdm-mcp"
    VIVADO_BIN="$SRC_DIR/vivado/linux-amd64/vivado-mcp-server-oms-linux-amd64-${VERSION}"
    XSDB_BIN="$SRC_DIR/xsdb/linux-amd64/xsdb-mcp-server"
    ;;
esac
if (( ! DRY_RUN )); then
  for f in "$CHIPSCOPE_BIN" "$PDM_BIN" "$VIVADO_BIN" "$XSDB_BIN"; do
    [[ -x "$f" || -f "$f" ]] || { echo "Missing bundle binary: $f" >&2; exit 1; }
  done
fi

# 4. Register with Magpie from the extracted bundle.
if (( NO_MCP )); then
  echo "==> Skipping Magpie registration (--no-mcp)."
  exit 0
fi
if ! command -v magpie >/dev/null 2>&1; then
  echo "magpie not found; binaries are in $SRC_DIR. Skipping MCP registration." >&2
  exit 0
fi

CHIPSCOPE_WIN="$(to_win "$CHIPSCOPE_BIN")"
PDM_WIN="$(to_win "$PDM_BIN")"
VIVADO_WIN="$(to_win "$VIVADO_BIN")"
XSDB_WIN="$(to_win "$XSDB_BIN")"

PWD_ARGS=()
if [[ -n "$PDM_BAT" ]]; then
  PWD_ARGS=(--pdm-bin "$(to_win "$PDM_BAT")")
fi
XSD_ARGS=()
if [[ -n "$VITIS_ROOT" ]]; then
  XSD_ARGS=(--xsdb-path "$(to_win "$VITIS_ROOT")")
fi
CS_ENV=(env=CHIPSCOPE_MCP_OUTPUT_DIR="$(to_win "$HOME/chipscope-mcp-out")")
VIV_ENV=()
if [[ -n "$VIVADO_ROOT" ]]; then
  if [[ "$PLATFORM" == windows-amd64 ]]; then
    CS_SERVER="$(to_win "$VIVADO_ROOT/bin/cs_server.bat")"
    VIVADO_PATH="$(to_win "$VIVADO_ROOT/bin/vivado.bat")"
  else
    CS_SERVER="$(to_win "$VIVADO_ROOT/bin/cs_server")"
    VIVADO_PATH="$(to_win "$VIVADO_ROOT/bin/vivado")"
  fi
  CS_ENV+=(env=CHIPSCOPE_MCP_CS_SERVER="$CS_SERVER")
  VIV_ENV=(env=VIVADO_PATH="$VIVADO_PATH")
fi

if (( DRY_RUN )); then
  echo "==> Would register with Magpie (agents: $AGENTS):"
  printf '  chipscope        %s start\n' "$CHIPSCOPE_WIN"
  printf '  pdm              %s %s\n' "$PDM_WIN" "${PWD_ARGS[*]:-}"
  printf '  vivado-mcp-server %s --stdio\n' "$VIVADO_WIN"
  printf '  xsdb             %s %s\n' "$XSDB_WIN" "${XSD_ARGS[*]:-}"
  exit 0
fi

echo
echo "==> Registering Magpie MCP servers from $SRC_DIR"

magpie library mcp rm chipscope >/dev/null 2>&1 || true
magpie library mcp add chipscope agents="$AGENTS" "${CS_ENV[@]}" -- \
  "$CHIPSCOPE_WIN" start

magpie library mcp rm pdm >/dev/null 2>&1 || true
magpie library mcp add pdm agents="$AGENTS" -- \
  "$PDM_WIN" "${PWD_ARGS[@]}"

magpie library mcp rm vivado-mcp-server >/dev/null 2>&1 || true
magpie library mcp add vivado-mcp-server agents="$AGENTS" "${VIV_ENV[@]}" -- \
  "$VIVADO_WIN" --stdio

magpie library mcp rm xsdb >/dev/null 2>&1 || true
magpie library mcp add xsdb agents="$AGENTS" -- \
  "$XSDB_WIN" "${XSD_ARGS[@]}"

echo
echo "==> Syncing Magpie"
magpie library sync

echo
echo "Done. Verify with:"
echo "  magpie library | sed -n '/MCP servers/,/Skills/p'"
