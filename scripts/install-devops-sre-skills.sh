#!/usr/bin/env bash
# Install the DevOps/SRE skill set globally with the Skills CLI.
# This script does NOT copy or clone third-party skills into this repository.
# The CLI auto-detects Claude Code and symlinks each skill from
# ~/.agents/skills into ~/.claude/skills.

set -euo pipefail

DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: scripts/install-devops-sre-skills.sh [--dry-run]

Installs the DevOps/SRE skill set globally (~/.agents/skills) and links
Claude Code (~/.claude/skills) using `npx skills add <owner/repo@skill> -g -y`.

Options:
  --dry-run   Print the install commands without running them.
  -h, --help  Show this help.

Environment:
  SKILLS_CLI_VERSION  Skills CLI version to run (default: latest).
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
  echo "npx not found. Install Node.js 18+ first." >&2
  exit 1
fi

SKILLS_CLI_VERSION="${SKILLS_CLI_VERSION:-latest}"
SKILLS_CMD=(npx --yes "skills@${SKILLS_CLI_VERSION}")

WSHOBSON_SKILLS=(
  # CI/CD and GitOps
  deployment-pipeline-design
  gitlab-ci-patterns
  gitops-workflow
  # Kubernetes and delivery
  helm-chart-scaffolding
  k8s-manifest-generator
  secrets-management
  # Database changes
  database-migration
  # Observability and SRE
  prometheus-configuration
  grafana-dashboards
  slo-implementation
  distributed-tracing
  on-call-handoff-patterns
  postmortem-writing
)

ANTHROPIC_SKILLS=(
  runbook
)

GRAFANA_SKILLS=(
  promql
  dashboarding
  loki
  opentelemetry
  alerting-irm
  oncall-irm
)

install_skill() {
  local package="$1"
  local skill="$2"

  echo
  echo "==> ${package}@${skill}"

  if (( DRY_RUN )); then
    printf 'npx --yes skills@%s add %q -g -y\n' \
      "$SKILLS_CLI_VERSION" "${package}@${skill}"
    return 0
  fi

  "${SKILLS_CMD[@]}" add "${package}@${skill}" -g -y
}

failed=0

for skill in "${WSHOBSON_SKILLS[@]}"; do
  install_skill wshobson/agents "$skill" || failed=$((failed + 1))
done

for skill in "${ANTHROPIC_SKILLS[@]}"; do
  install_skill anthropics/knowledge-work-plugins "$skill" || failed=$((failed + 1))
done

for skill in "${GRAFANA_SKILLS[@]}"; do
  install_skill grafana/skills "$skill" || failed=$((failed + 1))
done

total=$(( ${#WSHOBSON_SKILLS[@]} + ${#ANTHROPIC_SKILLS[@]} + ${#GRAFANA_SKILLS[@]} ))

echo
if (( failed > 0 )); then
  echo "Failed to install ${failed}/${total} skills." >&2
  exit 1
fi

if (( DRY_RUN )); then
  echo "Dry run: ${total} skills would be installed globally."
else
  echo "Installed ${total} skills globally. Verify with: npx skills list -g"
fi
