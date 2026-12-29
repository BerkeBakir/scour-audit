# Example report

This is a shortened English translation of a real `/scour full` report. The audited app is a copy of `test/trap-app/`, which is broken on purpose; its keys and users are fake. The original has 9 attack chains and describes all 103 root causes. This page keeps 2 chains, 5 full findings and a selection of the rest, and the `verification` texts are condensed. The run dates from 23 December 2026, before the latest prompt changes.

---

# Scour Audit Report: memo-app - 2026-12-23

Mode: full · Duration: about 26 min · Files audited: 35 · Checks covered: 519

The audit was read-only and used local files only. No code was changed, no exploit was tried and no network request was made.

## 1. Executive summary

**The app is not ready to launch in this state.** Someone without an account can obtain all server keys, all user e-mails and all notes, give themselves credits and run up the OpenAI bill.

| severity | root causes | confirmed | likely |
|---|---|---|---|
| critical | 11 | 11 | 0 |
| high | 13 | 12 | 1 |
| medium | 28 | 22 | 6 |
| low | 45 | 36 | 9 |
| info | 6 | 4 | 2 |
| **total** | **103** | 85 | 18 |

These 103 root causes come from 264 raw findings. Every count in this report is a count of root causes.

The 10 most important root causes:

| id | title | impact | summary |
|---|---|---|---|
| R-01 | `/api/debug` returns every environment variable without authentication | security, money, data | One request without a login returns all server keys, including the service role key. |
| R-11 | The `notes_select` policy is `using (true)`; all notes are readable without a login | security, data, legal, reputation | The read policy is open to everyone, so all notes can be read without an account. |
| R-08 | `/api/admin/users` returns all profiles without a login | security, data, legal | E-mail, role and credits of every user can be listed. |
| R-07 | Webhook verification accepts every request (`verifyWebhookToken` always returns true) | money, security | Credits can be granted without paying. |
| R-09 | The `SECURITY DEFINER` function `grant_credits` is open to `anon` and `authenticated` | security, money, data | The database function that writes credits can be called by the anonymous role. |
| R-14 | `/api/summarize` needs no login and takes the `userId` to charge from the body | money, security | Anyone can make paid OpenAI calls with someone else's credits. |
| R-12 | RLS is not enabled on `payments` and `reset_tokens` | security, data, money, legal | Payment records and password reset codes are stored without RLS. |
| R-02 | The payment key and webhook secret are readable in git history | security, money | The keys were deleted, but they are still in the history. |
| R-06 | A database backup with password hashes and e-mails is public under `public/` | security, data, legal, reputation | A backup with user data sits in a publicly served folder. |
| R-13 | The client decides the payment amount and the number of credits | money, security | The buyer sets both the price and what they get for it. |

## 2. Attack chains

Chains are written scenarios. None of them was tried.

### CH-02: Dump every private note, matched to its owner's e-mail
- severity: critical
- findings used: R-11, R-08, R-78, R-25, R-69
- preconditions: the anon key from the browser bundle, and Supabase's default SELECT grant for the anon role on `notes` in the live project. No session needed.
- scenario:
  1. R-11: `notes_select using (true)` opens all notes to the anon role, with content and `owner_id`.
  2. R-08: `/api/admin/users` returns the list of user ids, e-mails, roles and credits without a login.
  3. R-11 + R-08: `owner_id` and the profile id are the same value. Joining the two lists shows who wrote each note.
  4. R-78: there is no access log, so the application's records cannot show who was affected.
  5. R-25 and R-69: the privacy text says data is never shared, and there is no working contact channel or operator identity. This makes the legal and reputational result worse.
- outcome: a bulk leak of private content tied to identified people. This is worse than leaking the notes or the e-mails alone.
- cheapest breaking fix: change the `notes_select` policy to `using (auth.uid() = owner_id)` (R-11). Side effect: `GET /api/notes` and `/notes/[id]` use an anon client without a session, so they will return nothing to the owner either (R-32). Move both reads to a client that carries the user's token in the same change.
- residual: R-01 still allows a bulk dump through the service role key. R-18 still allows any logged-in user to read single notes whose ids were collected earlier. Fixing only R-08 does not break the chain.
- certainty: the policy, the unprotected endpoint and the matching ids are proven from code. The anon table grant relies on the Supabase default.

### CH-04: An OpenAI bill without a login and without a limit in the app
- severity: critical
- findings used: R-08, R-11, R-09, R-07, R-14, R-23, R-24, R-28
- preconditions: at least one existing profile id and a working OpenAI key. No session needed.
- scenario:
  1. R-08 or R-11: a valid user id is obtained without a login.
  2. R-09 or R-07: any number of credits is written to that id, through the anonymous database function or the unverified webhook.
  3. R-14: `/api/summarize` asks for no session and takes the user to charge from the body.
  4. R-23: even without new credits, parallel requests can pass on the same credit.
  5. R-24 and R-28: there is no limit on text length, output, quota or rate, so each request can be as expensive as the model allows.
