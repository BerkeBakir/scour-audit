---
area: 3
title: Authorization
model: opus
double_check: true
quick_mode: true
---
# 03 — Authorization

## Purpose
Verifies that every endpoint, action and data path checks who is allowed to do what, on the server. Broken authorization (IDOR, missing role checks, client-trusted roles) is among the most common critical flaws in vibe-coded apps and lets one user read or change another user's data.

## Where to look
- The inventory of every API route, server action, RPC function, GraphQL resolver and page that loads data
- Middleware/proxy files and their matchers
- Role, plan and permission fields in the schema and every place they are written
- Admin pages and endpoints
- Code that uses a service/admin key that bypasses database-level rules
- Multi-tenant queries (organization, workspace, team identifiers)

## Checks
- [ ] C-03-01 For EVERY endpoint and server action in the inventory: who can call it and where the check is — output as a table
- [ ] C-03-02 Wherever a record is returned or changed by an identifier parameter (id, userId, slug), is there an ownership check (IDOR)
- [ ] C-03-03 Does role/permission information come from the client (body, header, cookie, localStorage)
- [ ] C-03-04 Is the permission check only in the UI (hidden buttons, client-side redirect)
- [ ] C-03-05 Can a user update their own role, plan or credit (mass assignment, profile update endpoint)
- [ ] C-03-06 Do admin paths and endpoints pass a role check on the server
- [ ] C-03-07 In a multi-tenant setup, is every query scoped by the tenant identifier
- [ ] C-03-08 Are there paths the middleware matcher does not cover (outside `matcher`, static-extension tricks, case differences, trailing `/`)
- [ ] C-03-09 Is there a manual permission check on every query made with the service key (which bypasses RLS)
- [ ] C-03-10 Do list endpoints return other people's records or hidden fields
- [ ] C-03-11 Is there an extra check on destructive operations such as delete, export and invite
- [ ] C-03-12 Does the old token of a user whose permission was lowered or who was deleted keep working
- [ ] C-03-13 Is there a side path that bypasses the check through GraphQL/RPC/database functions
- [ ] C-03-14 Is each Next.js server action and route handler authorized individually, rather than relying on the page or layout that renders it
- [ ] C-03-15 Are object identifiers guessable (sequential integers), including file and storage paths, where unguessable IDs or ownership checks are needed
- [ ] C-03-16 Inside teams/organizations, can a member invite, promote themselves, transfer ownership or remove an owner without the right role
- [ ] C-03-17 Do webhooks, cron routes and internal endpoints accept calls without a secret, so that any internet user can act as the system
- [ ] C-03-18 Do `GET` endpoints change state, or do HTTP method differences bypass checks applied only to `POST`

## Suspicious patterns
- `req\.(body|query|params)\.(userId|user_id|ownerId|role|isAdmin|plan)`
- `(isAdmin|is_admin|role|plan|credits?)\s*[:=]\s*(req|body|data|input|formData)`
- `findUnique\(\{\s*where:\s*\{\s*id\b`
- `\.from\(['"][a-z_]+['"]\)\.(select|update|delete)\(`
- `SUPABASE_SERVICE_ROLE_KEY|service_role|createAdminClient`
- `matcher\s*:\s*\[`
- `localStorage\.(getItem|setItem)\(\s*['"](role|isAdmin|user|plan)`
- `['"]use server['"]`
- `Object\.assign\(|\.\.\.(req\.body|body|input)`

## Live checks
- On the confirmed site address, request each admin-looking path (`/admin`, `/dashboard/admin`, `/api/admin`) without credentials and record the status code (GET only, each once)
- Request one obviously protected API path without credentials and confirm it returns 401/403 and not data (GET only)

## Not a finding
- Public endpoints that intentionally return public data (marketing pages, public listings) and carry no private fields
- Checks enforced centrally in a middleware or a database policy that you have verified covers the route
- Sequential IDs on records that are public by design and have no sensitive fields
- Admin-looking routes that are plain 404 pages or redirect to login without returning data
