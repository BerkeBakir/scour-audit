---
area: 26
title: Performance and scale
model: sonnet
double_check: false
quick_mode: false
---
# 26 — Performance and scale

## Purpose
Verifies that the app will not fall over or run up the bill when real traffic or real data volume arrives: missing indexes, unbounded queries, expensive endpoints, connection exhaustion, memory growth and timeouts. In a vibe-coded app these problems stay invisible with ten rows and become outages, or a denial-of-wallet vector, with ten thousand.

## Where to look
- Database schema, migrations and index definitions; ORM query code
- List, search, report and export endpoints
- Database connection setup (pooling, serverless drivers)
- Server components, loaders and data-fetching code
- Bundle configuration, image usage, build output sizes
- Module-level state, caches, event listeners, timers
- Function/runtime configuration (timeouts, memory, region)
- RLS policies

## Checks
- [ ] C-26-01 Indexes on frequently queried columns and on foreign keys
- [ ] C-26-02 N+1 queries (a query inside a loop)
- [ ] C-26-03 Unbounded queries (no `limit`, fetching a whole table)
- [ ] C-26-04 Endpoints that start expensive work with a single request (report, export, search, image processing)
- [ ] C-26-05 Wildcard full scans in search endpoints
- [ ] C-26-06 Connection pool and connection exhaustion in a serverless environment
- [ ] C-26-07 Server component/loader waterfalls, blocking sequential calls
- [ ] C-26-08 Large client bundle, unoptimized images
- [ ] C-26-09 Memory leaks: structures growing at module level, listeners never removed
- [ ] C-26-10 Functions running close to the timeout limit
- [ ] C-26-11 What breaks first when the user count grows 10x (written assessment)
- [ ] C-26-12 Expensive subqueries in RLS policies
- [ ] C-26-13 Do list endpoints paginate with a capped page size that the client cannot raise arbitrarily (`limit=100000`), and is deep offset pagination avoided on large tables (cross-reference area 06 for rate limiting)
- [ ] C-26-14 Do expensive operations run inline in the request instead of a background job or queue, with no concurrency or size cap per user (cross-reference area 07 for cost)
- [ ] C-26-15 Is anything recomputed on every request that could be cached or precomputed, and is caching correct for per-user data (cross-reference area 19)
- [ ] C-26-16 Do unbounded inputs (request body size, array length, nested JSON, regular expressions on user text) have limits that prevent CPU or memory exhaustion by one request
- [ ] C-26-17 Do queries sort or filter on unindexed columns, use `OFFSET` on large tables, or run counts (`COUNT(*)`) on every page view
- [ ] C-26-18 Does anything rely on state inside one server instance (in-memory sessions, counters, queues, files on local disk, in-process timers) that breaks or resets when the platform runs several instances, restarts or scales to zero
- [ ] C-26-19 If read replicas or eventually consistent stores are used, can a user fail to see their own write, or a permission or balance decision be made on stale data

## Suspicious patterns
- `(for|while)[[:space:]]*\(.*\)[[:space:]]*\{?[^}]*(await|\.query|\.find|\.select|fetch)|\.map\([[:space:]]*async|Promise\.all\(|forEach\([[:space:]]*async`
- `\.(findMany|find|select|getAll|all)\([[:space:]]*\)`
- `` (LIKE|ILIKE|ilike|contains)[^;]*['"`]% ``
- `(new (Pool|Client)\(|createPool\(|createConnection\(|connectionLimit|max:[[:space:]]*[0-9]+)`
- `(setInterval|addEventListener|\.on)\(`
- `(maxDuration|timeout)[[:space:]]*[:=][[:space:]]*[0-9]{2,}`

## Live checks
- None

## Not a finding
- Missing indexes or unbounded reads on tables that are small by nature (settings, lookup lists, a handful of admin rows)
- Sequential awaits where each call depends on the previous result
- A bundle size or query count that is unremarkable for the app's actual scale
- Theoretical scaling concerns with no supporting evidence in the code and data volumes; record those in the written assessment (C-26-11) instead of as findings
