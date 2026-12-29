---
area: 10
title: Dependencies
model: sonnet
double_check: false
quick_mode: false
---
# 10 — Dependencies

## Purpose
Verifies the supply chain of the app: known vulnerabilities, invented or typosquatted packages, risky install scripts, unpinned sources, CI actions and CDN scripts. AI coding tools sometimes add packages that do not exist or have look-alike names, and a malicious package runs with the same access as your code.

## Where to look
- `package.json`, lockfiles (`package-lock.json`, `pnpm-lock.yaml`, `yarn.lock`), `requirements.txt`, `pyproject.toml`, `Pipfile`, `go.mod`, `Cargo.toml`
- CI workflow files (`.github/workflows/`), Dockerfiles and compose files
- HTML templates and layouts that load scripts or styles from a CDN
- Vendored or copied third-party code directories
- Framework version declarations

## Checks
- [ ] C-10-01 Known vulnerabilities (`npm audit --json`, `pnpm audit`, `pip-audit`, `cargo audit`; if unavailable assess versions by hand)
- [ ] C-10-02 Packages that do not exist, are made up, or have names very similar to a popular package (verify each dependency exists in the registry and check its age)
- [ ] C-10-03 Is there a lockfile, is it committed, does it match `package.json`
- [ ] C-10-04 Install scripts (`preinstall`, `postinstall`) and suspicious contents
- [ ] C-10-05 Dependencies installed from a git URL, a tarball or an unpinned (`*`, `latest`) version
- [ ] C-10-06 Abandoned/archived packages, critical packages with a single maintainer
- [ ] C-10-07 Known critical vulnerabilities in the framework itself (version of Next.js, React, Django etc.)
- [ ] C-10-08 Are CI actions pinned to a tag or to a SHA; permissions of third-party actions
- [ ] C-10-09 Unused dependencies, and dev dependencies entering the production bundle
- [ ] C-10-10 Scripts loaded from a CDN: is the version pinned, is integrity (SRI) present
- [ ] C-10-11 Docker base image: tag, age, running as root
- [ ] C-10-12 Third-party code copied into the repo (vendored files that are never updated)
- [ ] C-10-13 Do CI workflows use `pull_request_target`, expose secrets to forks, or give the default `GITHUB_TOKEN` write permissions (`permissions:` not restricted)
- [ ] C-10-14 Is a private registry or scope configured, and are internal package names claimable on the public registry (dependency confusion); do `.npmrc` or `pip.conf` files contain tokens
- [ ] C-10-15 Are packages installed with `curl | sh`, `npx` of unpinned remote packages, or `pip install` from unverified indexes in scripts, Dockerfiles or docs
- [ ] C-10-16 Are there multiple versions of the same security-critical package (auth, crypto, JWT, ORM) or deprecated packages with known successors
- [ ] C-10-17 Is automated dependency update tooling (Dependabot, Renovate) or a regular audit step configured; how old are the major framework versions
- [ ] C-10-18 Do MCP servers, editor extensions, browser extensions or AI-tool plugins configured in the repo (`.mcp.json`, `.cursor/`, `.claude/`) run unpinned third-party code with broad access

## Suspicious patterns
- `"(preinstall|install|postinstall|prepare)"\s*:`
- `"[^"]+"\s*:\s*"(\*|latest|git\+|git://|github:|https?://[^"]+\.tgz)`
- `uses:\s*[^@\s]+@(main|master|v?[0-9]+)\s*$`
- `pull_request_target`
- `<script[^>]+src=["']https?://` — then confirm each match has an integrity= attribute
- `curl[^|]*\|\s*(sudo\s+)?(ba)?sh|wget[^|]*\|\s*(ba)?sh`
- `^FROM\s+[a-z0-9./_-]+(:[a-z0-9._-]+)?(\s+AS\s+\S+)?\s*$`
- `^USER\s+root|^\s*USER\s+0\b`
- `//registry\.npmjs\.org/:_authToken|_auth\s*=|index-url\s*=.*:.*@`
- `--(index-url|extra-index-url)`

## Live checks
None

## Not a finding
- Vulnerabilities that exist only in dev-only tooling that never ships or runs on user data, and have no exploitable path (report as info at most)
- Integrity hashes and resolved URLs inside lockfiles
- Pinned-by-tag first-party actions (`actions/checkout@v4`) are low risk compared with third-party actions; report only as low/info
- Caret/tilde version ranges (`^1.2.3`) in `package.json` when a committed lockfile pins exact versions
