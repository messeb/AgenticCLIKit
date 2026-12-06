#!/usr/bin/env bash
# Installs the exact CLI versions named in a versions file, so CI installs what
# the repository pins rather than whatever is latest at install time.
#
# The file is the JSON shape Scripts/cli-latest-versions.sh prints, e.g.
#   {"claude": "2.1.337", "codex": "0.174.0", ...}
# Either .github/cli-versions.json (the pins) or a freshly resolved file works.
#
# Requires npm and uv on PATH. Antigravity (`agy`) is not in the file and is
# not installed here.
#
# Usage: Scripts/install-cli-versions.sh <versions.json>
set -euo pipefail

FILE="${1:-}"
if [[ -z "$FILE" || ! -f "$FILE" ]]; then
    echo "error: expected a versions file, got '${FILE}'" >&2
    exit 1
fi

version_of() {
    python3 -c 'import json, sys; print(json.load(open(sys.argv[1])).get(sys.argv[2], ""))' "$FILE" "$1"
}

# Read every version before installing anything: a missing entry must fail the
# whole run, and an empty version would otherwise install whatever is latest.
CLAUDE="$(version_of claude)"
CODEX="$(version_of codex)"
COPILOT="$(version_of copilot)"
GROK="$(version_of grok)"
VIBE="$(version_of vibe)"
for pair in "claude:$CLAUDE" "codex:$CODEX" "copilot:$COPILOT" "grok:$GROK" "vibe:$VIBE"; do
    if [[ -z "${pair#*:}" ]]; then
        echo "error: no version recorded for '${pair%%:*}' in ${FILE}" >&2
        exit 1
    fi
done

npm install -g \
    "@anthropic-ai/claude-code@$CLAUDE" \
    "@openai/codex@$CODEX" \
    "@github/copilot@$COPILOT" \
    "@xai-official/grok@$GROK"

uv tool install "mistral-vibe==$VIBE"
