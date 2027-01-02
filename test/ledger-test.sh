#!/usr/bin/env bash
# Tests scripts/ledger.sh on small made-up audit folders in a temp directory. Usage: bash test/ledger-test.sh
set -u
LEDGER="$(cd "$(dirname "$0")/.." && pwd)/scripts/ledger.sh"
FAIL=0; N=0
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
# has NAME EXPECTED_EXIT TEXT COMMAND...: exit code matches and the output contains TEXT
has() {
  local name="$1" want="$2" text="$3" out code; shift 3
  out=$("$@" 2>&1); code=$?; N=$((N + 1))
  [ $code -eq "$want" ] && [[ "$out" == *"$text"* ]] || { FAIL=1; printf 'FAIL: %s (exit %s, expected %s with "%s")\n%s\n' "$name" $code "$want" "$text" "$out"; }
}
commit_is() { sed -i "s/^Mode:.*/Mode: full · Commit: $1/" "$O/coverage.md"; }

git init -q "$T/app"
git -C "$T/app" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m one
HEAD=$(git -C "$T/app" rev-parse HEAD)
O="$T/app/docs/scour/2026-01-01"; mkdir -p "$O/findings"
printf '### F-03-01: No owner check\n- severity: high\n- root: R-01\n\n### F-03-101: Open list\n- severity: low\n- root: R-02\n' > "$O/findings/03.md"
printf '### R-01: No owner check on notes\n- severity: high\n- members: F-03-01\n- verification: pending\n\n### R-02: User list is open\n- severity: low (medium while R-01 is open)\n- members: F-03-101\n- verification: false positive\n' > "$O/roots.md"
printf '# Coverage ledger\n\nMode: full\n\n## Files\n| a.ts | 03 | x | read |\n\n## Checks\n| C-03-01 | issue | x | F-03-01 |\n' > "$O/coverage.md"

commit_is "$HEAD";        has 'right commit'          0 'OK:' bash "$LEDGER" check "$O"
commit_is "${HEAD:0:10}"; has 'short commit'          0 'OK:' bash "$LEDGER" check "$O"
# one wrong digit, as a copying subagent makes it
last=${HEAD: -1}; [ "$last" = 0 ] && wrong=1 || wrong=0
commit_is "${HEAD%?}$wrong"; has 'mistyped commit'    1 'is not a commit of this repository' bash "$LEDGER" check "$O"
commit_is '<HEAD hash>';  has 'commit never filled'   1 'no commit hash' bash "$LEDGER" check "$O"
mkdir -p "$T/plain"; cp -r "$O/." "$T/plain/"
has 'project without git' 0 'OK:' env GIT_CEILING_DIRECTORIES="$T" bash "$LEDGER" check "$T/plain"

