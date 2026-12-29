---
area: 25
title: Information leakage
model: sonnet
double_check: false
quick_mode: false
---
# 25 — Information leakage

## Purpose
Verifies what the app reveals beyond what it must: stack traces, versions, internal ids, existence of accounts, hidden paths and data in public places. Small leaks are the reconnaissance an attacker uses to turn a vague weakness into a working attack.

## Where to look
- Error handling code, error pages, global exception handlers and logging configuration
- Debug flags and environment-dependent configuration (`NODE_ENV`, `DEBUG`, `APP_DEBUG`)
- Response header configuration, `robots.txt`, sitemaps, public page templates
- API response shaping: serializers, DTOs, selected fields
- Login, signup and password-reset responses (user existence)
- Public pages that list or search users
- File processing code that preserves or emits metadata
- Error-monitoring client setup (Sentry DSN and similar) and preview/staging URL conventions
- Public places outside the app that may hold internal information (repository, gists, paste sites, issue trackers)

## Checks
- [ ] C-25-01 Responses that show stack traces, SQL errors or file paths in production
- [ ] C-25-02 Debug mode, verbose logging or a developer toolbar enabled in production
- [ ] C-25-03 Version and technology disclosure (`X-Powered-By`, `Server`, error page signatures)
- [ ] C-25-04 Private pages open to search engines; `robots.txt` revealing hidden paths
- [ ] C-25-05 Comments, hidden fields or embedded configuration in the page source
- [ ] C-25-06 Responses that reveal existence (timing, status code, message differences)
- [ ] C-25-07 Internal information in public repositories, gists, paste sites or issue trackers (ask the user; mark blocked if no answer)
- [ ] C-25-08 APIs returning side information such as total counts, internal ids or other users' emails
- [ ] C-25-09 User lists or enumeration on public pages
- [ ] C-25-10 File metadata (document author, paths)
- [ ] C-25-11 Public error-monitoring DSN that allows sending fake events
- [ ] C-25-12 Predictability of preview/staging URLs
- [ ] C-25-13 Do API responses return whole database rows (password hashes, tokens, internal flags, other users' fields) instead of an explicit allowlist of fields (cross-reference area 03 for access control)
- [ ] C-25-14 Does the error handler return different messages for "not found" and "forbidden", revealing whether a record exists for other users
- [ ] C-25-15 Are API schemas, GraphQL introspection or auto-generated docs open in production and exposing internal operations
- [ ] C-25-16 Do cookies, headers, redirects or URLs leak internal hostnames, IP addresses, database names or tenant identifiers
- [ ] C-25-17 Do staging, preview and old deployments stay indexable or publicly reachable with real data, and do backup or temporary files (`.bak`, `.old`, `.zip`, `.sql`, `.swp`) sit under web-served directories

## Suspicious patterns
- `(res|response|Response)[^;]*\.(json|send)\([^)]*(err|error|e)\.(stack|message)`
- `app\.debug|DEBUG[[:space:]]*=[[:space:]]*True|APP_DEBUG[[:space:]]*=[[:space:]]*true|debug[[:space:]]*:[[:space:]]*true|printStackTrace|display_errors`
- `X-Powered-By|x-powered-by|poweredByHeader`
- `(Disallow|Allow)[[:space:]]*:[[:space:]]*/[A-Za-z0-9_/-]*(admin|internal|private|backup|staging)`
- `(res|response|Response)[^;]*\.(json|send)\([[:space:]]*(user|users|row|rows|account)[[:space:]]*\)`
- `(dsn|DSN)[[:space:]]*[:=][[:space:]]*['"]https://[0-9a-f]+@[A-Za-z0-9.-]+/[0-9]+`

## Live checks
- On the confirmed site address, request one nonexistent path (for example `/scour-nonexistent-check`) once with GET and record only the status code and whether the response headers disclose the server technology; never read or quote the body
- On the confirmed site address, request `/robots.txt` and `/sitemap.xml` once each (GET) and record only the status code; use the paths listed there only as input to the static review, and request them only if they are already confirmed public
- Static only: never submit login or reset forms to test user existence

## Not a finding
- A server or framework name in a header that gives no exploitable version detail
- Stack traces and verbose errors in a development-only configuration that is not deployed
- Public pages that intentionally list users who opted in to a public profile
- Total counts on public statistics pages that are meant to be public
- The public part of a monitoring DSN when the provider's allowed-origin or rate controls are configured
