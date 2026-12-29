---
area: 21
title: Admin and internal tools
model: sonnet
double_check: false
quick_mode: false
---
# 21 — Admin and internal tools

## Purpose
Verifies that admin panels, back-office pages, developer consoles and maintenance endpoints are reachable only by the right people, are logged, and cannot be abused. Admin features concentrate power: one missing role check turns any visitor into an operator of the whole app.

## Where to look
- Routes, pages and API handlers under `admin`, `internal`, `dashboard`, `backoffice`, `staff`, `manage`
- Role/permission code: middleware, guards, policies, database role columns, seed files
- Development tools shipped with the app: database studio, queue dashboards, Swagger/OpenAPI UI, GraphQL playground, Storybook
- Feature-flag code and flag configuration
- Setup, install and migration scripts and their routes
- Admin export and bulk-operation code

## Checks
- [ ] C-21-01 List every admin/internal panel path; does each one pass a role check on the server
- [ ] C-21-02 How is an admin identified (hard-coded email list, client-side flag, database role)
- [ ] C-21-03 Default or hard-coded admin password, or an admin account created by a seed
- [ ] C-21-04 Impersonation ("log in as user") feature: who may use it, and is its use logged
- [ ] C-21-05 Developer tools left reachable (database studio, queue dashboard, Swagger, GraphQL playground, Storybook)
- [ ] C-21-06 Can feature flags be changed from the client
- [ ] C-21-07 Audit trail and undo for admin actions
- [ ] C-21-08 CSRF protection and rate limiting on admin endpoints
- [ ] C-21-09 Internal tools protected by a separate, weaker mechanism (basic auth password, secret URL)
- [ ] C-21-10 Bulk export and data dump endpoints
- [ ] C-21-11 Can maintenance/setup scripts be run in production (`/setup`, `/install`, `/migrate`)
- [ ] C-21-12 Is user-supplied content rendered unescaped in the admin panel (XSS aimed at admins)
- [ ] C-21-13 Is the admin check applied to the API/handler itself, not only hidden in the UI (a hidden menu item or a client-side route guard is not protection); cross-reference area 03 for the general authorization review
- [ ] C-21-14 Does a first-user-becomes-admin or self-assigned role path exist (signup with a `role` field, an open "claim admin" route, role taken from the request body or from token claims the user can edit)
- [ ] C-21-15 Do admin sessions get stronger treatment than user sessions (shorter lifetime, re-authentication for destructive actions, second factor if available)
- [ ] C-21-16 Do admin/internal routes appear in the sitemap, `robots.txt`, client bundle or public API schema, and are they guessable (`/admin`, `/_admin`, `/internal`, `/debug`)
- [ ] C-21-17 Are privileged service credentials (service-role keys, admin SDK) used by the admin code path scoped and kept out of code shared with normal user requests (cross-reference area 01)

## Suspicious patterns
- `` /(admin|internal|backoffice|staff|superuser)(/|['"`]) ``
- `(isAdmin|is_admin|isStaff|is_superuser|role)[[:space:]]*(===?|:|=)[[:space:]]*['"]?(admin|true|superadmin)`
- `` (ADMIN_EMAILS?|adminEmails?|admins)[[:space:]]*[:=][[:space:]]*([[`'"]|[A-Za-z0-9._+-]+@[A-Za-z0-9.-]+) ``
- `(impersonat|loginAs|login_as|sudo|actAs|becomeUser)[A-Za-z_]*`
- `(prisma studio|drizzle-kit studio|bull-board|swagger-ui|graphiql|playground|storybook|phpmyadmin|adminer)`
- `` /(setup|install|migrate|seed|reset|debug)(/|['"`]) ``

## Live checks
- On the confirmed site address, request `/admin`, `/api/admin`, `/swagger`, `/api-docs` and `/graphql` once each without credentials (GET/HEAD only) and record only the status code, never the body
- Static only: never attempt to log in, guess credentials or call a state-changing admin endpoint

## Not a finding
- Admin routes that are behind a verified server-side role check, even if the path name is predictable
- Developer tools (Storybook, API docs, studio) that are bound to localhost or run only in development builds and are excluded from the production build
- A role column read from the database on the server for the authenticated user
- An admin email allowlist read from a server-only environment variable and compared against a verified session identity
