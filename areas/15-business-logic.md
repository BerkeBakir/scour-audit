---
area: 15
title: Business logic abuse
model: opus
double_check: false
quick_mode: false
---
# 15 — Business logic abuse

## Purpose
Verifies that the rules of the product (quotas, plans, trials, invites, rewards, state transitions) hold against a user who is actively trying to cheat them. These flaws pass every technical scan because each request is individually valid; only reasoning about what the app promises reveals them.

## Where to look
- Every place a limit, quota, plan, trial, credit, coupon, invite or reward is read or written
- Multi-step flows (checkout, onboarding, verification, approvals) and their final endpoints
- Status/state fields and the code that changes them
- Voting, rating, like and ranking code
- Profile, settings and metadata update endpoints
- Bulk, import and export endpoints
- The README, pricing page and UI text that describe what the app promises

## Checks
- [ ] C-15-01 List every limit (quota, plan limit, trial allowance): where is it enforced, on the client or on the server
- [ ] C-15-02 Exceeding limits with multiple accounts: e-mail aliases, disposable e-mail, sign-up without verification
- [ ] C-15-03 Invite/reward/coupon farming: self-invite, circular invites
- [ ] C-15-04 Skipping steps in multi-step flows (requesting the final endpoint directly)
- [ ] C-15-05 State machine: invalid transitions (approving a cancelled order)
- [ ] C-15-06 Exceeding a limit by repeating the same request concurrently
- [ ] C-15-07 Do time-based checks trust the client clock
- [ ] C-15-08 Manipulation of votes, likes, scores and rankings
- [ ] C-15-09 Fields through which a user can grant themselves privileges (profile field, metadata)
- [ ] C-15-10 Free access to a paid feature: is there a plan check when the endpoint is called directly
- [ ] C-15-11 Bypassing controls through bulk operations and import endpoints
- [ ] C-15-12 Scenarios that break the app's core promise: for every main feature, write "how would a malicious user exploit this"
- [ ] C-15-13 Are prices, totals, discounts, quantities and currency computed on the server; can negative, zero, fractional or huge values be submitted (see area 08 for payment handling)
- [ ] C-15-14 Is a trial, coupon, refund or free credit single-use per person, and can it be re-claimed after cancel, delete-and-re-register or a plan downgrade/upgrade cycle
- [ ] C-15-15 Do rate- or quota-based limits reset in a way the user controls (changing timezone, deleting and recreating the resource, switching organization)
- [ ] C-15-16 Can a user act on behalf of others through features that look harmless: share links, comments, mentions, public profiles, referral codes used as identifiers
- [ ] C-15-17 Do users get a way to enumerate or scrape the entire dataset through search, autocomplete, export or pagination parameters beyond what the product intends

## Suspicious patterns
- `\b(quota|limit|credits?|balance|remaining|usage)\s*(\+|-)?=`
- `\b(price|amount|total|discount|quantity|qty)\s*[:=]\s*(req|body|data|input|formData|params)`
- `\b(coupon|promo|voucher|referral|invite)[A-Za-z_]*\b`
- `\b(trial|free_tier|freeTier|isPremium|is_premium|plan)\b`
- `\bstatus\s*[:=]\s*['"](approved|paid|completed|active|cancelled|refunded)['"]`
- `\b(Date\.now\(\)|new Date\([^)]*(req|body|data|input)[^)]*\))`
- `(likes?|votes?|score|rating|rank)\s*(\+\+|\+=|=\s*[A-Za-z_.]+\s*\+)`
- `\b(bulk|import|batch|upload)[A-Za-z_]*\b`
- `localStorage\.(getItem|setItem)\(\s*['"][^'"]*(credits?|plan|trial|limit|count)`
- `\b(role|plan|isAdmin|is_admin|credits?)\b\s*:\s*(user|profile|metadata)`

## Live checks
None

## Not a finding
- A client-side limit that is also enforced on the server (the client check is only a convenience)
- Generous limits that are a deliberate product decision and documented as such
- Missing protection against multi-account abuse on a free, no-cost feature with no per-user allowance
- State transitions that are unusual but harmless and reversible, with no effect on money, access or other users
- Public vote or like counters on a project that explicitly makes no integrity promise (e.g. a hobby poll)
