---
area: 28
title: Data lifecycle
model: sonnet
double_check: false
quick_mode: false
---
# 28 — Data lifecycle

## Purpose
Verifies what happens to data from creation to deletion: retention periods, soft deletion, backups, logs, test data in production, copies in third parties and cleanup of expired records. Data that is never removed or that lives in forgotten places widens the impact of every future breach and may break privacy commitments.

## Where to look
- Database schema and migrations: timestamps, `deleted_at`/`is_deleted` columns, status columns
- Cleanup jobs, cron definitions, scheduled functions, TTL settings
- Backup and export configuration (provider dashboards the user can describe)
- Logging configuration and what is logged
- Seed, fixture and sample data files; dev/staging data sources
- Third-party integrations that receive user data
- Analytics event code and identity-linking calls
- Old tables, buckets and archived exports

## Checks
- [ ] C-28-01 Is a retention period defined for each data type; is there automatic cleanup
- [ ] C-28-02 Are soft-deleted records really excluded from queries
- [ ] C-28-03 Are backups encrypted, who has access, where do they sit
- [ ] C-28-04 Test data or test accounts in production
- [ ] C-28-05 Real user data in the development environment or the repo
- [ ] C-28-06 A way for users to export their data
- [ ] C-28-07 How long are logs kept, and what do they contain
- [ ] C-28-08 Deletion of data sent to third parties at the third party
- [ ] C-28-09 Identity merging in analytics and event records
- [ ] C-28-10 Cleanup of expired tokens, invitations and session records
- [ ] C-28-11 Old tables and buckets that were archived or moved
- [ ] C-28-12 Data classification: which tables are sensitive, who can access them (together with areas 04 and 09)
- [ ] C-28-13 Does a user-triggered delete cascade to every copy (related rows, uploaded files, search index, caches, analytics profile), or does it leave orphaned personal data (cross-reference area 20 for account deletion)
- [ ] C-28-14 Are soft-deleted records still reachable through views, joins, search, exports, RLS policies, cached pages or unique-constraint conflicts
- [ ] C-28-15 Is personal data copied into places that outlive its source (denormalized columns, audit tables, email logs, error-monitoring events, support tools) with no deletion path
- [ ] C-28-16 Has a backup restore ever been tested, and does the backup include files/storage and not only the database (ask the user; mark blocked if no answer)
- [ ] C-28-17 Are exports, reports and temporary files containing user data stored somewhere public, shared or never cleaned (cross-reference area 17)

## Suspicious patterns
- `(deleted_at|is_deleted|isDeleted|deletedAt|soft_?delete|paranoid)`
- `(expires_at|expiresAt|expiry|ttl|maxAge|max_age)[[:space:]]*[:=]`
- `(DELETE[[:space:]]+FROM|\.delete\(|\.destroy\(|deleteMany|\.remove\()`
- `(cron|schedule|setInterval|vercel\.json|pg_cron|cleanup|purge|retention)`
- `(seed|fixture|sample|dummy|mock)[A-Za-z_-]*\.(sql|json|csv|ts|js|py)`
- `(console\.(log|info)|logger\.(info|debug)|log\.(info|debug))\([^)]*(email|phone|password|token|address|card|ssn|user)`

## Live checks
- None

## Not a finding
- Retention that is legitimately long because of a legal or accounting obligation (invoices, tax records), when it is documented
- Soft deletion kept intentionally with a documented purge schedule and excluded from every user-facing query
- Seed or fixture data that is clearly synthetic (obviously fake names, `example.com` addresses)
- Anonymized or aggregated analytics data that cannot be linked back to a person
- Orphaned files or rows that a scheduled clean-up job, which you have read, removes within the promised period
