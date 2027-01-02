# Verifier task

Try to refute each root cause below. Project: <PROJECT_PATH>. If you are given a command instead of the text, run it first; it prints the root causes with all their member findings.

<FINDING_BLOCK>

<COMMON_RULES>
- Do not trust the auditor who wrote the finding; open the cited file yourself.

## Ask
1. Does the cited line really exist, and does it do what is claimed?
2. Is another layer (middleware, RLS, proxy, framework default, a later migration, a scheduled clean-up job) already preventing or repairing it? Repaired is `false positive`; held back is `confirmed` with a case 1 severity.
3. Is the code path actually reachable (dead code, a disabled flag, test-only)? An address that can be called from outside is reachable, even if nothing in the app refers to it.
4. Is the severity overstated or understated? Open <FINDING_TEMPLATE> and use its "Severity scale" and "Conditional severity". If anything keeps the defect from doing its full damage today, name it in the rationale and say which case there applies (an obstacle that stops the whole app is no case: leave it out of the severity). Do not use a rule of your own.
5. Would the proposed fix remove every member, and does it work without breaking something else? Name any member that is a different defect. If `where`, `scenario` or `fix` is wrong or incomplete, write the right text under `corrections`.
6. While reading, did you meet a different defect that none of these blocks describes? Report it as a side defect, unless it is already in this list of known root causes (or in the output of this command): <KNOWN_ROOTS>. Do not stretch a root to fit it, and do not go looking for more.

## Return (one block per root cause)
- id
- verdict: confirmed | likely | false positive, as defined under "Verdicts" in <FINDING_TEMPLATE>; for `likely`, name in the rationale the one thing the project cannot show
- rationale: 2-5 sentences, with file:line references
- severity_suggestion: the new severity, with its brackets if it is conditional, if it should change; otherwise "same"
- corrections: `<field>: <the right text>` for each of `where`, `scenario`, `fix` that must change, with `file:line` you opened yourself, otherwise "none". A different defect is not a correction; it goes under side_defects.
- misplaced_members: finding ids that do not belong here, otherwise "none"
- side_defects: title, `file:line`, severity and one-sentence scenario for each, otherwise "none"
