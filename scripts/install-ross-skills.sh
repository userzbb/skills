#!/usr/bin/env bash
# Install the AMD Ross hardware skill set globally with the Skills CLI.
# Upstream: Xilinx/ross-ai-assistant (third-party, not vendored here).
# This script only installs skills; it does not install AMD tools or MCP servers.
# For the MCP servers, run scripts/install-ross-mcp-bundle.sh (Ross MCP Server Bundle).

set -euo pipefail

DRY_RUN=0
ROSS_REPO="${ROSS_REPO:-Xilinx/ross-ai-assistant}"

usage() {
  cat <<'EOF'
Usage: scripts/install-ross-skills.sh [--dry-run]

Installs all skills from the AMD Ross upstream repository
(Xilinx/ross-ai-assistant) globally using `npx skills add`.

This script does not install Vivado, Vitis, PDM, or MCP servers. It also
does not vendor upstream skills into this repository.

Options:
  --dry-run   Print the install command without running it.
  -h, --help  Show this help.

Environment:
  SKILLS_CLI_VERSION  Skills CLI version to run (default: latest).
  ROSS_REPO           Upstream repository (default: Xilinx/ross-ai-assistant).
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

if ! command -v npx >/dev/null 2>&1; then
  echo "npx not found. Install Node.js 22.20.0+ first." >&2
  exit 1
fi

SKILLS_CLI_VERSION="${SKILLS_CLI_VERSION:-latest}"
SKILLS_CMD=(npx --yes "skills@${SKILLS_CLI_VERSION}")

echo
echo "==> ${ROSS_REPO} (all Ross skills)"

if (( DRY_RUN )); then
  printf 'npx --yes skills@%s add %q --all -g -y\n' \
    "$SKILLS_CLI_VERSION" "$ROSS_REPO"
  echo "Dry run: all skills from ${ROSS_REPO} would be installed globally."
  exit 0
fi

"${SKILLS_CMD[@]}" add "${ROSS_REPO}" --all -g -y

echo
echo "Installed Ross skills globally. Verify with: npx skills list -g"
echo "If the amd-ross-ai-assistant plugin is already installed in your client,"
echo "remove one installation so each skill is loaded only once."
