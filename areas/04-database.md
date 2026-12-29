---
area: 4
title: Database
model: sonnet
double_check: true
quick_mode: true
---
# 04 — Database

## Purpose
Verifies that the database protects its own data: row-level security and grants are correct, privileged functions and views do not leak, storage buckets are scoped, and backups exist. With backend-as-a-service stacks (Supabase, Firebase) the database rules are the real access control, so a gap here exposes data directly to the internet.

## Where to look
- Migration files, schema dumps, seed files, `supabase/` and `prisma/` or `drizzle/` folders
- Row-level security policies, grants, functions, views and triggers
- Storage bucket definitions and storage policies
- Firebase `firestore.rules`, `storage.rules`, Realtime Database rules
- Database client setup and connection strings
- Live database metadata when read-only access is available (provider advisors, `pg_tables`, `information_schema`)

Judge policies, grants, functions and triggers by their LAST definition across all migrations, in file order. Before reporting one, search every later migration for its name: a later file may replace it, revoke it or grant it back.

## Checks
- [ ] C-04-01 Is RLS enabled on every table (live: `pg_tables.rowsecurity`; in migrations: `enable row level security`)
- [ ] C-04-02 Tables with RLS enabled but no policy, or with `using (true)`
- [ ] C-04-03 Read every policy: SELECT/INSERT/UPDATE/DELETE separately; is `with check` missing
- [ ] C-04-04 Grants given to the `anon` and `authenticated` roles (`information_schema.role_table_grants`)
- [ ] C-04-05 `security definer` functions: is `search_path` fixed, is there an authorization check inside, who can execute them
- [ ] C-04-06 Do views bypass RLS (`security_invoker`)
- [ ] C-04-07 Storage buckets: which are public, policy coverage, path guessability
- [ ] C-04-08 Is there a difference between the migration files and the live schema
- [ ] C-04-09 Who can read sensitive columns (password hash, token, national ID, phone, payment)
- [ ] C-04-10 Is there raw SQL concatenation / unparameterized queries
- [ ] C-04-11 Backups: are they on, how often, has a restore been tried
- [ ] C-04-12 Do foreign key, uniqueness and `not null` constraints protect the business rules
- [ ] C-04-13 Do realtime/subscription channels broadcast other people's rows
- [ ] C-04-14 What do the provider advisors say (e.g. Supabase advisors: security and performance)
- [ ] C-04-15 Is the connection string exposed directly to the internet; are IP restrictions and enforced SSL in place
- [ ] C-04-16 Firebase/Firestore/Realtime Database/Storage rules: any `allow read, write: if true`, rules that only check `request.auth != null`, or test-mode rules left with an expiry date
- [ ] C-04-17 Are `update` policies limited by column or trigger so that a user cannot change protected columns (role, plan, balance, `user_id`, `owner_id`) on their own row
- [ ] C-04-18 Can a user insert rows owned by someone else because `with check` does not tie `user_id` to `auth.uid()`
- [ ] C-04-19 Are database functions callable through the public API (`rpc`) that should be private, and are default `public` execute grants revoked
- [ ] C-04-20 Are there triggers, default values or extensions (e.g. `pg_net`, `http`, `dblink`) that can be abused, and does the app use the superuser/owner role at runtime instead of a least-privilege role

## Suspicious patterns
- `using\s*\(\s*true\s*\)|with check\s*\(\s*true\s*\)`
- `disable row level security`
- `grant\s+(all|select|insert|update|delete)\b.*\bto\s+(anon|public|authenticated)`
- `security definer`
- `allow\s+(read|write|read,\s*write)\s*:\s*if\s+true`
- `public\s*[:=]\s*true` near `bucket`
- `(query|execute|raw|\$queryRaw|\$executeRaw)\s*\(.*(\$\{|\+\s*[a-zA-Z_])`
- `\.rpc\(`
- `create (or replace )?view` without `security_invoker`

## Live checks
- If a read-only database tool or provider advisors are connected: list tables with `rowsecurity`, list policies, list `role_table_grants` for `anon` and `authenticated`, run the provider security advisors (read-only queries and listings only; no inserts, updates or migrations)
- If no read-only access exists, write "could not check" for live-only items and ask the user

## Not a finding
- Tables that are intentionally public-read (e.g. a public product catalog) with RLS enabled and a SELECT-only policy and no sensitive columns
- Internal tables with RLS enabled and no policy that are only accessed with the service key from the server, when the service key is not exposed (this is deny-by-default)
- Extensions and functions installed by the provider by default in their own schemas
- A policy, grant or function that a later migration replaces, or a revoked permission that a later migration grants back
- A backup dump without the scheduler or secret-store schema (e.g. `cron`, `vault`), when the migrations or a documented step recreate the jobs and keys
- Seed or example data in migrations that contains obviously fake values
