#!/usr/bin/env bash
# Step 3 (Way 1): Run a live order lookup and a live Model Armor jailbreak test.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=/dev/null
source "${HOME}/cymbal_env.sh"

export UV_PROJECT_ENVIRONMENT="${HOME}/.venvs/cymbal-refund-agent"
(cd "${REPO_ROOT}" && uv run python scripts/test_agent.py)

echo "View traces in Cloud Console:"
echo "  https://console.cloud.google.com/agent-platform/runtimes?project=${PROJECT_ID}"
echo "View your agent in Agent Registry:"
echo "  https://console.cloud.google.com/agent-platform/agent-registry/agents?project=${PROJECT_ID}"
