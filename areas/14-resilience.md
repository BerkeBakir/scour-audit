---
area: 14
title: Resilience
model: sonnet
double_check: false
quick_mode: false
---
# 14 — Resilience

## Purpose
Verifies how the app behaves when things go wrong: partial writes, slow or failing third parties, retried jobs, concurrent requests, quota exhaustion, failed migrations and disasters. Fragile apps lose or duplicate data, hide failures from their owners and cannot be recovered when an incident happens.

## Where to look
- Every place that performs more than one write, and every payment, order and credit flow
- Calls to third-party services (HTTP clients, SDKs) and their error handling
- Background jobs, queues, cron routes and webhook handlers
- Error boundaries (`error.tsx`, `global-error`, framework error handlers) and monitoring setup (Sentry, logging)
- Migrations folder and schema constraints
- Docs describing backups, recovery and on-call

## Checks
- [ ] C-14-01 Are multi-step writes inside a transaction; does a half-finished run leave inconsistent data
- [ ] C-14-02 Timeout, retry and error path on calls to external services
- [ ] C-14-03 Is error tracking and alerting (Sentry or similar) set up; do critical errors reach a person
- [ ] C-14-04 Audit trail: are critical actions (login, permission change, payment, deletion) recorded
- [ ] C-14-05 Background jobs: what happens when they fail, do they double-process when re-run
- [ ] C-14-06 Global error boundary and the error shown to the user
- [ ] C-14-07 Health check and uptime monitoring
- [ ] C-14-08 Are migrations reversible; is there a step that loses data in production
- [ ] C-14-09 Single points of failure (one key, one account, one person)
- [ ] C-14-10 Duplicate records under concurrent requests (application-level check instead of a uniqueness constraint)
- [ ] C-14-11 Disaster scenarios: are steps written down for a deleted database, a leaked key or a provider shutdown
- [ ] C-14-12 App behavior when a dependent service's quota is exhausted
- [ ] C-14-13 Are backups configured and has a restore ever been tested (ask the user; see area 28 for retention of personal data)
- [ ] C-14-14 Do webhook handlers store event IDs so provider retries and replays do not repeat side effects (see area 08 for payment-specific cases)
- [ ] C-14-15 Are unbounded operations guarded: queries without `limit`, loops over all rows inside a request, no pagination, no request/body size limits
- [ ] C-14-16 Do fire-and-forget promises, unhandled rejections or missing `await` silently drop errors or work (especially in serverless handlers that return before the work finishes)
- [ ] C-14-17 Do retries of external calls use exponential backoff with jitter and a cap, honor `429`/`Retry-After`, and retry only operations that are safe to repeat (idempotent or carrying an idempotency key)
- [ ] C-14-18 When a dependency keeps failing or hangs, does the app stop calling it for a while and degrade (circuit breaker, fallback, feature switched off), or does every request wait for the full timeout
- [ ] C-14-19 Can two runs of the same scheduled job or worker overlap (no lock, lease or claim on the row), and do jobs that keep failing end up in a visible failed state (dead letter) instead of being lost or retried forever
- [ ] C-14-20 Lost updates: when two tabs, devices or users edit the same record, does the last save silently overwrite the other (no version/`updated_at` check, whole-object writes from stale client state)
- [ ] C-14-21 Are schema changes deployed in a backward-compatible order (add, migrate, then remove), so that code still running during a deploy or after a rollback works, and do large migrations avoid long table locks
- [ ] C-14-22 Can one failing user request be traced end to end (request/correlation ID, structured logs), and are error rate and slow-request percentiles (p95/p99, not only averages) visible

## Suspicious patterns
- `\bfetch\(|axios\.(get|post|put|patch|delete|request)\(|requests\.(get|post|put|patch|delete)\(`
- `\b(timeout|AbortController|AbortSignal\.timeout|signal)\b`
- `(\$transaction|\.transaction\(|BEGIN;|START TRANSACTION|\.begin\()`
- `\b(setTimeout|setInterval)\(\s*async`
- `process\.on\(\s*['"](uncaughtException|unhandledRejection)['"]`
- `DROP\s+(TABLE|COLUMN)|TRUNCATE\s+|ALTER\s+TABLE\s+[A-Za-z_."]+\s+DROP`
- `\b(Sentry|bugsnag|rollbar|datadog)\b`
- `\b(findMany|find_all|SELECT\s+\*\s+FROM)\b`
- `\b(waitUntil|maxDuration)\b`
- `\.catch\(\s*\(\s*\)\s*=>\s*(\{\s*\}|null|undefined)`
- `\b(retry|retries|maxRetries|p-retry|backoff|Retry-After)\b`
- `\b(cron|schedule|node-cron|BullMQ|bullmq|inngest|celery)\b` (then look for a lock such as `pg_advisory_lock`, `SKIP LOCKED`, `SET NX`)

## Live checks
- On the confirmed site address, request a common health path (`/health`, `/api/health`, `/healthz`) and a deliberately non-existent API path once each (GET only) and record the status code and whether the error body reveals internals

## Not a finding
- A missing retry on a call whose failure is user-visible, safe to repeat manually and has no side effect
- A single write with no related writes (a transaction is not needed)
- A missing audit trail for low-impact actions on a small internal prototype with a single user
- Absent monitoring in a project that is explicitly a local-only or throwaway demo
- `catch` blocks that log and rethrow or return a proper error response
- Missing circuit breaker, tracing or latency percentiles in a small app with low traffic, when calls have a timeout and errors reach a person; note as a later improvement at most