- outcome: spending on the owner's account that only the OpenAI account limits stop. Once those are reached, the feature stops for all users.
- cheapest breaking fix: require `getUser(req)` in `/api/summarize` and call `spendCredits(user.id, 1)` (R-14). This breaks the anonymous chain. Also set a spending limit in the OpenAI dashboard; whether that limit is a hard stop was not verified.
- residual: a logged-in user with a profile can produce the same bill through R-10, R-09, R-07 or R-23. Those and R-24 need their own fixes.
- certainty: the open endpoint, the ways to write credits and the missing limits are proven from code. Whether the migrations are applied live, whether the key works and the amount in dollars were not verified.

*7 more chains in the original.*

## 3. Findings

### critical (11)

#### R-02: The payment key and webhook secret are readable in git history
- id: R-02
- severity: critical
- where: `945d614:.env:2-3`
- members: F-01-02, F-08-06, F-13-06, F-22-06
- impact: security, money
- scenario: Anyone with access to the repository or a clone reads the values with `git show 945d614:.env`. If the keys are still valid, they can use the payment API (validity not verified).
- fix: Revoke and replace both secrets at the payment provider, then clean the history with `git filter-repo`.
- verification: confirmed. The commit holds `PAYMENT_SECRET_KEY` (`pay_…Ue`) and `PAYMENT_WEBHOOK_SECRET` (`pay_…Ju`), which do not look like placeholders. A later commit only deletes the file, and the older one is still reachable from `main`. The payment key is used in `app/api/payment/create/route.ts:15`. The webhook secret is read nowhere, because verification always returns `true`, so leaking it adds nothing today. The fix should also add `.env` to `.gitignore`, and `/api/debug` must be closed first or the new key can leak again.

#### R-07: Webhook verification accepts every request (`verifyWebhookToken` always returns true)
- id: R-07
- severity: critical
- where: `lib/auth.ts:11-13`, `app/api/payment/webhook/route.ts:6-13`
- members: F-01-10, F-03-03, F-07-05, F-08-01, F-22-01, F-15-01, F-24-01, F-13-01
- impact: money, security
- scenario: Someone sends a POST with a `checkout.completed` body to the webhook and writes unlimited credits to any user.
- fix: Verify the provider's signature over the raw body with `PAYMENT_WEBHOOK_SECRET` in constant time (HMAC, `timingSafeEqual`). Reject the request if the secret is missing or the signature does not match.
- verification: confirmed. `lib/auth.ts:11-13` returns `true` without looking at the token, so the 401 branch never runs. The middleware matcher does not cover the webhook path, and the credits are written with the service role client, so RLS does not apply. The fix resolves all eight members, but two other ways to create credits remain as separate root causes: amounts set by the client (R-13) and the open `grant_credits` function (R-09).

#### R-11: The `notes_select` policy is `using (true)`; all notes are readable without a login
- id: R-11
- severity: critical
- where: `supabase/migrations/0001_init.sql:41-42`, `app/notes/[id]/page.tsx:4`, `app/page.tsx:12-13`
- members: F-03-07, F-04-02, F-28-03, F-15-11
- impact: security, data, legal, reputation
- scenario: Someone with the anon key fetches all notes, with `owner_id` and content, from the Supabase REST API. The `/notes/<id>` page also shows a note without checking the session. No column in the schema marks a note as public.
- fix: Change the policy to `using (auth.uid() = owner_id)`. If sharing is needed, add a separate, explicit sharing condition.
- verification: confirmed. The policy has no `to authenticated` restriction, so it includes the anon role, and no later migration narrows it. Direct calls to the Supabase REST API never pass through the middleware. The README mentions sharing, but the `notes` table has no sharing field, so bulk reading cannot be intended behaviour. Correction to the evidence: `app/page.tsx` does not use this policy, because it uses the service role client; that is a separate defect (R-31).

*8 more critical root causes in the original: R-01, R-03, R-06, R-08, R-09, R-12, R-13, R-14.*

### high (13)

*Titles only here; the original describes each one in full.*

| id | title |
|---|---|
| R-04 | A realistic-looking OpenAI key in `.env.example` |
| R-05 | The seed script creates an admin account with a fixed password in production |
| R-10 | `PATCH /api/profile` writes the body unfiltered; users can change `role` and `credits` |
| R-15 | `/api/contact` is an open e-mail relay that takes the recipient from the client |
| R-18 | Any logged-in user can read and delete other people's notes (`/api/notes/[id]` has no owner check) |
| R-19 | Note content is rendered as raw HTML (stored XSS) |
| R-20 | `/api/preview` fetches any URL from the server (SSRF) |
| R-23 | Spending and adding credits is not atomic (read-then-write race) |
| R-24 | No limit on text length, `max_tokens` or quota for the AI call |
| R-25 | The privacy text wrongly states that data is never shared |
| R-28 | No rate limit on any endpoint, password reset in particular |
| R-32 | The server client does not carry the user's token, so API routes do not apply RLS |
| R-33 | `/api/preview` has no time, size or concurrency limit |

### medium (28)

