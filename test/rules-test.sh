#!/usr/bin/env bash
# Tests scripts/rules.sh. Usage: bash test/rules-test.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
FAIL=0
bad() { FAIL=1; echo "FAIL: $1"; }
P="$T/my & app"; mkdir "$P"
out="$(bash "$ROOT/scripts/rules.sh" "$P")" || bad "exit code"
[[ "$out" == *"Work only inside $P."* ]] || bad "project path not filled in"
[[ "$out" == *"bash \"$ROOT/scripts/mask.sh\" FILE"* ]] || bad "mask script not filled in"
[[ "$out" != *'<PROJECT_PATH>'* && "$out" != *'<MASK_SCRIPT>'* ]] || bad "placeholder left"
[[ "${out##*$'\n'}" =~ ^RULES-[0-9]+$ ]] || bad "last line is not the receipt"
want=$(grep -c '^- ' "$ROOT/templates/common-rules.md"); got=$(grep -c '^- ' <<< "$out")
[ "$want" = "$got" ] || bad "$got of $want rules printed"
bash "$ROOT/scripts/rules.sh" "$T/missing" > /dev/null 2>&1 && bad "accepts a missing folder"
[ $FAIL -eq 0 ] && echo "OK: rules cases passed"
exit $FAIL
