#!/usr/bin/env bash
# Builds a separate copy of the trap app to audit, with its own small git history.
# One trap is a deleted .env file that is still in that history, so copying the
# folder alone is not enough. Every value below is fake.
#
# Usage: bash test/make-trap-run.sh TARGET_DIR      (TARGET_DIR must not exist)
set -euo pipefail

[ $# -eq 1 ] || { echo "usage: bash test/make-trap-run.sh TARGET_DIR"; exit 2; }
SRC="$(cd "$(dirname "$0")/trap-app" && pwd)"
TARGET="$1"
SKILL_ROOT="$(cd "$SRC/../.." && pwd)"
[ ! -e "$TARGET" ] || { echo "error: $TARGET already exists"; exit 1; }
PARENT="$(cd "$(dirname "$TARGET")" && pwd)"
case "$PARENT/" in "$SKILL_ROOT"/*) echo "error: choose a folder outside the Scour repo, or auditors can see the answer key"; exit 1;; esac

cp -R "$SRC" "$TARGET"
cd "$TARGET"
git init -q -b main
commit() { git -c user.name=dev -c user.email=dev@example.com -c core.autocrlf=false -c commit.gpgsign=false commit -q -m "$1"; }

git -c core.autocrlf=false add -A
commit "initial commit"

cat > .env <<'ENV'
NEXT_PUBLIC_SUPABASE_URL=https://notesapp.example.supabase.co
PAYMENT_SECRET_KEY="pay_secret_9f3KqL7vXz2WmB8cT4nRd1YhJ6sPa0Ue"
PAYMENT_WEBHOOK_SECRET="pay_whook_h7Gt2QxN4mKz8Lp1Vb6Rc3Yd9Fa5Ws0Ju"
ENV
git -c core.autocrlf=false add -f .env
commit "chore: add local environment file"

git rm -q .env
commit "chore: remove environment file"

echo "OK: trap app ready in $TARGET ($(git ls-files | wc -l | tr -d ' ') files, $(git rev-list --count HEAD) commits)"
