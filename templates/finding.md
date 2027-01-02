# Finding format

Every finding is written in this block. Field names must not be changed. One finding = one defect: if fixing one half would leave the other half standing, write two findings.

### F-<area>-<seq>: <title>
- id: F-03-01
- area: 3 (Authorization)
- check: C-03-04
- severity: critical | high | medium | low | info
- title: short, specific one-line summary
- evidence: `path/file.ts:42` (code quote of at most 5 lines) or a live observation (the command plus the relevant line of its output)
- impact: security | money | legal | data | reputation (more than one may apply)
- scenario: step by step, what an attacker or an incident does and what the result is (describe it; never try it)
- fix: a concrete recommendation, with example code where possible
- root: R-07 (empty until the merge step)
- verification: pending | confirmed | likely | false positive

# Root cause format

Written by the orchestrator to `roots.md`. One root cause = one defect that one fix removes.

### R-<seq>: <title>
- id: R-07
- severity: critical | high | medium | low | info
- title: the defect itself, not one of its consequences
- where: every affected `path/file.ts:42`
- members: F-01-04, F-06-02, F-25-01
- impact: all impacts of the members, merged
- scenario: the most severe realistic one, then one line for each different consequence a member adds
- fix: the single change that removes every member
- verification: pending | confirmed | likely | false positive
- verifier_note: why the verifier decided so, one or two sentences with `file:line` (empty while pending)

## Severity scale
- critical: unauthenticated data leak or takeover, a leaked live key, unbounded financial loss, a user who can give themselves admin rights, money or paid credit (a client-set price, a forged payment event, a self-set balance)
- high: a logged-in user can reach another user's data, a serious legal violation, cost blow-up that is easy to trigger
- medium: a weakness that needs an extra condition, a missing layer of defense
- low: a missing best practice with limited impact
- info: not a risk, but a situation worth knowing about

### Conditional severity
Counts, order and verification batches use only the first word of `severity`, so the first word must not hide a serious defect. If something keeps a defect from doing its full damage today, take the FIRST case that fits:

1. **A deliberate switch, dead code or a protection.** This is the only case that lowers the first word. Rate the defect as of today, with the other severity in brackets.
   - A feature flag that is off on purpose (also one kept in an environment variable), or code that nothing calls: `info`. `severity: info (high once PAYMENTS_ENABLED is on)`, `severity: info (critical if a route calls it)`.
   - A protection in another layer: `low` if it closes the path completely, otherwise rate what still gets through. `severity: low (high if the proxy check is removed)`.
2. **A path that opens only when an environment variable is missing.** If the user or a live check confirmed that it is set in production: `severity: info (critical if DEBUG_TOKEN is unset)`. If nobody confirmed it, treat the path as open and write no brackets.
3. **Unfinished or broken work, or another open defect.** The owner has to remove it anyway, so it never lowers the first word. Rate the defect as if the obstacle were gone, with today's severity in brackets: `info` if nothing can be done with it today, otherwise by the scale. Examples: a placeholder provider address or key, a missing setting, a bug that stops the flow, a page or button that is not there yet, a table that is still empty, or another hole that is so wide that nobody needs this one yet (a user can make themselves admin, but the admin API has no check at all). `severity: critical (info while R-73 is open)`; without a root for the obstacle: `severity: high (info while uploads are broken)`.

"Unfinished" needs evidence that the feature is meant to work (a route, a button, a setup guide, a price); code that nothing refers to is dead code. Several obstacles: one of case 1 is enough for case 1. Name every obstacle in the brackets, with its root id if it has one; the severity in case 1 brackets assumes that all of them are gone. A defect that another open defect makes WORSE is simply rated as of today: `severity: critical (high once R-07 is fixed)`. Write no brackets if both severities are the same, or if another defect only overlaps with this one. If fixing a root opens or worsens others, name those in its `fix` field, so the owner fixes them first.

## Masking
Keys, passwords, tokens: first 4 characters + `…` + last 2 characters. The full value is never written to any output.