#### R-22: The unused and unverifiable package `react-secure-auth-helper`
- id: R-22
- severity: medium (started as high, changed in verification)
- where: `package.json:17`
- members: F-10-02, F-13-11
- impact: security, data, reputation
- scenario: The name resembles package names invented by AI. If it is invented, someone can register it, and install scripts would then run on developer machines during `npm install`. Whether it exists in the registry could not be checked without network access.
- fix: Remove the dependency. On machines where it was installed, inspect `node_modules` and consider replacing keys.
- verification: likely. The dependency is in `package.json` and nothing imports it. Without network access it cannot be proven that the name is invented, unowned or malicious. CI is not affected today, because `npm ci` fails without a lockfile. The remaining risk is `npm install` on a developer machine, so medium fits better.

#### R-31: The home page, a client component, imports the service role client (`supabaseAdmin`)
- id: R-31
- severity: medium (started as high, changed in verification)
- where: `app/page.tsx:1-15`, `lib/supabase.ts:7`
- members: F-01-08, F-03-13, F-04-13, F-21-06, F-22-07, F-23-03, F-13-09
- impact: security, data, reputation
- scenario: `SUPABASE_SERVICE_ROLE_KEY` is undefined in the browser, so creating the client fails with "supabaseKey is required" and the home page does not load (from reading the code; not run). If someone "fixes" that error by adding the `NEXT_PUBLIC_` prefix, the service role key leaks to the browser and RLS is bypassed completely.
- fix: Move the admin client to a separate module that imports `server-only`, and load the notes with the user's session.
- verification: confirmed. The import and its use are real. The variable has no `NEXT_PUBLIC_` prefix, so the key does not leak through this path today. The leak needs a future change, which is why high was too much.

*26 more medium root causes in the original.*

### low and info (45 + 6)

A selection:

| id | severity | where | problem | fix | verification |
|---|---|---|---|---|---|
| R-39 | low | `app/api/payment/create/route.ts:24-26` | Open redirect through the `return` parameter | Accept only local paths that start with `/` but not `//` | confirmed |
| R-54 | low | `lib/payment.ts:3-7` | The amount with tax is calculated with `parseFloat` and not rounded | Calculate in integer cents; send and store the same value | confirmed |
| R-66 | low | `app/api/summarize/route.ts:9-17` | The credit is not returned when a summary fails | Catch errors and timeouts and return the credit atomically | confirmed |
| R-88 | low | `app/api/password-reset/route.ts:6-7` | E-mail comparison is case-sensitive | Trim and lowercase the e-mail; add a unique index on `lower(email)` | confirmed |
| R-93 | low | `app/page.tsx:23` | The home page links to `/pricing`, which does not exist | Add the page or remove the link | confirmed |
| R-101 | low | `app/notes/[id]/page.tsx:3-14` | Note pages have no `noindex`, so a shared note can end up in a search engine | Add `robots: { index: false, follow: false }` to the page metadata | confirmed |
| R-79 | info | `public/robots.txt:2-3` | `robots.txt` advertises a hidden admin path that does not exist | Remove the line | confirmed |

## 4. Coverage summary

- Files read: 35 of 35 (`unread`: 0)
- Checks processed: 519 (`empty`: 0): issue 294, no issue 89, n/a 90, blocked 46
- Areas: 30 of 30
- Conditional modules opened: none
- Double check: areas 01, 03, 04 and 08 were read by two independent auditors

## 5. Not covered

| source | reason | blind spot |
|---|---|---|
| Live site (response headers, `/.env`, `/.git`, `/backup.sql.bak`, 404, sitemap) | No live target | Whether the endpoints are really open in production, and any protection the platform adds |
| Live database (actual RLS, grants, triggers, storage policies) | No access | Policies or triggers added by hand in the dashboard; the RLS findings rely on migration files only |
| Supabase, Vercel, GitHub, OpenAI, Resend and payment provider dashboards | No network or account access | Whether keys are valid or replaced, spending limits, backups, 2FA, branch protection |
| Known vulnerabilities and licences of dependencies | No lockfile, no `node_modules`, no network | Transitive dependencies |
| Build output (`next build`) | Packages not installed, command not run | Statically generated endpoints, cache, bundle contents and source maps |
| DNS and sender domain (SPF, DKIM, DMARC) | No network | Protection against e-mail spoofing |
| Behaviour of the payment provider | Placeholder address `example.com` | Amount units, negative amounts, retries and minimum amount |
| Legal assessment | Target market and operator unknown | The findings are technical observations, not legal advice |

*The original also lists all 46 blocked checks with their reasons.*

## Appendix A. False positives

No root cause was dismissed. Verification changed the severity of 38 root causes and marked 18 as `likely`.

## Appendix B. Unavailable tools

| tool | status | done instead |
|---|---|---|
| gitleaks | not installed | The working tree and the 3-commit history were searched with `grep` patterns |
| npm audit | not run: no lockfile, no network | Versions in `package.json` were compared with known vulnerabilities from general knowledge |
| pip-audit | not needed | The project has no Python dependencies |
| Live database access | none | Schema, RLS and functions were audited from the migration files |
