#!/usr/bin/env bash
# Tests scripts/mask.sh with made-up values. Usage: bash test/mask-test.sh
set -u
MASK="$(cd "$(dirname "$0")/.." && pwd)/scripts/mask.sh"
IN=(); WANT=()
# is INPUT EXPECTED: the masked line must be exactly EXPECTED
is() { IN+=("$1"); WANT+=("$2"); }
same() { is "$1" "$1"; }

# NAME=value at the start of a line
is 'DB_PASSWORD=correcthorse'                   'DB_PASSWORD=corr…se'
is 'export DB_PASSWORD="correcthorse"'          'export DB_PASSWORD="corr…se"'
is '+DB_PASSWORD=correcthorse'                  '+DB_PASSWORD=corr…se'
is 'DB_PASSWORD=short'                          'DB_PASSWORD=***'

# behind the prefixes that grep, git grep and rg print
is 'a/.env:3:DB_PASSWORD=correcthorse'          'a/.env:3:DB_PASSWORD=corr…se'
is 'a/.env:3:DB_PASSWORD=short'                 'a/.env:3:DB_PASSWORD=***'
is 'a/.env:DB_PASSWORD=correcthorse'            'a/.env:DB_PASSWORD=corr…se'
is 'a/.env-3-DB_PASSWORD=correcthorse'          'a/.env-3-DB_PASSWORD=corr…se'
is '3:DB_PASSWORD=correcthorse'                 '3:DB_PASSWORD=corr…se'
is 'a/.env:3:1:DB_PASSWORD=correcthorse'        'a/.env:3:1:DB_PASSWORD=corr…se'
is 'HEAD~1:a/.env:3:DB_PASSWORD=correcthorse'   'HEAD~1:a/.env:3:DB_PASSWORD=corr…se'
is 'E:\my app\.env:3:DB_PASSWORD=correcthorse'  'E:\my app\.env:3:DB_PASSWORD=corr…se'
is "a/.env:3:export DB_PASSWORD='correcthorse'" "a/.env:3:export DB_PASSWORD='corr…se'"

# in the middle of a line
is '# DB_PASSWORD=correcthorse'                 '# DB_PASSWORD=corr…se'
is 'a/c.yml:7:      - DB_PASSWORD=correcthorse' 'a/c.yml:7:      - DB_PASSWORD=corr…se'
is 'run: A_TOKEN=correcthorse B_KEY=batterystaple x' 'run: A_TOKEN=corr…se B_KEY=batt…le x'

# a reference is not a secret and must stay readable
same 'a/ci.yml:9: run: A_TOKEN=${{ secrets.A_TOKEN }} deploy'
same 'a/run.sh:9:A_TOKEN=$A_TOKEN ./deploy'
same 'a/run.sh:9:A_TOKEN=${A_TOKEN} ./deploy'
same 'a/x.js:9:const API_KEY=process.env.API_KEY;'
# but a literal that only starts like one is
is 'a/.env:3:DB_PASSWORD=$ecrethorse'           'a/.env:3:DB_PASSWORD=$ecr…se'
is 'a/.env:3:DB_PASSWORD=$HORSEcorrect'         'a/.env:3:DB_PASSWORD=$HOR…ct'
is 'a/.env:3:DB_PASSWORD=${A}correcthorse'      'a/.env:3:DB_PASSWORD=${A}…se'
is 'a/run.sh:3:A_TOKEN=${A_TOKEN:-correcthorse}' 'a/run.sh:3:A_TOKEN=${A_…e}'

# prefixes and ordinary lines stay readable
same 'a/.env:3:APP_NAME=correcthorse'
same 'src/lib/auth.ts:42:  if (!user) return null'

# rules that already worked behind a prefix
is 'a/x.ts:3:const password = "correcthorse"'   'a/x.ts:3:const password = "corr…se"'
is 'a/x.ts:3:postgres://app:correcthorse@db/x'  'a/x.ts:3:postgres://app:***@db/x'
is 'a/x.md:3:jane.doe@mail.org'                 'a/x.md:3:ja…@mail.org'

# One call for all lines: the script works line by line.
mapfile -t GOT < <(printf '%s\n' "${IN[@]}" | bash "$MASK")
FAIL=0
[ ${#GOT[@]} -eq ${#IN[@]} ] || { FAIL=1; echo "FAIL: ${#IN[@]} lines in, ${#GOT[@]} lines out"; }
for i in "${!IN[@]}"; do
  [ "${GOT[$i]-}" = "${WANT[$i]}" ] || { FAIL=1; printf 'FAIL: %s\n  expected: %s\n  got:      %s\n' "${IN[$i]}" "${WANT[$i]}" "${GOT[$i]-}"; }
done
[ $FAIL -eq 0 ] && echo "OK: ${#IN[@]} mask cases passed"
exit $FAIL
