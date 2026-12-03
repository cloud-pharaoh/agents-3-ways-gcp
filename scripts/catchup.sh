#!/usr/bin/env bash
# Catch-up helper for live workshops (runs Way 1 setup in one command).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ ! -f "${HOME}/cymbal_env.sh" ]]; then
  "${SCRIPT_DIR}/bootstrap.sh"
fi

"${SCRIPT_DIR}/1_deploy_tool.sh"
"${SCRIPT_DIR}/2_deploy_agent.sh"
