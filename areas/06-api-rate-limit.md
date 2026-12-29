---
area: 6
title: API and rate limit
model: sonnet
double_check: false
quick_mode: false
---
# 06 — API and rate limit

## Purpose
Verifies that the API surface is deliberately exposed and limited: abusive request volume is throttled, webhooks and cron routes are authenticated, leftover test endpoints are gone, and responses return only what they should. Missing limits turn any endpoint into a free brute-force, scraping or billing-abuse tool.

## Where to look
- The endpoint inventory (API routes, route handlers, server actions, serverless functions, edge functions)
- Rate limiting code, middleware, edge/WAF configuration (`vercel.json`, `middleware.ts`, Upstash/Redis limiters)
- Webhook handlers and cron/scheduled route definitions
- CORS configuration and response header code
- OpenAPI/GraphQL schema files and framework config for body size and methods

## Checks
- [ ] C-06-01 Is there a rate limit on every endpoint in the inventory; what is its key (IP, user), and in a serverless environment is it in a persistent store
- [ ] C-06-02 Does the rate limit read the IP from a spoofable header (`x-forwarded-for`)
- [ ] C-06-03 Do webhook endpoints verify the signature, and over the raw body
- [ ] C-06-04 Are cron/scheduled endpoints protected with a secret
- [ ] C-06-05 CORS: `*` together with credentials, reflected origin
- [ ] C-06-06 Forgotten test/debug/seed/example endpoints (`/api/test`, `/api/debug`, `/api/seed`, `/api/hello`)
- [ ] C-06-07 Are disallowed HTTP methods rejected
- [ ] C-06-08 Request body size limit
- [ ] C-06-09 Is pagination mandatory, is there an upper bound on `limit`
- [ ] C-06-10 Do responses return more fields than needed (`select *`, the whole user object)
- [ ] C-06-11 Do error responses leak internal details
- [ ] C-06-12 Undocumented but reachable versions/endpoints (`/v1`, `/internal`, `/graphql` introspection)
- [ ] C-06-13 Do expensive or sensitive endpoints (login, reset, search, export, AI, email send) have stricter limits than ordinary reads
- [ ] C-06-14 Is the rate limiter fail-open or fail-closed when its store is down, and can it be bypassed by changing case, trailing slashes, query strings or alternate routes to the same handler
- [ ] C-06-15 Does the API accept authentication through multiple mechanisms (cookie, bearer, API key, query string) with inconsistent checks, or put API keys in URLs
- [ ] C-06-16 Are GraphQL query depth/complexity limits and batching limits set, and is the playground/introspection disabled in production
- [ ] C-06-17 Are API responses missing basic security headers (`Content-Type` with `nosniff`, cache control on private responses), and are authenticated responses cached publicly by a CDN

## Suspicious patterns
- `x-forwarded-for|x-real-ip|req\.ip`
- `Access-Control-Allow-Origin['"]?\s*[:,]\s*['"]?\*`
- `Access-Control-Allow-Credentials['"]?\s*[:,]\s*['"]?true`
- `/api/(test|debug|seed|hello|dev|temp|old)`
- `(limit|take|pageSize|per_page)\s*[:=]\s*(req|body|params|query|searchParams)`
- `(req|request)\.(json|text)\(\)` near `webhook` — inspect only in webhook handlers; confirm a signature check precedes the parse
- `(stripe|svix|github)[-_]?signature|constructEvent\(`
- `CRON_SECRET|Authorization.*Bearer` near `cron`
- `introspection\s*:\s*true|graphiql|playground`
- `select\(\s*['"]\*['"]\s*\)|SELECT \*|findMany\(\s*\)`

## Live checks
- Pick one harmless GET endpoint (public, no side effects, no cost). Send at most 20 requests to it in a row, once only, and record whether a 429 (or other throttling) appears. Do not probe any other endpoint this way.
- On the confirmed site address, request `/api/test`, `/api/debug`, `/api/seed` and `/api/hello` once each (GET only) and record the status codes

## Not a finding
- No rate limit on purely static or cached public content served by a CDN
- Wildcard CORS (`*`) on a public, unauthenticated, read-only API that sends no credentials
- Webhook endpoints that verify a signature provided by the vendor library even if the verification call is in a shared helper you have confirmed
- Framework/provider-level throttling (e.g. managed auth rate limits, platform firewall rules) that you have confirmed is configured for the route
