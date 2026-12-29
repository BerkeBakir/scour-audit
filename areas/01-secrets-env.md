---
area: 1
title: Secrets and env
model: sonnet
double_check: true
quick_mode: true
---
# 01 — Secrets and env

## Purpose
Verifies that secret values such as API keys, database passwords and signing secrets do not leak into the code, the git history, the client bundle or the logs. A single leaked live key exposes all data and the bill to an attacker.

## Where to look
- All source files, configuration files, `.env*`, `*.example`
- The entire git history (all branches, deleted files)
- Build output and client bundles (`.next/static`, `dist/`), source maps
- Docs, notes, CI files, AI tool settings (`.claude/`, `.cursor/`, `.mcp.json`)
- JS files served by the live site

## Checks
- [ ] C-01-01 Is there a hard-coded key, token, password or connection string in the source code
- [ ] C-01-02 Are `.env*` files listed in `.gitignore` and were they never committed (`git log --all --diff-filter=A --name-only -- '.env*'`)
- [ ] C-01-03 Is there a secret in the git history that was deleted later (if gitleaks is available run `gitleaks detect --no-banner --redact`; otherwise search `git log --all -p` for the patterns)
- [ ] C-01-04 Is a value that must stay secret carried through client-exposed prefixes (`NEXT_PUBLIC_`, `VITE_`, `EXPO_PUBLIC_`, `REACT_APP_`)
- [ ] C-01-05 Is a server key (e.g. Supabase `service_role`, Stripe secret) imported from a client component or from a module that enters the client bundle
- [ ] C-01-06 Do secrets appear in the build output or in source maps
- [ ] C-01-07 Are secrets or env values written to logs, error messages or API responses
- [ ] C-01-08 Does `.env.example` contain real values
- [ ] C-01-09 Are there pasted keys in docs, the README, or handoff/notes files
- [ ] C-01-10 Are there plain-text tokens in CI files and AI tool settings
- [ ] C-01-11 Do test, seed and fixture files use real (live) keys
- [ ] C-01-12 Is the same secret shared across environments (development/production); is there any sign of key rotation
- [ ] C-01-13 For every env variable in use: where is it read, on the server or the client, and does the app fail safely when it is missing
- [ ] C-01-14 Do deployment config files (`vercel.json`, `netlify.toml`, `firebase.json`, `docker-compose.yml`, Dockerfile `ENV`/`ARG`/`COPY .env`) embed secret values or bake `.env` into an image
- [ ] C-01-15 Are secrets present in notebooks (`.ipynb` outputs), Postman/Insomnia exports, HAR files, or database dumps and backup files in the repo
- [ ] C-01-16 Does the app expose a debug/config/env dump route or print `process.env` / `os.environ` anywhere reachable by users
- [ ] C-01-17 Is a Firebase/Google service-account JSON, Apple/Android signing keystore or any `.pem`/`.p12` file committed or included in the build

## Suspicious patterns
- `(sk|pk|rk)_(live|test)_[0-9a-zA-Z]{16,}`
- `eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.`
- `AKIA[0-9A-Z]{16}`
- `AIza[0-9A-Za-z_-]{35}`
- `-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----`
- `(postgres|postgresql|mongodb(\+srv)?|mysql|redis)://[^:\s]+:[^@\s]+@`
- `(api[_-]?key|secret|token|password|passwd)\s*[:=]\s*['"][^'"]{8,}['"]`
- `service_role`
- `ghp_[0-9A-Za-z]{36}|github_pat_[0-9A-Za-z_]{40,}`
- `xox[baprs]-[0-9A-Za-z-]{10,}`

## Live checks
- On the confirmed site address, requests to `/.env`, `/.env.local` and `/.git/config` return 404/403 (GET only, each once). Record only the status code; never read, store or quote the response body.
- Search the JS files loaded by the home page for the patterns above

## Not a finding
- Keys that are public by design (Supabase `anon`/publishable key, Stripe `pk_`, map keys) are a finding only if their restrictions (RLS, domain restriction) are missing, and then it is written under the relevant area
- Obvious placeholders (`your-key-here`, `xxx`, `changeme`)
- Integrity hashes in lockfiles
- Clearly documented dummy credentials for a local-only dev container (e.g. `postgres:postgres@localhost`) that are not reused elsewhere
- Example e-mail addresses and accounts in documentation, templates or tests that are not real (check before calling them personal data)
