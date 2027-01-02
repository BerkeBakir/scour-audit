Write the report in the language the user is speaking; keep field names in English.
"Checks covered" = checks with any result except `blocked` and `empty`, out of all checks in `coverage.md`, for example `513 / 541 (28 blocked)`; `ledger.sh check` prints the counts.

# Scour Audit Report: <PROJECT> - <DATE>

Mode: <full|quick> · Duration: <min> · Files audited: <n> · Checks covered: <n>

## 1. Executive summary
A severity distribution table (root causes per critical/high/medium/low/info; state the raw finding count once, below the table) and the 10 most important root causes (id, title, impact, one sentence each). Choose them in this order: the first word of `severity`; then a root without brackets or whose brackets name a lower severity only for later, before one that is held back today; then `confirmed` before `likely`; then the root that appears in more chains. If something stops the whole app from installing, building or starting, say so here in one sentence with its root id, and that the severities are rated as if it were fixed. If a severity has brackets, explain them once in plain words: "critical (info while R-73 is open)" means that it does no harm today only because something is unfinished or broken, and becomes critical the moment that is fixed.

## 2. Attack chains
For each chain: its name, the findings it uses, a step-by-step scenario, the outcome, and the cheapest fix that breaks the chain.

## 3. Findings (one block per root cause)
The root-cause blocks from `roots.md`, ordered by severity: critical and high in full; medium with evidence, scenario and fix; low and info as one table (id, where, problem, fix). List the member finding ids in each block; the raw findings stay in `findings/`. Add the `verifier_note` where the verdict is `likely` or where it limits the claim.

## 4. Coverage summary
Number of files read, searched only and blocked, number of checks per result, conditional modules opened, and that the files were checked for unmasked secrets.

## 5. Not covered
File or source, reason, and the blind spot it leaves.

## Appendix A. False positives
Id, title, why it was dismissed (the root's `verifier_note`).

## Appendix B. Unavailable tools
gitleaks / npm audit / pip-audit / live database access: was it available, and if not, what was done instead.
