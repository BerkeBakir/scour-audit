# Verifier task

Try to refute each root cause below. Project: <PROJECT_PATH>. If you are given a command instead of the text, run it first; it prints the root causes with all their member findings.

<FINDING_BLOCK>

<COMMON_RULES>
- Do not trust the auditor who wrote the finding; open the cited file yourself.

## Ask
1. Does the cited line really exist, and does it do what is claimed?
2. Is another layer (middleware, RLS, proxy, framework default, a later migration, a scheduled clean-up job) already preventing or repairing it?
3. Is the code path actually reachable (dead code, a disabled flag, test-only)?
4. Is the severity overstated or understated? Judge the defect as the code stands today, not what a future change could make of it. Use the "Severity scale" in <FINDING_TEMPLATE> (open that file) and the "Severity rules" below.
5. Would the proposed fix remove every member? Name any member that is a different defect.
6. While reading, did you meet a different defect that none of these blocks describes? Report it as a side defect, unless it is already in this list of known root causes (or in the output of this command): <KNOWN_ROOTS>. Do not stretch a root to fit it, and do not go looking for more.

## Severity rules
- A dangerous path that opens only when an environment variable is missing: at most info if the user or a live check confirmed that the variable is set in production; otherwise judge it as reachable.
- A defect behind a feature flag that is off: rate it as of today and write the other severity next to it, for example `info (high once PAYMENTS_ENABLED is on)`.
- A defect whose severity depends on another root cause or on another condition (it is harmless only because of that, or dangerous only together with it): rate it as of today, with everything else as it is now, and write the other severity next to it with the root id, or with the condition in a few words if no root describes it: `low (medium once R-12 is fixed)`, `low (high once uploads work)`.

## Return (one block per root cause)
- id
- verdict: confirmed | likely | false positive
- rationale: 2-5 sentences, with file:line references
- severity_suggestion: the new severity if it should change, otherwise "same"
- misplaced_members: finding ids that do not belong here, otherwise "none"
- side_defects: title, `file:line`, severity and one-sentence scenario for each, otherwise "none"
