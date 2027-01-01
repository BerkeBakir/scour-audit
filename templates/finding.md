# Finding format

Every finding is written in this block. Field names must not be changed.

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
- critical: unauthenticated data leak or takeover, a leaked live key, unbounded financial loss
- high: a logged-in user can reach another user's data, a serious legal violation, cost blow-up that is easy to trigger
- medium: a weakness that needs an extra condition, a missing layer of defense
- low: a missing best practice with limited impact
- info: not a risk, but a situation worth knowing about

Three severity rules:
- A dangerous path that opens only when an environment variable is missing is at most info when the variable is confirmed to be set in production.
- For a defect behind a feature flag that is off, write today's severity first and the later one in brackets: `severity: info (high once PAYMENTS_ENABLED is on)`.
- For a defect whose severity depends on another root cause, write today's severity first and the other one with that root's id in brackets: `severity: low (medium once R-12 is fixed)`. Name R-12's dependants in its `fix` field, so the owner sees what fixing it opens. If the condition is not a root cause, write it in a few words instead: `severity: low (high once uploads work)`.

Counts and verification batches use the first word.

## Masking
Keys, passwords, tokens: first 4 characters + `…` + last 2 characters. The full value is never written to any output.
