#!/usr/bin/env bash
# Install all KiCad analysis skills from aklofas/kicad-happy globally.
# Upstream: aklofas/kicad-happy (third-party, not vendored here).
# This script only installs skills globally into ~/.agents/skills (universal agent).
# It does not install KiCad, Kelvin, or MCP servers, and does not configure Magpie/MCP.

set -euo pipefail

DRY_RUN=0
KICAD_HAPPY_REPO="${KICAD_HAPPY_REPO:-aklofas/kicad-happy}"
SKILLS_CLI_VERSION="${SKILLS_CLI_VERSION:-latest}"
SKILLS_AGENT="${SKILLS_AGENT:-universal}"

usage() {
  cat <<'EOF'
Usage: scripts/install-kicad-happy-skills.sh [--dry-run]

Installs every skill from the third-party upstream repository
aklofas/kicad-happy globally into ~/.agents/skills (universal agent)
using `npx skills add`. No KiCad, Kelvin editor/MCP, or other MCP
server is installed.

Before enabling, review the upstream skill and the skills.sh audit note
(Gen Safe, Socket Critical, Snyk Medium for `kicad`).
See docs/kicad-tools.md for Kelvin editor/MCP and optional PDF import tools.

Options:
  --dry-run   Print the install command without running it.
  -h, --help  Show this help.

Environment:
  SKILLS_CLI_VERSION  Skills CLI version to run (default: latest).
  SKILLS_AGENT        Agent target for npx skills (default: universal).
  KICAD_HAPPY_REPO    Upstream repository (default: aklofas/kicad-happy).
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

cmd=(npx --yes "skills@${SKILLS_CLI_VERSION}" add "$KICAD_HAPPY_REPO" --skill '*' --agent "$SKILLS_AGENT" -g -y --no-telemetry)

echo
echo "==> ${KICAD_HAPPY_REPO} (all skills)"

if (( DRY_RUN )); then
  printf '%q ' "${cmd[@]}"
  printf '\n'
  echo "Dry run: no files changed."
  exit 0
fi

"${cmd[@]}"

echo
echo "Installed skills into ~/.agents/skills. Open Magpie Library and take over/enable the new skills manually."
echo "Verify with: npx skills list -g"
