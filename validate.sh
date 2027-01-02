#!/usr/bin/env bash
# Scour structure validator.
# Usage:
#   bash validate.sh               check the whole skill structure
#   bash validate.sh areas 1 10    check only area files numbered 1-10
set -u

ROOT="$(cd "$(dirname "$0")" && pwd)"
FAIL=0
missing() { echo "MISSING: $1"; FAIL=1; }

# Checks every area/module file given as an argument in a single awk pass.
# (One process per check made this take minutes on Windows.)
# CR characters are stripped, so headings match regardless of line endings.
check_files() {
  local out
  out=$(awk '
    function miss(m) { print "MISSING: " m }
    function begin(  i, p) {
      name = FILENAME; sub(/.*\//, "", name)
      isarea = (FILENAME ~ /areas\/[^\/]*$/)
      split("", seen); split("", fm); split("", ids); count = 0; ph = 0; dup = ""
      if (isarea) { nn = substr(name, 1, 2); n = nn + 0; prefix = "C-" nn "-"; min = 10 }
      else { mod = name; sub(/\.md$/, "", mod); prefix = pre[mod]; min = 6 }
    }
    function flag(k, on) { if (fm[k] != (on ? "true" : "false")) miss(name ": " k " must be " (on ? "true" : "false")) }
    function finish(  i, want) {
      if (name == "") return
      for (i = 1; i <= nh; i++) if (!(H[i] in seen)) miss(name ": heading \"" H[i] "\" not found")
      if (ph) miss(name ": unfilled placeholder \"(2-3 sentences\" still in file")
      if (count < min) miss(name ": " count " check lines with prefix " prefix ", at least " min " required")
      if (dup != "") miss(name ": duplicate check ID " dup)
      if (fm["model"] !~ /^(opus|sonnet|haiku)$/) miss(name ": model must be opus, sonnet or haiku (found \"" fm["model"] "\")")
      if (!isarea) {
        if (fm["module"] != mod) miss(name ": frontmatter \"module: " mod "\" not found")
        if (fm["trigger"] == "") miss(name ": frontmatter \"trigger\" missing")
        return
      }
      if (fm["area"] != n "") miss(name ": frontmatter \"area: " n "\" not found")
      if (fm["title"] == "") miss(name ": frontmatter \"title\" missing")
      want = (n == 3 || n == 8 || n == 15) ? "opus" : ""
      if (want != "" && fm["model"] != want) miss(name ": model must be " want)
      if (fm["model"] == "haiku") miss(name ": haiku is for counting and listing only, not for auditing")
      flag("double_check", n == 1 || n == 3 || n == 4 || n == 8)
      flag("quick_mode", n == 1 || n == 3 || n == 4 || n == 7 || n == 8)
    }
    BEGIN {
      nh = split("## Purpose|## Where to look|## Checks|## Suspicious patterns|## Live checks|## Not a finding", H, "|")
      pre["web3"] = "C-W3-"; pre["mobile"] = "C-MB-"; pre["voice-bot"] = "C-VB-"; pre["automation-scraping"] = "C-AS-"
    }
    FNR == 1 { finish(); begin() }
    { gsub(/\r/, "") }
    /^## / { seen[$0] = 1 }
    /\(2(-|–)3 sentences/ { ph = 1 }
    /^[a-z_]+: ./ { k = $0; sub(/:.*/, "", k); if (!(k in fm)) { v = $0; sub(/^[a-z_]+: /, "", v); fm[k] = v } }
    index($0, "- [ ] " prefix) == 1 && substr($0, 7 + length(prefix), 3) ~ /^[0-9][0-9] $/ {
      count++; id = substr($0, 7, length(prefix) + 2); if (ids[id]++ && dup == "") dup = id
    }
    END { finish() }
  ' "$@")
  [ -z "$out" ] || { echo "$out"; FAIL=1; }
}

# Area files FIRST..LAST: areas/NN-*.md
check_areas() {
  local n nn f files=()
  for ((n = $1; n <= $2; n++)); do
    printf -v nn "%02d" "$n"
    f=("$ROOT"/areas/"$nn"-*.md)
    if [ -s "${f[0]}" ]; then files+=("${f[0]}"); else missing "area $nn: no file areas/$nn-*.md (or it is empty)"; fi
  done
  [ ${#files[@]} -eq 0 ] || check_files "${files[@]}"
}

check_modules() {
  local m files=()
  for m in web3 mobile voice-bot automation-scraping; do
    if [ -s "$ROOT/modules/$m.md" ]; then files+=("$ROOT/modules/$m.md"); else missing "module $m.md: file not found or empty"; fi
  done
  [ ${#files[@]} -eq 0 ] || check_files "${files[@]}"
}

# Prints a file without CR characters.
body() { tr -d '\r' < "$1"; }

# Templates, hidden corners and SKILL.md
check_support_files() {
  local t p
  for t in common-rules auditor-task verifier-task finding report coverage; do
    [ -s "$ROOT/templates/$t.md" ] || missing "templates/$t.md: file not found or empty"
  done
  for t in mask ledger rules; do
    if [ -s "$ROOT/scripts/$t.sh" ]; then
      bash -n "$ROOT/scripts/$t.sh" 2>/dev/null || missing "scripts/$t.sh: syntax error"
    else
      missing "scripts/$t.sh: file not found or empty"
    fi
  done
  for t in auditor-task verifier-task; do
    grep -qF '<COMMON_RULES>' "$ROOT/templates/$t.md" 2>/dev/null || missing "templates/$t.md: <COMMON_RULES> not found"
  done
  for t in auditor-task verifier-task; do
    grep -qF '<FINDING_TEMPLATE>' "$ROOT/templates/$t.md" 2>/dev/null || missing "templates/$t.md: <FINDING_TEMPLATE> not found"
  done
  # SKILL.md and both task templates send the reader to this section
  grep -q '^### Conditional severity' "$ROOT/templates/finding.md" 2>/dev/null || missing "templates/finding.md: section 'Conditional severity' not found"
  grep -q '^## Verdicts' "$ROOT/templates/finding.md" 2>/dev/null || missing "templates/finding.md: section 'Verdicts' not found"
  for t in '<MASK_SCRIPT>' '<PROJECT_PATH>'; do
    grep -qF "$t" "$ROOT/templates/common-rules.md" 2>/dev/null || missing "templates/common-rules.md: $t not found"
  done
  [ -s "$ROOT/hidden-corners.md" ] || missing "hidden-corners.md: file not found or empty"
  if [ -s "$ROOT/SKILL.md" ]; then
    body "$ROOT/SKILL.md" | grep -qE "^name: scour$" || missing "SKILL.md: frontmatter 'name: scour' not found"
    body "$ROOT/SKILL.md" | grep -qE "^description: .+" || missing "SKILL.md: frontmatter 'description' missing"
    for p in 1 2 3 4 5 6 7; do
      grep -qF "Phase $p" "$ROOT/SKILL.md" || missing "SKILL.md: 'Phase $p' not found"
    done
  else
    missing "SKILL.md: file not found or empty"
  fi
}

# The bundle table and the unbundled areas must cover every area exactly once.
check_bundles() {
  local solo out
  solo=$(cd "$ROOT/areas" && grep -lE "^(double_check|quick_mode): true" [0-9][0-9]-*.md | cut -c1-2 | tr '\n' ' ')
  out=$(body "$ROOT/SKILL.md" | awk -F'|' -v solo="$solo" '
    /^ *\| [a-z]+ \| [0-9 ]+ \| (opus|sonnet|haiku) \|/ { k = split($3, a, " "); for (i = 1; i <= k; i++) c[a[i]]++ }
    END {
      k = split(solo, a, " "); for (i = 1; i <= k; i++) s[a[i]] = 1
      for (n = 1; n <= 30; n++) {
        nn = sprintf("%02d", n); want = (nn in s) ? 0 : 1
        if (c[nn] + 0 != want) printf "MISSING: SKILL.md: area %s appears in %d bundles, expected %d\n", nn, c[nn], want
      }
    }')
  [ -z "$out" ] || { echo "$out"; FAIL=1; }
}

# The fable model is never allowed in skill files.
check_fable() {
  local hit
  hit=$(grep -rlE "^model: +fable" --exclude-dir=.git --exclude-dir=.superpowers "$ROOT" 2>/dev/null)
  [ -z "$hit" ] || missing "model 'fable' is not allowed, found in: $hit"
}

if [ "${1:-}" = "areas" ]; then
  FIRST="${2:-1}"; LAST="${3:-30}"
  case "$FIRST" in ''|*[!0-9]*) echo "usage: bash validate.sh areas FIRST LAST"; exit 2;; esac
  case "$LAST" in ''|*[!0-9]*) echo "usage: bash validate.sh areas FIRST LAST"; exit 2;; esac
  FIRST=$((10#$FIRST)); LAST=$((10#$LAST))
  if [ "$FIRST" -lt 1 ] || [ "$LAST" -gt 30 ] || [ "$FIRST" -gt "$LAST" ]; then
    echo "usage: bash validate.sh areas FIRST LAST (1-30, FIRST <= LAST)"; exit 2
  fi
  check_areas "$FIRST" "$LAST"
  check_fable
  [ $FAIL -eq 0 ] && echo "OK: areas $FIRST-$LAST complete"
  exit $FAIL
fi

check_areas 1 30
check_modules
check_support_files
check_bundles
check_fable

[ $FAIL -eq 0 ] && echo "OK: structure complete"
exit $FAIL