has 'roots: pending'         0 $'R-01\tpending\tNo owner check on notes' bash "$LEDGER" roots "$O"
has 'roots: false positive'  0 $'R-02\tfalse positive\tUser list is open' bash "$LEDGER" roots "$O"
has 'carried: none'          0 'none' bash "$LEDGER" carried "$O"
row() { printf '# Coverage ledger\n\nMode: full · Commit: %s\n\n## Checks\n| check | result | auditor | finding |\n|---|---|---|---|\n%s\n' "$HEAD" "$1" > "$O/coverage.md"; }
row '| C-12-04 | issue | tidy | `/pricing` is a dead link; R-01 |'
has 'carried: note'          0 'C-12-04 | tidy | `/pricing` is a dead link; R-01' bash "$LEDGER" carried "$O"
has 'carried: root text'     0 '### R-01: No owner check on notes' bash "$LEDGER" carried "$O"
has 'check: known root'      0 'OK:' bash "$LEDGER" check "$O"
row '| C-12-04 | issue | tidy | `/pricing` is a dead link; R-01 (compared) |'
has 'carried: compared'      0 'none' bash "$LEDGER" carried "$O"
has 'check: compared'        0 'OK:' bash "$LEDGER" check "$O"
row '| C-12-04 | issue | tidy, gap | old; R-02 (compared); gap: R-01 fix: wrong column |'
has 'carried: new after compared' 0 $'(check, auditor, note)\nC-12-04 | tidy, gap | gap: R-01 fix: wrong column\n\n## Roots they name\n### R-01' bash "$LEDGER" carried "$O"
row '| C-12-04 | issue | tidy | F-03-101, F-99-01; R-01 where: a.ts:2 |'
has 'carried: root of a finding' 0 'F-03-101 [R-02], F-99-01; R-01 where' bash "$LEDGER" carried "$O"
has 'carried: prints that root'  0 '### R-02: User list is open' bash "$LEDGER" carried "$O"
row '| C-12-04 | issue | tidy | R-02 (compared); R-01 where: a.ts:2 (compared) |'
has 'carried: compared twice' 0 'none' bash "$LEDGER" carried "$O"
row '| C-12-04 | issue | tidy | F-03-01 also in b.ts:9 |'
has 'carried: note with only a finding id' 0 'C-12-04 | tidy | F-03-01 [R-01] also in b.ts:9' bash "$LEDGER" carried "$O"
has 'carried: root behind that finding'    0 '### R-01: No owner check on notes' bash "$LEDGER" carried "$O"
row '| C-12-04 | issue | tidy | F-03-01 also in b.ts:9; R-01 where added (compared) |'
has 'carried: finding note compared' 0 'none' bash "$LEDGER" carried "$O"
row '| C-12-04 | issue | 03-A, 03-B | [03-A] F-03-01, R-02; [03-B] F-03-101; third auditor: seen. |'
has 'carried: bare ids are nothing to compare' 0 'none' bash "$LEDGER" carried "$O"
row '| C-12-04 | issue | 03-A, 03-B | [03-A] F-03-01; [b.ts:9] |'
has 'carried: brackets that are no auditor tag' 0 '[b.ts:9]' bash "$LEDGER" carried "$O"
row '| C-12-04 | issue | tidy, gap | R-02 (compared); gap: the export leaks too |'
has 'carried: later note without an id' 0 $'gap: the export leaks too\n\n## Roots they name\n### R-02' bash "$LEDGER" carried "$O"
row '| C-12-04 | no issue | tidy | R-01 is elsewhere |'
has 'carried: only issues'   0 'none' bash "$LEDGER" carried "$O"
row '| C-12-04 | issue | tidy | dead link |'
has 'check: issue without id' 1 'C-12-04 is an issue but names no finding or root' bash "$LEDGER" check "$O"
row '| C-12-04 | issue | tidy | R-09 |'
has 'check: unknown root'    1 'C-12-04 names R-09, which does not exist' bash "$LEDGER" check "$O"
row '| C-12-04 | issue | tidy | F-12-09 |'
has 'check: dropped finding' 1 'C-12-04 names F-12-09, which does not exist' bash "$LEDGER" check "$O"
row '| C-12-04 | issue | tidy | see F-03-01, 101; more |'
has 'check: shortened id'    1 'C-12-04 has a shortened id after F-03-01' bash "$LEDGER" check "$O"
row '| C-12-04 | issue | tidy | F-03-01, 12 rows, line 40 |'
has 'check: number that is no id' 0 'OK:' bash "$LEDGER" check "$O"
row '| C-03-01 | issue | x | F-03-01 |'
cp "$O/roots.md" "$T/roots.bak"
sed -i 's/^- severity: high$/- severity: critical (low while R-09 is open)/' "$O/roots.md"
has 'check: severity names unknown root' 1 'R-01: its severity names R-09, which does not exist' bash "$LEDGER" check "$O"
has 'batches: first word of severity' 0 $'1\topus\tcritical\tR-01' bash "$LEDGER" batches "$O"
sed -i 's/R-09/R-01/' "$O/roots.md"
has 'check: severity names itself' 1 'R-01: its severity names the root itself' bash "$LEDGER" check "$O"
sed -i 's/(low while R-01 is open)$/(low while R-02 is open)/' "$O/roots.md"
has 'check: severity names false positive' 1 'R-01: its severity names R-02, which is a false positive' bash "$LEDGER" check "$O"
sed -i 's/verification: pending/verification: false positive/' "$O/roots.md"
has 'check: dismissed root is left alone' 0 'OK:' bash "$LEDGER" check "$O"
cp "$T/roots.bak" "$O/roots.md"
rm "$O/roots.md"
has 'roots: before the merge' 0 'none' bash "$LEDGER" roots "$O"

[ $FAIL -eq 0 ] && echo "OK: $N ledger cases passed"
exit $FAIL
