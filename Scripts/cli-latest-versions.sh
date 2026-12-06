#!/usr/bin/env bash
# Prints the latest published version of each CLI the adapters drive, as JSON:
#
#   {"claude": "2.1.337", "codex": "0.174.0", ...}
#
# npm CLIs are read from the registry, the Python CLI from PyPI. Antigravity
# (`agy`) has no public package registry and is intentionally absent.
#
# Usage: Scripts/cli-latest-versions.sh
set -euo pipefail

npm_latest() {
    npm view "$1" version
}

pypi_latest() {
    curl -fsSL "https://pypi.org/pypi/$1/json" | python3 -c \
        'import json, sys; print(json.load(sys.stdin)["info"]["version"])'
}

CLAUDE="$(npm_latest @anthropic-ai/claude-code)"
CODEX="$(npm_latest @openai/codex)"
COPILOT="$(npm_latest @github/copilot)"
GROK="$(npm_latest @xai-official/grok)"
VIBE="$(pypi_latest mistral-vibe)"

python3 - "$CLAUDE" "$CODEX" "$COPILOT" "$GROK" "$VIBE" <<'PY'
import json, sys
claude, codex, copilot, grok, vibe = sys.argv[1:6]
print(json.dumps({
    "claude": claude,
    "codex": codex,
    "copilot": copilot,
    "grok": grok,
    "vibe": vibe,
}, indent=2, sort_keys=True))
PY
