#!/usr/bin/env bash
# Bookkeeping for one audit folder. Reads OUT and prints; never writes a file.
#   ledger.sh check OUT             count ids and statuses, list every inconsistency (exit 1 if there is one)
#   ledger.sh roots OUT             id, verification and title of every root, one per line ("none" before the merge)
#   ledger.sh carried OUT           every "issue" check with a note to compare, whether it cites a root or only a finding, then the roots behind them;
#                                   a finding id is followed by its root in square brackets; left out: the part of a note up to its
#                                   last "(compared)", and a note that holds nothing but ids
#   ledger.sh batches OUT           verification batches for all roots that are still "pending"
#   ledger.sh show OUT R-01 R-02…   those roots plus the full text of their member findings
set -euo pipefail
command -v perl >/dev/null || { echo "ledger.sh: perl not found" >&2; exit 2; }
usage() { echo "usage: ledger.sh check|roots|carried|batches OUT  |  ledger.sh show OUT R-ID..." >&2; exit 2; }
[ $# -ge 2 ] || usage
case "$1" in check|roots|carried|batches) [ $# -eq 2 ] || usage;; show) [ $# -ge 3 ] || usage;; *) usage;; esac
[ -d "$2/findings" ] || { echo "ledger.sh: $2/findings not found" >&2; exit 2; }
exec perl - "$@" <<'PERL'
use strict; use warnings;
my ($cmd, $out, @want) = @ARGV;
my @SEV = qw(critical high medium low info);
my $FID = qr/F-[A-Z0-9]+-\d+/; my $RID = qr/R-\d+/;
my (@problems, %F, @forder, %R, @rorder);
sub slurp { my $p = shift; open my $h, '<', $p or return ''; local $/; my $t = <$h> // ''; $t =~ s/\r//g; $t }
# value of a single-line field; '' when absent
sub field { my ($b, $k) = @_; $b =~ /^- \Q$k\E:[ \t]*(.*)$/m ? $1 : '' }
sub sev { my $s = lc field(shift, 'severity'); $s =~ /^\W*(critical|high|medium|low|info)\b/ ? $1 : '' }
sub verdict { my $s = lc field(shift, 'verification'); $s =~ /^\W*(pending|confirmed|likely|false positive)\b/ ? $1 : '' }
# splits a file into "### ID…" blocks; a new "## " heading ends the last block
sub blocks { my ($t, $re) = @_; my @b;
  for my $p (split /^(?=#{1,3} )/m, $t) { push @b, [$1, $p] if $p =~ /^### ($re)\b/ } @b }

opendir my $d, "$out/findings" or die "ledger.sh: $out/findings: $!\n";
for my $f (sort grep { /\.md$/ } readdir $d) {
  for (blocks(slurp("$out/findings/$f"), $FID)) {
    my ($id, $b) = @$_;
    if ($F{$id}) { push @problems, "finding $id is defined twice"; next }
    $F{$id} = $b; push @forder, $id;
  }
}
for (blocks(slurp("$out/roots.md"), $RID)) {
  my ($id, $b) = @$_;
  if ($R{$id}) { push @problems, "root $id is defined twice"; next }
  $R{$id} = $b; push @rorder, $id;
}
sub members { field($R{$_[0]}, 'members') =~ /$FID/g }

if ($cmd eq 'show') {
  for my $r (@want) {
    die "ledger.sh: no root $r in $out/roots.md\n" unless $R{$r};
    print $R{$r}, "\n#### Members of $r\n\n";
    for my $m (members($r)) { print defined $F{$m} ? "$F{$m}\n" : "$m: NOT FOUND in findings/\n\n" }
  }
  exit 0;
}

if ($cmd eq 'roots') {
  for my $r (@rorder) { my ($t) = $R{$r} =~ /^### $r:?[ \t]*(.*)$/m; print join("\t", $r, verdict($R{$r}) || '?', $t), "\n" }
  print "none\n" unless @rorder;
  exit 0;
}

# rows of one coverage table, split into trimmed cells (header and ruler left out)
sub rows { my ($want) = @_; my ($sec, @r) = ('');
  for (split /\n/, slurp("$out/coverage.md")) {
    if (/^## (\w+)/) { $sec = $1; next }
    next unless $sec eq $want && /^\|/;
    my @c = map { s/^\s+|\s+$//g; $_ } split /\|/, $_, -1; shift @c; pop @c;
    push @r, \@c unless @c < 2 || $c[0] =~ /^(file|check)$/ || $c[0] =~ /^:?-+:?$/;
  } @r }

if ($cmd eq 'carried') {
  my (%use, $n, %of);
  for my $r (@rorder) { $of{$_} //= $r for members($r) }
  for my $c (rows('Checks')) {
    next unless $c->[1] =~ /^issue\b/;
    my $all = join ' | ', @$c[3 .. $#$c];
    (my $note = $all) =~ s/^.*\(compared\)[\s;,.|]*//;
    # ids, auditor tags and "third auditor: seen" alone say nothing that could be missing from a root
    (my $text = $note) =~ s/\b(?:$FID|$RID)\b|third auditor: (?:not )?seen//g;
    $text =~ s/\[([\w-]+)\]/$c->[2] =~ m{(?<![\w-])\Q$1\E(?![\w-])} ? '' : $1/ge;
    next unless $text =~ /\w/;
    my $cite = sub { my $t = shift; $t =~ s/\b($FID)\b/$of{$1} ? "$1 [$of{$1}]" : $1/ge; $t };    # a note may cite a finding instead of its root
    $note = $cite->($note);
    my @r = $note =~ /\b($RID)\b/g;
    @r = $cite->($all) =~ /\b($RID)\b/g unless @r;    # a later note without an id belongs to the roots named before it
    print "## Checks with a note to compare (check, auditor, note)\n" unless $n++;
    print "$c->[0] | $c->[2] | $note\n"; $use{$_}++ for @r;
  }
  print "none\n" unless $n;
  print "\n## Roots they name\n" if $n;
  for my $r (grep { $use{$_} } @rorder) { (my $b = $R{$r}) =~ s/\s+\z//; print "$b\n\n" }
  exit 0;
}

if ($cmd eq 'batches') {
  my %rule = (critical => ['opus', 1], high => ['opus', 3], medium => ['sonnet', 5], low => ['sonnet', 20], info => ['sonnet', 20]);
  my %q; my $bad = 0;
  for my $r (@rorder) {
    my $v = verdict($R{$r}); next if $v && $v ne 'pending';
    my $s = sev($R{$r});
    if (!$s) { print "BAD $r: unreadable severity\n"; $bad = 1; next }
    push @{ $q{ $s eq 'info' ? 'low' : $s } }, $r;    # low and info share batches
  }
  my $n = 0;
  for my $s (qw(critical high medium low)) {
    my ($model, $size) = @{ $rule{$s} }; my @l = @{ $q{$s} || [] };
    while (my @b = splice @l, 0, $size) { printf "%d\t%s\t%s\t%s\n", ++$n, $model, $s eq 'low' ? 'low/info' : $s, join ' ', @b }
  }
  print "no pending roots\n" unless $n || $bad;
  exit $bad;
}

# check
my (%in, %sc, %vc, $maxr); $maxr = 0;
for my $r (@rorder) {
  my ($s, $v, @m) = (sev($R{$r}), verdict($R{$r}), members($r));
  push @problems, "$r: unreadable severity" unless $s;
  push @problems, "$r: unreadable verification" unless $v;
  push @problems, "$r: no members" unless @m;
  for my $c (field($R{$r}, 'severity') =~ /\b($RID)\b/g) {    # the obstacle named in a conditional severity
    push @problems, "$r: its severity names the root itself" if $c eq $r;
    push @problems, "$r: its severity names $c, which does not exist" unless $R{$c};
    push @problems, "$r: its severity names $c, which is a false positive" if $v ne 'false positive' && $R{$c} && verdict($R{$c}) eq 'false positive';
  }
  for my $m (@m) { push @{ $in{$m} }, $r; push @problems, "$r: member $m does not exist in findings/" unless $F{$m} }
  $vc{ $v || '?' }++; $sc{ $s || '?' }++ unless $v eq 'false positive';
  (my $n = $r) =~ s/^R-0*(?=\d)//; $maxr = $n if $n > $maxr;
}
for my $f (@forder) {
  push @problems, "$f: unreadable severity" unless sev($F{$f});
  next unless @rorder;                                  # merge has not run yet
  my @r = @{ $in{$f} || [] };
  push @problems, "$f: in " . (@r ? "several roots (@r)" : "no root") if @r != 1;
  my ($p) = field($F{$f}, 'root') =~ /($RID)/;
  push @problems, "$f: its root field says " . ($p // 'nothing') . ", roots.md says $r[0]" if @r == 1 && ($p // '') ne $r[0];
}
printf "findings: %d   roots: %d   next root number: %d\n", scalar @forder, scalar @rorder, $maxr + 1;
print "severity (without false positives): ", join(', ', map { "$_ " . ($sc{$_} || 0) } @SEV), "\n" if @rorder;
print "verdicts: ", join(', ', map { "$_ $vc{$_}" } sort keys %vc), "\n" if @rorder;

my $cov = slurp("$out/coverage.md");
# the commit is copied by hand, so ask git whether it exists (skipped when the project is not a git repository)
sub git_ok { system('git -C "$OUT" ' . shift() . ' >/dev/null 2>&1') == 0 }
$ENV{OUT} = $out;
if (git_ok('rev-parse --verify HEAD')) {
  my ($c) = $cov =~ /\bCommit:\W*([0-9a-f]{7,40})\b/;
  if (!$c) { push @problems, 'coverage: no commit hash on the "Mode:" line' }
  elsif (!git_ok("cat-file -e $c^{commit}")) { push @problems, "coverage: $c is not a commit of this repository" }
}
my (%fs, %cr, %seen);
for (rows('Files')) {
  my @c = @$_;
  my ($s) = ($c[-1] // '') =~ /^(read|searched|unread|blocked)\b/;
  push @problems, "coverage: file $c[0]: unknown status \"$c[-1]\"" unless $s;
  push @problems, "coverage: file $c[0] is listed twice" if $seen{"f $c[0]"}++;
  $fs{ $s // '?' }++;
}
for (rows('Checks')) {
  my @c = @$_;
  my ($s) = $c[1] =~ m{^(issue|no issue|n/a|blocked|listed|empty)(?![\w])};
  push @problems, "coverage: $c[0]: unknown result \"$c[1]\"" unless $s;
  push @problems, "coverage: $c[0] is listed twice" if $seen{"c $c[0]"}++;
  $cr{ $s // '?' }++;
  my $note = join ' ', @c[2 .. $#c];
  my @f = $note =~ /\b($FID)\b/g; my @r = $note =~ /\b($RID)\b/g;
  # "F-03-01, 07": the second id cannot be looked up
  push @problems, "coverage: $c[0] has a shortened id after $1, write it in full" if $note =~ /\b($FID|$RID)(?: \[$RID\])?,\s*\d{2,}\s*(?:[,.;|)]|$)/;
  push @problems, "coverage: $c[0] is an issue but names no finding or root" if ($s // '') eq 'issue' && !@f && !@r;
  push @problems, "coverage: $c[0] names $_, which does not exist" for grep { !$F{$_} } @f;
  push @problems, "coverage: $c[0] names $_, which does not exist" for grep { @rorder && !$R{$_} } @r;
}
print "files: ",  join(', ', map { "$_ $fs{$_}" } sort keys %fs) || 'none', "\n";
print "checks: ", join(', ', map { "$_ $cr{$_}" } sort keys %cr) || 'none', "\n";
print "PROBLEM: $_\n" for @problems;
print @problems ? scalar(@problems) . " problem(s)\n" : "OK: ids and ledger are consistent\n";
exit(@problems ? 1 : 0);
PERL
