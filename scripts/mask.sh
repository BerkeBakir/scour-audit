#!/usr/bin/env bash
# Prints files with line numbers, or filters stdin, with anything that looks like a secret masked
# (first 4 characters + … + last 2). Generic on purpose: it does not rely on known vendor prefixes.
# File names stay readable, so evidence paths can be followed. Personal e-mail addresses keep their
# first 2 characters and the domain; example domains and role accounts (support@, noreply@…) are left alone.
# Usage: mask.sh FILE...   |   some-command | mask.sh   |   mask.sh --check FILE...
# --check prints file:line of every line the mask would change, never the line itself, and writes nothing
# (exit 0: nothing found, 1: found, 2: a file is missing).
set -euo pipefail
command -v perl >/dev/null || { echo "mask.sh: perl not found, nothing printed" >&2; exit 1; }
filter() {
  perl -pe '
    BEGIN { $ext = qr/\.(?:[cm]?[jt]sx?|sql|json|mdx?|py|rb|go|rs|java|kt|swift|dart|php|s?css|html?|ya?ml|toml|txt|sh|ps1|png|jpe?g|webp|svg|ico|gif|pdf|woff2?|csv|vue|svelte|prisma|sol|xml|gradle|tf)(?![A-Za-z0-9])/ }
    sub m4 { my $v = shift; length($v) < 8 ? "***" : substr($v,0,4)."…".substr($v,-2) }
    # name of a secret in any case: must END in the secret word, so max_tokens, token_url, secretName do not count
    BEGIN { $name = qr/(?<![A-Za-z0-9_.-])(?:[\w.-]*[_.-])?(?i:\w*(?:passw(?:or)?d|passwd|passphrase|pwd|secret|token|credentials?)|\w*(?:api|secret|private|access|auth|encryption|signing)[_-]?key|db[_-]?pass)/ }
    # true when an unquoted value is a reference, a type or other code instead of a literal secret
    sub code {
      my ($n, $v, $yaml) = @_;
      return 1 if $yaml && $v =~ /\D[,;]$/;
      return 1 if $v =~ /^\$\{\w+\}[,;)\]}`]*$/;
      $v =~ s/[,;)\]}`]+$//;
      (my $last = $n) =~ s/.*[.-]//;
      return $v =~ /^(?:\$\{\{|\$\(|\$\d$|\$[A-Z_][A-Z0-9_]*$)/
        || $v =~ /^[<>{\[(=!*&|`]/
        || $v =~ /^(?:string|str|number|boolean|bool|null|none|nil|undefined|true|false|any|unknown|never|required|optional|text|varchar)\b(?![-.])/i
        || $v =~ /^\$?\Q$last\E$/i
        || $v =~ /^[A-Za-z_][\w.?]*\(/
        || $v =~ /^(?:this|self|process|import|os|env|req|request|res|response|config|settings|secrets|data|body|user|input|form|args|params|opts|options|props|ctx|session|values?|state)\??\.[A-Za-z_]/
    }
    # password hashes
    s/(\$(?:2[abxy]|argon2[a-z]*|scrypt|[156])\$)[^\s\x27",;]+/$1…/g;
    # user:password@host
    s{(://[^\s:/@]+:)[^\s@/]+(@)}{$1***$2}g;
    # quoted literal given to a secret-looking name
    s/((?:passw(?:or)?d|passwd|pwd|secret|token|api_?key|credential)\w*["\x27]?\s*[:=]\s*)(["\x27`])([^"\x27`\s]{4,})\2/$1.$2.m4($3).$2/gie;
    # NAME=value (.env style) anywhere in a line, so also behind the "file:line:" that grep prints;
    # a value that is only a reference to a variable stays readable
    s/(?<![A-Za-z0-9_])([A-Z_][A-Z0-9_]*(?:KEY|SECRET|TOKEN|PASSWORD|PASS|PWD|DSN|CREDENTIALS?)[A-Z0-9_]*=)(["\x27]?)(?!(?:\$\{\{|\$\{\w+\}(?![^\s"\x27;])|\$[A-Z_][A-Z0-9_]*(?![^\s"\x27;])|(?:process|import\.meta)\.env\b))([^\s"\x27]{4,})/$1.$2.m4($3)/ge;
    # NAME: value (unquoted YAML)
    s/(?<![A-Za-z0-9_])([A-Z_][A-Z0-9_]*(?:KEY|SECRET|TOKEN|PASSWORD|PASS|PWD|DSN|CREDENTIALS?)[A-Z0-9_]*)(:[ \t]+)([^\s"\x27]{4,})/code($1,$3) ? $& : $1.$2.m4($3)/ge;
    # name: value where the value ends the line; a trailing comma or semicolon means code, unless it is a number
    s/($name)(:[ \t]+)([^\s"\x27]{4,})(?=\s*$|\s+#)/code($1,$3,1) ? $& : $1.$2.m4($3)/ge;
    # name=value in any case
    s/($name)(=)([^\s"\x27]{4,})/code($1,$3) ? $& : $1.$2.m4($3)/ge;
    # "user@host / password" in prose
    s{([\w.+-]+@[\w-]+\.[\w.]+[`"\x27]?\s*(?:/|:|,|\|)\s*[`"\x27]?)((?=[^\s`"\x27]*\d)(?=[^\s`"\x27]*[A-Za-z])[^\s`"\x27,;|/]{6,})}{$1.m4($2)}ge;
    # long base64 (contains + or /)
    s{(?<![A-Za-z0-9+/_.-])(?=[A-Za-z0-9+/]*\d)(?=[A-Za-z0-9+/]*[a-z])(?=[A-Za-z0-9+/]*[A-Z])[A-Za-z0-9+/]{32,}={0,2}(?![\w\-./\[\]()]*$ext)}{m4($&)}ge;
    # any long token that mixes letters and digits
    # except a file name (known extension, made of words and numbers) or a dated/numbered lowercase folder name
    s{(?<![A-Za-z0-9_-])(?=[A-Za-z0-9_-]*\d)(?=[A-Za-z0-9_-]*[A-Za-z])[A-Za-z0-9_-]{20,}}{
      my ($t, $rest) = ($&, substr($_, $+[0]));
      my @p = split /[-_]+/, $t;
      my $file = $rest =~ /^(?:\.[A-Za-z]+)?$ext/ && !grep { !/^(?:\d{1,14}|[A-Za-z]*\d{0,4}[A-Za-z]*)$/ } @p;
      my $dir = $rest =~ m{^/} && @p > 2 && !grep { !/^(?:\d{1,4}|[a-z]+\d?)$/ } @p;
      $file || $dir ? $t : m4($t)
    }gex;
    # personal e-mail addresses
    s{(?<![\w.+%\xa6-])([\w.+%-]+)@((?:[A-Za-z0-9-]+\.)+[A-Za-z]{2,})(?![\w])}{
      my ($u, $h) = ($1, $2);
      $h =~ /^\dx\./
        || $h =~ /(?:^|\.)(?:example\.(?:com|org|net)|example|test|invalid|localhost)$/i
        || $u =~ /^(?:git|no-?reply|do-?not-?reply|support|info|hello|contact|admin|security|privacy|legal|abuse|sales|billing|help|team|postmaster|webmaster|user|you|your-?e?mail|name|email)$/i
        ? "$u\@$h" : substr($u, 0, 2) . "…\@$h"
    }gex;
  '
}
if [ "${1:-}" = --check ]; then
  shift
  [ $# -gt 0 ] || { echo "usage: mask.sh --check FILE..." >&2; exit 2; }
  found=0
  for f in "$@"; do
    [ -f "$f" ] && [ -r "$f" ] || { echo "mask.sh: cannot read $f" >&2; exit 2; }
    filter < "$f" | perl -e '
      open my $h, "<", $ARGV[0] or exit 2; my $bad = 0;
      while (defined(my $m = <STDIN>)) { my $o = <$h>; if (!defined $o || $o ne $m) { print "UNMASKED: $ARGV[0]:$.\n"; $bad = 1 } }
      exit $bad' "$f" && code=0 || code=$?
    [ $code -le 1 ] || exit 2
    [ $code -eq 0 ] || found=1
  done
  [ $found -eq 1 ] || echo "OK: nothing unmasked in $# file(s)"
  exit $found
fi
if [ $# -eq 0 ]; then filter; else
  for f in "$@"; do echo "=== $f"; cat -n -- "$f" | filter; done
fi
