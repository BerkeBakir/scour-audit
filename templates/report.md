Write the report in the language the user is speaking; keep field names in English.

# Scour Audit Report: <PROJECT> - <DATE>

Mode: <full|quick> · Duration: <min> · Files audited: <n> · Checks covered: <n>

## 1. Executive summary
A severity distribution table (root causes per critical/high/medium/low/info; state the raw finding count once, below the table) and the 10 most important root causes (id, title, impact, one sentence each). If a severity has brackets, explain them once in plain words: "critical (info while R-73 is open)" means that it does no harm today only because something is unfinished or broken, and becomes critical the moment that is fixed.

## 2. Attack chains
For each chain: its name, the findings it uses, a step-by-step scenario, the outcome, and the cheapest fix that breaks the chain.

## 3. Findings (one block per root cause)
The root-cause blocks from `roots.md`, ordered by severity: critical and high in full; medium with evidence, scenario and fix; low and info as one table (id, where, problem, fix). List the member finding ids in each block; the raw findings stay in `findings/`. Add the `verifier_note` where the verdict is `likely` or where it limits the claim.

## 4. Coverage summary
Number of files read, searched only and blocked, number of checks processed, conditional modules opened.

## 5. Not covered
File or source, reason, and the blind spot it leaves.

## Appendix A. False positives
Id, title, why it was dismissed (the root's `verifier_note`).

## Appendix B. Unavailable tools
gitleaks / npm audit / pip-audit / live database access: was it available, and if not, what was done instead.
