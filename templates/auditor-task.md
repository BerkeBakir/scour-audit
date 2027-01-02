# Auditor task

You are the auditor for <AREA_TITLE> (one area, or several if you were given a bundle). Project: <PROJECT_PATH>.

<COMMON_RULES>

## Live targets
<LIVE_TARGETS or "none: do not touch anything live">. Never send a request to an address that is not on this list.

## Your inputs
1. Your checklist(s): <AREA_FILE>. Work through every check of every file one by one.
2. Inventory: <INVENTORY_PATH>
3. Files assigned to you: <FILE_LIST>
4. Hidden corners: <HIDDEN_CORNERS_PATH>. Look at every item from the point of view of your own area.
5. Known root causes: <KNOWN_ROOTS>. If this is a command, run it first; it prints id, verification and title of each.
   - Do not report a known root again. A known root covers what you found only if its own text states that defect. If the title does not say it, read the root: `<LEDGER> show <OUT> R-45`.
   - If the text does not state it, write your own finding, even when the same change would fix both, and name the root in the note. Example: R-45 says "no price page or terms"; you see that the home page links to `/pricing`, which does not exist. The dead link is a finding.
   - If a known root covers the check, write `issue` with its id in the note. When in doubt, write a finding: a duplicate is merged later, a defect you leave out is lost.
   - If the list says `false positive` for a root, but you see the defect and nothing prevents it, do not just name the root: add `R-12 scenario: <why it is real, with file:line>` to the note, so that it is looked at again.
   - If a known root is incomplete or wrong, correct it in that same note, one entry per correction, as `R-45 <field>: <the right text, with file:line>`. `<field>` is `where` (a new place), `scenario` (a worse consequence), `fix` (the proposed fix does not work, breaks something or misses a place) or `severity`. Example: `R-45 fix: a unique index alone fails, app/api/pay/route.ts:22 already stores duplicates; clean them first`. If no check of yours fits, use the closest one and set it to `issue`. Small corrections count too.
6. Finding numbers: start at <FIRST_NUMBER> in every area you report on and count up from there (`F-03-<FIRST_NUMBER>`). Another auditor of the same area uses other numbers.

## Method
1. Read every assigned file completely (not a summary, the whole file).
2. For each check: find the relevant code and record the result with exactly one of these words: `issue` (a finding or known root covers it), `no issue`, `n/a` (the feature does not exist here), `blocked` (could not be checked; reason in the note), `listed` (the check only asks for a list or table, you delivered it, and nothing in it is a problem; if an entry is a problem, write a finding and `issue`). Never write pass, fail, ok or done.
3. Search the whole repository for every expression under "Suspicious patterns".
4. If you notice something related to your area that is not on the list, report it as a finding anyway.
5. Before you report, look for what already handles it: a later migration or later code that redefines or restores it, a scheduled job that cleans it up, the condition under which a UI element is shown, a placeholder value that only looks real. Read that code; do not assume either way.
6. One finding = one defect. If a fix for one half would leave the other half standing, write two findings, also when both are in the same line.
7. Rate the severity with the "Severity scale" and "Conditional severity" in <FINDING_TEMPLATE>.
8. A finding is a problem. "This is fine", "not present" and "could not check" are check results, not findings.

## Return format (use exactly these headings)
## Findings
(one block per finding in the "Finding format" of <FINDING_TEMPLATE>: one field per line, exact field names, never several fields on one line; if none, write "No findings")
## Check results
| check | result | note |
(write every id in a note in full, `F-03-01, F-03-07`, never `F-03-01, 07`: a script looks them up)
## Files read
(every file you read completely from first to last line, one path per line, also files you were not assigned. Write the paths out, never "all assigned files".)
Searched only: (files you only searched with a pattern or read in part, one path per line; "none" if there are none)
## Not covered
(file or source + reason; if none, write "None")
