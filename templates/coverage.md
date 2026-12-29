# Coverage ledger: <PROJECT> - <DATE>

Mode: <full|quick> · Commit: <HEAD hash>

## Files
| file | assigned areas | auditors that read it | status |
(status: read | searched | unread | blocked:<reason>; `read` = some auditor read the whole file, `searched` = only searched with patterns or read in part)

## Checks
| check | result | auditor | finding |
(result: issue | no issue | n/a | blocked | listed | empty; no other word)

## Finish condition
- files with status "unread": 0
- checks with result "empty": 0
- `scripts/ledger.sh check` ends with OK
If one of these does not hold, Phase 6 runs again.
