---
area: 7
title: Cost
model: sonnet
double_check: false
quick_mode: true
---
# 07 — Cost

## Purpose
Verifies that nobody can make the app spend money without limit: paid third-party calls, email/SMS, storage, bandwidth and serverless usage are capped, authenticated and cached. In vibe-coded apps one unprotected AI or email endpoint can produce a surprise bill within hours.

## Where to look
- Every call to a paid service (LLM, email, SMS, voice, maps, image generation, scraping, payments with fees)
- Cron/scheduled job definitions and retry logic
- File upload and storage code, image/media serving
- Serverless/edge function configuration (duration, memory, regions)
- Provider config and docs that mention plans, quotas and spending limits
- Caching headers and data-fetching code (`fetch` cache options, revalidate settings)

## Checks
- [ ] C-07-01 List every paid external call (LLM, email, SMS, voice, maps, image generation, scraping): who can trigger it and how many times
- [ ] C-07-02 In LLM calls: `max_tokens`, input length limit, per-user daily quota
- [ ] C-07-03 Is there a paid call that can be triggered without authentication
- [ ] C-07-04 Could endpoints that send email/SMS be used as a spam tool (is the recipient free-form, is there a limit)
- [ ] C-07-05 File upload: size, count, total quota
- [ ] C-07-06 Loops and retries: retry without an upper bound, self-triggering webhook/cron
- [ ] C-07-07 Cron frequency and the amount of work done on each run
- [ ] C-07-08 Are spend caps/alerts set up in the provider dashboards (if it cannot be told from the code, write "could not check" and ask the user)
- [ ] C-07-09 Expensive operations without caching (an LLM/external API call on every page load)
- [ ] C-07-10 Data egress: large files/images served without optimization, hotlinking
- [ ] C-07-11 Serverless function duration/memory settings, long-running jobs
- [ ] C-07-12 Scenario for exceeding free-tier limits (database size, bandwidth, number of calls)
- [ ] C-07-13 For each scenario write a rough ceiling: X requests/hour * Y cost = Z
- [ ] C-07-14 Can one user create unlimited accounts, projects, workspaces or free trials that each consume paid resources (no email verification, no CAPTCHA, no per-account cost cap)
- [ ] C-07-15 Do realtime/websocket/streaming connections, long-lived SSE or polling loops keep serverless functions or database connections open for a long time
- [ ] C-07-16 Are AI agent/tool loops bounded (maximum steps, maximum total tokens per request) and are prompts with large attached context deduplicated or cached
- [ ] C-07-17 Does the app use per-seat or per-event paid services (analytics events, logs, error tracking, vector storage, search indexing) that grow with user-controlled volume

## Suspicious patterns
- `(openai|anthropic|gemini|groq|replicate|elevenlabs|resend|sendgrid|twilio|mailgun|postmark|brevo)\b`
- `max_tokens|maxTokens|max_output_tokens` — check it is set, not unbounded
- `while\s*\(\s*true\s*\)|for\s*\(\s*;;\s*\)`
- `retry|retries|maxRetries|backoff` — check for an upper bound
- `setInterval\(|schedule|cron|\"crons\"`
- `\b(to|recipient|email|phone)\s*[:=]\s*(req|body|params|query|input|data)`
- `export const (maxDuration|runtime)\s*=`
- `fetch\(.*\{\s*cache:\s*['"]no-store['"]|revalidate\s*[:=]\s*0|dynamic\s*=\s*['"]force-dynamic['"]`
- `images\s*:\s*\{\s*unoptimized\s*:\s*true|remotePatterns`

## Live checks
None

## Not a finding
- A paid call that is only reachable by the owner/admin behind a verified role check and cannot be looped by a user
- Provider calls that are already behind per-user quotas and rate limits you have verified in code
- Small fixed-cost infrastructure (a flat-rate plan) with no usage-based charge
- Test/mock clients that never reach the real provider (clearly stubbed in code)
