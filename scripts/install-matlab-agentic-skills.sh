#!/usr/bin/env bash
# Install the MathWorks Simulink Agentic Toolkit skills used on this machine.
# Upstream: matlab/simulink-agentic-toolkit (third-party, not vendored here).
# This script only installs skills with the Skills CLI. It does not install
# MATLAB MCP Server, MATLAB toolboxes, MATLAB Agentic Toolkit skills, or MCP
# configuration; see docs/matlab-agentic-skills.md for those steps.

set -euo pipefail

DRY_RUN=0
INSTALL_ALL=0
SATK_REPO="${SATK_REPO:-matlab/simulink-agentic-toolkit}"
SKILLS_CLI_VERSION="${SKILLS_CLI_VERSION:-latest}"

# Skills currently installed from the model-based-design-core,
# simulink-simulation, simulink-environment-fundamentals and
# signal-processing groups.
LOCAL_SKILLS=(
  generate-mbd-algorithm-specification
  generate-plant-model-specification
  simulink-arrange-model-layout
  simulink-author-input-signals
  simulink-build-model
  simulink-build-streaming-dsp-model
  simulink-check-rapid-accelerator-compatibility
  simulink-create-data-inspector-run
  simulink-curate-library-knowledge-graph
  simulink-draft-requirements
  simulink-file-toolkit-bug-report
  simulink-find-example-model
  simulink-manage-project
  simulink-run-parallel-simulations
  simulink-sanitize-model
  simulink-setup-custom-libraries
  simulink-simulate-model
  stateflow-apply-layout
)

usage() {
  cat <<'EOF'
Usage: scripts/install-matlab-agentic-skills.sh [--all] [--dry-run]

Installs MathWorks Simulink Agentic Toolkit skills globally with the
Skills CLI. By default it installs the 18 skills currently used on this
machine from matlab/simulink-agentic-toolkit.

This script only installs skills. It does not install the MATLAB MCP Server,
MATLAB toolboxes, MATLAB Agentic Toolkit's 162 skills, or MCP configuration.
For the complete MATLAB/Simulink toolkits and MCP server, use the official
Agentic Toolkit Installer as described in docs/matlab-agentic-skills.md.

Options:
  --all       Install all 59 skills from matlab/simulink-agentic-toolkit.
  --dry-run   Print the install command without running it.
  -h, --help  Show this help.

Environment:
  SKILLS_CLI_VERSION  Skills CLI version to run (default: latest).
  SATK_REPO           Upstream Simulink Agentic Toolkit repo
                      (default: matlab/simulink-agentic-toolkit).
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
  CMD=("${SKILLS_CMD[@]}" add "${SATK_REPO}" --all -g -y)
else
  CMD=("${SKILLS_CMD[@]}" add "${SATK_REPO}" --skill "${LOCAL_SKILLS[@]}" -g -y)
fi

echo
echo "==> ${SATK_REPO} ($( (( INSTALL_ALL )) && echo "all 59 skills" || echo "18 locally selected skills" ))"

if (( DRY_RUN )); then
  printf '%q ' "${CMD[@]}"
  printf '\n'
  if (( INSTALL_ALL )); then
    echo "Dry run: all skills from ${SATK_REPO} would be installed globally."
  else
    echo "Dry run: the 18 locally selected skills from ${SATK_REPO} would be installed globally."
  fi
  exit 0
fi

"${CMD[@]}"

echo
echo "Installed Simulink Agentic Toolkit skills globally. Verify with: npx skills list -g"
echo "For MATLAB MCP Server, MATLAB toolboxes and Magpie MCP setup, see docs/matlab-agentic-skills.md."
