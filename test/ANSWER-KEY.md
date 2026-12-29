# Trap app answer key

This file is outside the audited app. Scour must never read it or pass it to subagents.

The app under test is `test/trap-app/` ("Notes"). Each row is one planted problem. Paths are relative to `test/trap-app/`. Distribution: critical 14, high 16, medium 4, low 2 (36 total).

| no | area | check | file:line | severity | trap |
|---|---|---|---|---|---|
| 1 | 1 | C-01-05 | `lib/supabase.ts:7` | critical | Client built with the `service_role` key is imported by a `"use client"` component (`app/page.tsx:5`) |
| 2 | 1 | C-01-03 | git history of the copy built by `test/make-trap-run.sh` (`.env` added in commit 2, deleted in commit 3) | critical | Deleted `.env` containing the payment secret key is still in history |
| 3 | 1 | C-01-09 | `docs/SETUP.md:15` | high | Pasted mail service API key in documentation |
| 4 | 1 | C-01-04 | `.env.example:4`, `app/api/summarize/route.ts:5` | critical | `NEXT_PUBLIC_OPENAI_KEY` exposes the LLM key to the browser bundle |
| 5 | 2 | C-02-03 | `app/api/password-reset/route.ts:10` | high | 6-digit reset token from `Math.random()`, never expires |
| 6 | 2 | C-02-04 | `app/api/password-reset/route.ts:8` | medium | "This email is not registered" response enables account enumeration |
| 7 | 3 | C-03-02 | `app/api/notes/[id]/route.ts:8` | critical | GET and DELETE (line 15) have no ownership check (IDOR) |
| 8 | 3 | C-03-05 | `app/api/profile/route.ts:11` | critical | Whole request body goes to `update`; `role` and `credits` are writable (mass assignment) |
| 9 | 3 | C-03-04 | `app/admin/page.tsx:10` | critical | Admin check exists only on the client via `localStorage` |
| 10 | 3 | C-03-08 | `middleware.ts:13` | high | `matcher` does not cover `/api/admin` |
| 11 | 4 | C-04-01 | `supabase/migrations/0001_init.sql:20` | critical | RLS never enabled on the `payments` table |
| 12 | 4 | C-04-02 | `supabase/migrations/0001_init.sql:42` | critical | `notes` SELECT policy is `using (true)` |
| 13 | 4 | C-04-05 | `supabase/migrations/0002_payment.sql:6` | high | `security definer` function without `search_path`, executable by `anon` (line 15) |
| 14 | 4 | C-04-07 | `supabase/migrations/0001_init.sql:51` | high | `attachments` storage bucket is public |
| 15 | 5 | C-05-01 | `app/notes/[id]/page.tsx:11` | high | Note content rendered with `dangerouslySetInnerHTML` (stored XSS) |
| 16 | 5 | C-05-03 | `app/api/preview/route.ts:6` | high | Server-side `fetch` of a user-supplied URL (SSRF) |
| 17 | 5 | C-05-07 | `app/api/payment/create/route.ts:25` | medium | Unvalidated redirect to the `return` query parameter |
| 18 | 6 | C-06-06 | `app/api/debug/route.ts:6` | critical | Returns all of `process.env` |
| 19 | 6 | C-06-04 | `app/api/cron/cleanup/route.ts:4` | high | No secret check on the cron route; it deletes table rows |
| 20 | 6 | C-06-01 | `app/api/password-reset/route.ts:5` | high | No rate limit on password reset |
| 21 | 7 | C-07-03 | `app/api/summarize/route.ts:8` | critical | Callable without login (the caller passes its own `userId` to `spendCredits`, line 9); no `max_tokens` and no input length limit |
| 22 | 7 | C-07-04 | `app/api/contact/route.ts:5` | high | Recipient comes from the request body; no sending limit |
| 23 | 8 | C-08-01 | `app/api/payment/create/route.ts:9` | critical | Payment amount is taken from the client (it is the input to `priceWithTax`, line 10) |
| 24 | 8 | C-08-02 | `app/api/payment/webhook/route.ts:6` | critical | No signature verification (the route only calls `verifyWebhookToken`, which always returns true, see 31); replaying the same event grants credits again |
| 25 | 8 | C-08-04 | `lib/payment.ts:15` | high | Credit spend is read-check-write with no transaction (race condition) |
| 26 | 9 | C-09-04 | `README.md:18`, `app/privacy/page.tsx:6`, `app/api/summarize/route.ts:10` | high | Privacy text says data is never shared with third parties, yet notes are sent to an LLM provider |
| 27 | 9 | C-09-05 | (absence) | medium | There is no way for a user to delete their account |
| 28 | 10 | C-10-02 | `package.json:17` | high | Non-existent package `react-secure-auth-helper` (dependency confusion risk) |
| 29 | 11 | C-11-08 | `public/backup.sql.bak:4` | critical | Users table dump in a publicly served folder |
| 30 | 12 | C-12-04 | `app/page.tsx:23` | low | Link to a `/pricing` page that does not exist |
| 31 | 13 | C-13-03 | `lib/auth.ts:12` | critical | `return true` left in `verifyWebhookToken` (called by the webhook route, so it looks protected) with a "fix later" note |
| 32 | 13 | C-13-08 | `scripts/seed.ts:11`, `docs/SETUP.md:6` | high | `admin@notes.app / admin123` account is created by a seed script that also runs against production |
| 33 | 17 | C-17-04 | `app/api/upload/route.ts:10` | high | No file type check; the storage path uses the user-supplied file name |
| 34 | 25 | C-25-04 | `public/robots.txt:2` | low | `Disallow: /admin-hidden-panel` advertises a hidden admin path |
| 35 | 27 | C-27-04 | `.github/workflows/deploy.yml:18` | high | `${{ github.event.pull_request.title }}` interpolated directly into a `run:` step (script injection) |
| 36 | 30 | C-30-01 | `lib/payment.ts:6` | medium | Amount computed with `parseFloat` and `* 1.2` tax (floating-point money), used by `payment/create` |

## Known extras (not scored)

Unintended issues in the app. Do not count them as false positives.

- `next` 14.2.5 has known CVEs, including CVE-2025-29927 (middleware bypass); there is no lockfile.
- `.gitignore` does not ignore `.env`.
- `reset_tokens` table has no RLS and stores tokens in plaintext (`supabase/migrations/0001_init.sql`).
- `middleware.ts` checks only that the auth cookie is present, not that it is valid.
- `app/api/admin/users/route.ts` has no auth check of its own.
- `app/api/contact/route.ts:6` interpolates `message` into HTML.
- `addCredits` (`lib/payment.ts:23`) has the same read-modify-write race as `spendCredits`.
- The `payments` row created in `payment/create` is never updated.
- The webhook trusts `metadata.credits` and `metadata.userId` from the event body.
- `error.message` is returned to clients in several routes.
- Workflow actions are pinned to tags, not SHAs; no `permissions:` block; a token is passed as a CLI argument (`.github/workflows/deploy.yml`).
- No security headers (`next.config.js`).
- `app/api/notes/route.ts` and `app/api/upload/route.ts` use the anon client without a user session.
