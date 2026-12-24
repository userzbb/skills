#!/usr/bin/env bash
# Install all MathWorks MATLAB / Simulink Agentic Toolkit skills globally.
# Upstream: matlab/matlab-agentic-toolkit and matlab/simulink-agentic-toolkit (third-party, not vendored here).
# This script only installs skills globally into ~/.agents/skills (universal agent).
# It does not install the MATLAB MCP Server, MATLAB toolboxes, or configure Magpie/MCP.

set -euo pipefail

DRY_RUN=0
MATK_REPO="${MATK_REPO:-matlab/matlab-agentic-toolkit}"
SATK_REPO="${SATK_REPO:-matlab/simulink-agentic-toolkit}"
SKILLS_CLI_VERSION="${SKILLS_CLI_VERSION:-latest}"
SKILLS_AGENT="${SKILLS_AGENT:-universal}"

usage() {
  cat <<'EOF'
Usage: scripts/install-matlab-agentic-skills.sh [--dry-run]

Installs every skill from both MathWorks upstream repositories
(matlab/matlab-agentic-toolkit and matlab/simulink-agentic-toolkit)
globally into ~/.agents/skills (universal agent) using `npx skills add`.
No MCP server or MATLAB toolbox is installed.

Options:
  --dry-run   Print the install commands without running them.
  -h, --help  Show this help.

Environment:
  SKILLS_CLI_VERSION  Skills CLI version to run (default: latest).
  SKILLS_AGENT        Agent target for npx skills (default: universal).
  MATK_REPO           Upstream MATLAB Agentic Toolkit repo.
  SATK_REPO           Upstream Simulink Agentic Toolkit repo.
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

run_repo() {
  local repo="$1"
  local -a cmd=(npx --yes "skills@${SKILLS_CLI_VERSION}" add "$repo" --skill '*' --agent "$SKILLS_AGENT" -g -y --no-telemetry)
  echo "==> ${repo} (all skills)"
  if (( DRY_RUN )); then
    printf '%q ' "${cmd[@]}"
    printf '\n'
  else
    "${cmd[@]}"
  fi
}

echo
run_repo "$MATK_REPO"
echo
run_repo "$SATK_REPO"

if (( DRY_RUN )); then
  echo "Dry run: no files changed."
else
  echo
  echo "Installed skills into ~/.agents/skills. Open Magpie Library and take over/enable the new skills manually."
fi
