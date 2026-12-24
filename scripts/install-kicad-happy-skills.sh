#!/usr/bin/env bash
# Install the KiCad analysis skill set globally with the Skills CLI.
# Upstream: aklofas/kicad-happy (third-party, not vendored here).
# This script only installs skills; it does not install KiCad, Kelvin, or MCP servers.

set -euo pipefail

DRY_RUN=0
INSTALL_ALL=0
KICAD_HAPPY_REPO="${KICAD_HAPPY_REPO:-aklofas/kicad-happy}"
SKILLS_CLI_VERSION="${SKILLS_CLI_VERSION:-latest}"
SKILLS_AGENT="${SKILLS_AGENT:-universal}"

# Curated set: analysis plus datasheet/SPICE/EMC/BOM/JLCPCB helpers.
DEFAULT_SKILLS=(
  kicad
  spice
  emc
  datasheets
  bom
  jlcpcb
)

usage() {
  cat <<'EOF'
Usage: scripts/install-kicad-happy-skills.sh [--all] [--dry-run]

Installs KiCad analysis skills from the third-party upstream repository
aklofas/kicad-happy globally into ~/.agents/skills (universal agent) using
`npx skills add`.

Default set (6 skills): kicad, spice, emc, datasheets, bom, jlcpcb.
  kicad       parse schematics/PCB/Gerbers and read PDF schematics as reference
  spice       SPICE testbenches for detected subcircuits
  emc         EMC pre-compliance rule checks
  datasheets  extract structured specs from datasheet PDFs
  bom         BOM analysis, sourcing, pricing, order files
  jlcpcb      JLCPCB fabrication and assembly workflow

This script does not install KiCad, the Kelvin editor/MCP, or any other MCP
server. It also does not vendor upstream skills into this repository.

Options:
  --all       Install all upstream skills (kicad, spice, emc, datasheets, bom,
              digikey, mouser, lcsc, element14, jlcpcb, pcbway).
  --dry-run   Print the install command without running it.
  -h, --help  Show this help.

Environment:
  SKILLS_CLI_VERSION  Skills CLI version to run (default: latest).
  SKILLS_AGENT        Agent target for npx skills (default: universal).
  KICAD_HAPPY_REPO    Upstream repository (default: aklofas/kicad-happy).

Before enabling, review the upstream skill (scripts/spec) and the skills.sh
audit note (Gen Safe, Socket Critical, Snyk Medium for `kicad`).
See docs/kicad-tools.md for Kelvin editor/MCP and optional PDF import tools.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --all) INSTALL_ALL=1 ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

if ! command -v npx >/dev/null 2>&1; then
  echo "npx not found. Install Node.js 22.20.0+ first." >&2
  exit 1
fi

SKILLS_CMD=(npx --yes "skills@${SKILLS_CLI_VERSION}")

if (( INSTALL_ALL )); then
  SELECT_ARGS=(--skill '*')
  LABEL="all upstream skills (11)"
else
  SELECT_ARGS=(--skill "${DEFAULT_SKILLS[@]}")
  LABEL="curated set (${#DEFAULT_SKILLS[@]} skills)"
fi

cmd=("${SKILLS_CMD[@]}" add "$KICAD_HAPPY_REPO" "${SELECT_ARGS[@]}" --agent "$SKILLS_AGENT" -g -y --no-telemetry)

echo
echo "==> ${KICAD_HAPPY_REPO}: ${LABEL}"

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
