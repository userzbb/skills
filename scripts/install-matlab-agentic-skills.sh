#!/usr/bin/env bash
# Install MathWorks MATLAB / Simulink Agentic Toolkit skills for communications engineering.
# Upstream: matlab/matlab-agentic-toolkit and matlab/simulink-agentic-toolkit (third-party, not vendored here).
# This script only installs skills globally into ~/.agents/skills (universal agent).
# It does not install MATLAB MCP Server, MATLAB toolboxes, or configure Magpie/MCP.
# Magpie Library takeover is manual in the Magpie app.

set -euo pipefail

DRY_RUN=0
INSTALL_ALL=0
MATK_REPO="${MATK_REPO:-matlab/matlab-agentic-toolkit}"
SATK_REPO="${SATK_REPO:-matlab/simulink-agentic-toolkit}"
SKILLS_CLI_VERSION="${SKILLS_CLI_VERSION:-latest}"
SKILLS_AGENT="${SKILLS_AGENT:-universal}"

# Communications engineering selected groups: MATK 66 + SATK 44 = 110 skills.
COMMS_MATK=(
  matlab-create-live-script
  matlab-debug-code
  matlab-install-products
  matlab-list-products
  matlab-read-documentation
  matlab-review-code
  matlab-analyze-spectrum
  matlab-analyze-time-frequency-content
  matlab-configure-scope-object
  matlab-design-adaptive-filter
  matlab-design-digital-filter
  matlab-design-dsphdl-ddc
  matlab-evaluate-acoustic-metrics
  matlab-extract-signal-features
  matlab-play-record-audio
  matlab-prepare-signal-data
  matlab-process-streaming-audio
  matlab-write-audio-plugin
  matlab-add-awgn
  matlab-design-ofdm-system
  matlab-detect-capture-usrp
  matlab-generate-5g-waveform
  matlab-generate-ble-waveform
  matlab-generate-gnss-waveform
  matlab-generate-wlan-waveform
  matlab-receive-gnss-signal
  matlab-set-up-usrp-radio
  matlab-simulate-6g-system
  matlab-simulate-bluetooth-network
  matlab-simulate-wireless-network
  matlab-transmit-capture-usrp
  matlab-design-radar-waveform
  matlab-design-radar
  matlab-design-scenario
  matlab-import-tracking-data
  matlab-simulate-radar-detections
  matlab-troubleshoot-ti-mmwave-radar-setup
  matlab-analyze-ams-waveform
  matlab-analyze-antenna-structures
  matlab-analyze-em
  matlab-analyze-pcb-pdn
  matlab-assemble-pcb-layout
  matlab-design-antenna
  matlab-design-pcb-coupler
  matlab-design-pcb-filter
  matlab-design-pcb-passive
  matlab-design-pcb-transmission-line
  matlab-export-session-script
  matlab-integrate-antenna
  matlab-integrate-pcb-circuit
  matlab-manage-pcb-material
  matlab-model-ams-systems
  matlab-model-rf
  matlab-model-serdes-systems
  matlab-model-via
  matlab-optimize-pcb-design
  matlab-read-pcb-layout
  matlab-write-pcb-layout
  matlab-extract-battery-features
  matlab-extract-rotating-machinery-features
  matlab-identify-linear-system
  matlab-deploy-ai-model
  matlab-deploy-embedded-code
  matlab-generate-code
  matlab-optimize-gpu-codegen
  matlab-review-fi-object-code
)

COMMS_SATK=(
  generate-mbd-algorithm-specification
  generate-plant-model-specification
  simulink-arrange-model-layout
  simulink-build-model
  simulink-curate-library-knowledge-graph
  simulink-draft-requirements
  simulink-file-toolkit-bug-report
  simulink-manage-project
  simulink-sanitize-model
  simulink-setup-custom-libraries
  simulink-simulate-model
  stateflow-apply-layout
  simulink-configure-c-function-block
  simulink-import-data-into-data-dictionary
  simulink-integrate-python-code
  design-verifier-fix-incompatibility
  design-verifier-resolve-design-errors
  fault-analyzer-inject-fault
  fault-analyzer-manage-safety-analysis
  model-advisor-author-check
  model-advisor-check-model-compliance
  simulink-author-test-inputs
  simulink-collect-metrics
  simulink-explain-missing-coverage
  simulink-test-model
  simulink-author-input-signals
  simulink-check-rapid-accelerator-compatibility
  simulink-create-data-inspector-run
  simulink-run-parallel-simulations
  simulink-design-motor-control
  simulink-estimate-frequency-response
  simulink-linearize-model
  simulink-author-classic-autosar-swc
  simulink-code-inspector-check-compatibility
  simulink-code-inspector-reduce-model
  simulink-code-inspector-trace-inspection-failure
  simulink-configure-code-interfaces
  simulink-configure-model-for-code-generation
  simulink-convert-to-single-precision
  simulink-customize-a2l
  simulink-optimize-embedded-code
  simulink-find-example-model
  simulink-build-streaming-dsp-model
  simulink-model-rf-system
)

usage() {
  cat <<'EOF'
Usage: scripts/install-matlab-agentic-skills.sh [--all] [--dry-run]

Default: install the communications-engineering skill set:
  MATLAB Agentic Toolkit: matlab-core, signal-processing, wireless-communications,
    radar, rf-and-mixed-signal, control-systems, code-generation (66 skills)
  Simulink Agentic Toolkit: model-based-design-core, simulink-modeling,
    verification-validation-and-test, simulink-simulation, control-systems,
    code-generation, simulink-environment-fundamentals, signal-processing,
    rf-and-mixed-signal (44 skills)
  Total: 110 skills.

Skills are installed globally into ~/.agents/skills (universal agent), which
Magpie Library can take over manually. No MCP server or MATLAB toolbox is installed.

Options:
  --all       Install all upstream skills from both repositories (162 + 59 = 221).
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
  LABEL="all upstream skills (MATK 162 + SATK 59)"
else
  SELECT_ARGS=()
  LABEL="communications engineering set (110 skills)"
fi

run_repo() {
  local repo="$1"; shift
  local -a names=("$@")
  local -a cmd=("${SKILLS_CMD[@]}" add "$repo")
  if (( INSTALL_ALL )); then
    cmd+=("${SELECT_ARGS[@]}")
  else
    cmd+=(--skill "${names[@]}")
  fi
  cmd+=(--agent "$SKILLS_AGENT" -g -y --copy --no-telemetry)
  if (( DRY_RUN )); then
    printf '%q ' "${cmd[@]}"
    printf '\n'
  else
    "${cmd[@]}"
  fi
}

echo
echo "==> MathWorks Agentic Skills: $LABEL"
run_repo "$MATK_REPO" "${COMMS_MATK[@]}"
run_repo "$SATK_REPO" "${COMMS_SATK[@]}"

if (( DRY_RUN )); then
  echo "Dry run: no files changed."
else
  echo
  echo "Installed skills into ~/.agents/skills. Open Magpie Library and take over/enable the new skills manually."
fi
