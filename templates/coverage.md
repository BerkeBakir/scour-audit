# Coverage ledger: <PROJECT> - <DATE>

Mode: <full|quick> · Commit: <full HEAD hash, from `git rev-parse HEAD`>

## Files
| file | assigned areas | auditors that read it | status |
(status: read | searched | unread | blocked:<reason>; `read` = some auditor read the whole file, `searched` = only searched with patterns or read in part; assigned areas is `all` in a small project)

## Checks
| check | result | auditor | finding |
(result: issue | no issue | n/a | blocked | listed | empty; no other word. `finding` = the ids and the auditor's note; an `issue` names at least one finding or root id)

## Finish condition
- files with status "unread": 0
- checks with result "empty": 0
- `scripts/ledger.sh check` ends with OK
- `scripts/ledger.sh batches` prints "no pending roots"
If one of these does not hold, Phase 5 runs again.
