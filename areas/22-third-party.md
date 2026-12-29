---
area: 22
title: Third-party integrations
model: sonnet
double_check: false
quick_mode: false
---
# 22 — Third-party integrations

## Purpose
Verifies how the app depends on outside services: what data is sent to them, how powerful the keys and tokens are, what happens when they fail, and whether the use respects their terms. Every integration is a trust boundary: an over-privileged key, an unverified callback or an unplanned outage becomes the app's own incident.

## Where to look
- SDK imports and HTTP calls to external hosts across the code
- `package.json` / `requirements.txt` for service SDKs
- Env variable names and `.env.example` (service keys)
- OAuth configuration: scopes, redirect URIs, token storage
- Webhook handlers and webhook registration code
- Script tags and tag-manager snippets in layouts/templates
- Provider dashboards the user can describe (key restrictions, quotas)

## Checks
- [ ] C-22-01 List every external service: purpose, data sent out, and the permission scope of the key used
- [ ] C-22-02 Are keys least-privilege (full-access where read-only would do, unrestricted keys)
- [ ] C-22-03 Are OAuth scopes broader than needed
- [ ] C-22-04 How are users' third-party tokens stored (encrypted or not)
- [ ] C-22-05 Is data coming back from an external service used without validation
- [ ] C-22-06 Use that violates the service's terms (scraping, resale, automation bans)
- [ ] C-22-07 Quotas and rate limits; behavior when they are exceeded
- [ ] C-22-08 What does the app do when a service is down
- [ ] C-22-09 Personal data sent to analytics/monitoring scripts
- [ ] C-22-10 Domain/IP restrictions on keys (maps, AI, email keys)
- [ ] C-22-11 Can users set webhook targets or callback URLs
- [ ] C-22-12 Integrations and keys that are no longer used but still authorized
- [ ] C-22-13 Are incoming webhooks from services verified (signature, timestamp, replay protection) before being trusted; cross-reference area 08 for payment webhooks
- [ ] C-22-14 Are outgoing calls to user-influenced URLs restricted against server-side request forgery (internal addresses, cloud metadata hosts, redirects)
- [ ] C-22-15 Are third-party responses and errors kept out of user-visible output and logs when they can contain keys, tokens or other users' data
- [ ] C-22-16 Are third-party SDK/script versions pinned, and is every script loaded from a third-party host justified (cross-reference area 10 for dependencies and area 23 for client scripts)
- [ ] C-22-17 Does every service credential belong to an account the project owner controls (not a former contractor's or a personal account), and can it be revoked quickly (ask the user; mark blocked if no answer)

## Suspicious patterns
- `(^|https?://|[^A-Za-z0-9_.-])([A-Za-z0-9-]+\.)*(googleapis|stripe|openai|anthropic|twilio|sendgrid|mailgun|slack|github|supabase|firebaseio|cloudinary|algolia)\.(com|io|co|net|org|dev|ai|app)`
- `` (scope|scopes)[[:space:]]*[:=][[:space:]]*[[`'"][^;]*(admin|write|full|all|repo|\*) ``
- `(googletagmanager|google-analytics|segment\.(com|io)|mixpanel|hotjar|fullstory|clarity\.ms|posthog|amplitude)`
- `(webhook|callback|redirect)_?(url|uri)?[[:space:]]*[:=].*(req|body|query|params|input)`
- `(access_token|refresh_token|oauth_token)[[:space:]]*[:=]`
- `(^|[^A-Za-z0-9_])(axios|got|ky|superagent|fetch)(\.[a-z]+)?\(|requests\.(get|post)\(|http\.request\(`

## Live checks
- None

## Not a finding
- Publishable keys that are public by design (map keys, Stripe `pk_`, analytics write keys) with restrictions in place (domain or referrer limits); a missing restriction is reported under this area
- A well-known SDK used as documented by its vendor
- Analytics scripts that receive no personal data and are covered by a consent mechanism where one is required
- An integration that is clearly disabled by configuration and whose key is not present in the repo or deployment
