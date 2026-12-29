---
area: 29
title: Consistency
model: sonnet
double_check: false
quick_mode: false
---
# 29 — Consistency

## Purpose
Verifies that the parts of the project agree with each other: env variables, docs, types, schema, client and server contracts, migrations, UI text, legal text, config files, translations and versions. Mismatches are not exploits by themselves, but they cause broken deployments, silent failures and wrong promises to users, and they often mark where a recent change was left half done.

## Where to look
- Env variable reads in code versus `.env.example` and deployment configuration
- README and docs setup instructions versus actual files and scripts
- Type definitions versus the database schema/migrations
- Client API calls versus server route definitions
- Client and server validation code
- Migration directory
- UI strings versus constants and config in code; legal pages
- Lockfiles, tool configuration files, translation files, version/changelog files

## Checks
- [ ] C-29-01 Is every env variable read in code present in `.env.example`; is any variable there unused
- [ ] C-29-02 Do the setup steps in the README/docs match the real files and scripts
- [ ] C-29-03 Do type definitions match the database schema
- [ ] C-29-04 Do the endpoints the client calls exist on the server; do parameter names match
- [ ] C-29-05 Are client and server validation rules the same
- [ ] C-29-06 Gaps and collisions in migration order and numbering
- [ ] C-29-07 Do UI texts (price, limit, feature) match the values in code
- [ ] C-29-08 Are the company name, address, date and email in legal texts consistent
- [ ] C-29-09 Package manager confusion (more than one lockfile)
- [ ] C-29-10 Contradictions between configuration files (two separate ESLint/TS/Next settings)
- [ ] C-29-11 Missing keys in translation files
- [ ] C-29-12 Consistency of the version number, the changelog and the deployed version
- [ ] C-29-13 Do the roles, plan names, status values and enum members used in code, database constraints and UI agree (for example a status written by the server that the database check constraint or the UI does not know)
- [ ] C-29-14 Do the HTTP methods, status codes and response shapes returned by the server match what the client and the API documentation expect
- [ ] C-29-15 Do privacy policy, terms and cookie banner statements match what the code actually does (data collected, third parties used, retention stated); cross-reference area 09
- [ ] C-29-16 Do feature descriptions, pricing limits or security claims in marketing copy match enforced limits in code (for example "unlimited", "end-to-end encrypted", "free forever")
- [ ] C-29-17 Do runtime and tool versions agree across `package.json` `engines`, `.nvmrc`, Dockerfile, CI and the hosting platform settings
- [ ] C-29-18 When an API response, webhook payload or stored data format changes, do clients already in use (installed mobile apps, open tabs, external integrations) keep working through versioning or additive changes

## Suspicious patterns
- `(process\.env\.|import\.meta\.env\.|os\.environ(\.get)?[\[(]|getenv\()[A-Z_a-z0-9'"]+`
- `(package-lock\.json|yarn\.lock|pnpm-lock\.yaml|bun\.lockb|bun\.lock)`
- `(TODO|FIXME|XXX|HACK)`
- `(unlimited|free forever|end-to-end|military[- ]grade|100%[[:space:]]*(secure|safe)|bank[- ]level)`
- `` (fetch|axios\.(get|post|put|delete|patch))\([[:space:]]*['"`]/api/[A-Za-z0-9/_-]+ ``
- `(Copyright|\(c\))[[:space:]]*(c|C)?[[:space:]]*[0-9]{4}`

## Live checks
- None

## Not a finding
- Optional variables that are documented as optional and have safe defaults
- Intentional differences between client and server validation where the server is stricter
- Lockfiles for a separate sub-project in a monorepo, each with its own package manager boundary
- Minor wording differences between marketing copy and code that do not change a price, limit or promise
- Unused variables in `.env.example` that are explicitly commented as reserved for a planned feature
