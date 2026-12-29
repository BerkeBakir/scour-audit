---
area: 13
title: Vibecoding leftovers
model: sonnet
double_check: false
quick_mode: false
---
# 13 — Vibecoding leftovers

## Purpose
Finds what hurried or AI-assisted development leaves behind: unfinished markers, mock data on live paths, disabled checks, swallowed errors, silenced types, fake tests and features that exist only on paper. These leftovers hide real defects and often mark the exact places where security or correctness was skipped.

## Where to look
- All source files, including tests, scripts and seed files
- Comments and string literals
- README, docs and UI text that describe features
- Lint, TypeScript and test configuration files
- Unused-file candidates (components, routes, tables, env variables referenced nowhere)

## Checks
- [ ] C-13-01 Every line containing `TODO`, `FIXME`, `HACK`, `XXX`, `temporary`, `for now` (or the equivalent in the project's language)
- [ ] C-13-02 Mock/sample data on a live code path (`mock`, `dummy`, `fake`, `lorem`, `test@`, `example.com`, `John Doe`)
- [ ] C-13-03 Disabled checks: commented-out auth, `if (true)`, `return true // TODO`, `skipAuth`, `disable`
- [ ] C-13-04 Swallowed errors: empty `catch`, a `catch` that only does `console.log`, `except: pass`
- [ ] C-13-05 Type and lint suppressions: `any`, `@ts-ignore`, `@ts-nocheck`, `eslint-disable`, `# type: ignore`, `# noqa`
- [ ] C-13-06 Tests that verify nothing (`expect(true)`, no assertions, `.skip`, `.only`)
- [ ] C-13-07 Fake implementations: functions that return a constant or report "success" without doing the work
- [ ] C-13-08 Hard-coded test IDs, passwords, user IDs and `localhost` addresses
- [ ] C-13-09 Diverged copies of the same logic (fixed in one place, still broken in another)
- [ ] C-13-10 Unused files, components, endpoints, tables and env variables
- [ ] C-13-11 Sensitive data printed with `console.log`/`print`
- [ ] C-13-12 AI traces: "As an AI", half-finished `// ... rest of the code`, `// existing code here`, calls to functions/APIs that do not exist
- [ ] C-13-13 Documented but unimplemented features (README or UI exists, no backend)
- [ ] C-13-14 Debug switches and backdoors left in: `debug=true`, `?admin=1`, magic headers, master passwords, dev-only routes reachable in production
- [ ] C-13-15 Imports of packages that are not declared, or declared packages that look hallucinated or typo-squatted (cross-check with area 10)
- [ ] C-13-16 Build/CI settings that hide failures: `ignoreBuildErrors`, `continue-on-error: true`, `--no-verify`, `|| true` on test or lint steps

## Suspicious patterns
- `\b(TODO|FIXME|HACK|XXX)\b`
- `\b(temporary|temporarily|for now|quick fix|workaround)\b`
- `\b(mock|dummy|fake|lorem ipsum|John Doe|Jane Doe)\b`
- `catch\s*(\([^)]*\))?\s*\{\s*\}`
- `except(\s+[A-Za-z_.]+)?\s*:\s*pass\b`
- `@ts-(ignore|nocheck|expect-error)|eslint-disable|#\s*type:\s*ignore|#\s*noqa`
- `\b(expect\(true\)|it\.skip|test\.skip|describe\.skip|it\.only|test\.only|describe\.only)`
- `(skipAuth|bypassAuth|disableAuth|if\s*\(\s*true\s*\)|return\s+true\s*;?\s*//)`
- `(rest of (the )?code|existing code (here|goes here)|As an AI|implementation (goes )?here|your code here)`
- `console\.(log|debug)\([^)]*(password|token|secret|apiKey|api_key|authorization)`
- `ignoreBuildErrors|continue-on-error:\s*true|--no-verify`

## Live checks
None

## Not a finding
- `TODO` comments that reference a tracked issue and describe a non-security, non-correctness improvement (still list them in the check result, but do not raise a finding)
- `any`, `@ts-ignore` or `eslint-disable` with an explaining comment at a genuine third-party typing gap
- Mock and fake data inside test, story, fixture or seed files that are not shipped or run in production
- `.skip` tests with a documented reason and a tracked issue
- `console.log` of non-sensitive diagnostics in development-only code paths
