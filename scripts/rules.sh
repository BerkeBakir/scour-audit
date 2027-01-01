#!/usr/bin/env bash
# Prints templates/common-rules.md, filled in for one project, then a receipt line. Writes nothing.
# Every subagent runs this first and starts its reply with the receipt, so nobody has to copy or shorten the rules.
# Usage: bash rules.sh PROJECT_PATH
set -euo pipefail
[ $# -eq 1 ] && [ -d "$1" ] || { echo "usage: bash rules.sh PROJECT_PATH (an existing folder)" >&2; exit 2; }
HERE="$(cd "$(dirname "$0")" && pwd)"
text="$(tr -d '\r' < "$HERE/../templates/common-rules.md")"
sum="$(printf '%s' "$text" | cksum)"
text="${text//<PROJECT_PATH>/"$1"}"
text="${text//<MASK_SCRIPT>/"$HERE/mask.sh"}"
printf '%s\n\nRULES-%s\n' "$text" "${sum%% *}"
