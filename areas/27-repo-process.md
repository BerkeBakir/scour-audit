---
area: 27
title: Repo and process hygiene
model: sonnet
double_check: false
quick_mode: false
---
# 27 — Repo and process hygiene

## Purpose
Verifies how the code is stored, reviewed, built and shipped: repository visibility, branch protection, CI secrets and workflow injection, deployment credentials, AI tool configuration and rollback ability. The delivery pipeline is part of the attack surface: whoever controls the repo or CI controls production.

## Where to look
- Repository settings and metadata (`gh repo view --json visibility`, branch protection, collaborators) when the CLI is available
- `.github/workflows/*`, other CI configuration, deployment configuration
- `.gitignore`, repo file listing, large files, git history
- AI tool files: `.claude/`, `.cursor/`, `.mcp.json`, `CLAUDE.md`, `AGENTS.md`
- Preview/staging environment configuration
- Release, tagging and rollback notes

## Checks
- [ ] C-27-01 Is the repository public; does it contain anything that should not be public (`gh repo view --json visibility`)
- [ ] C-27-02 Protection on the main branch, required reviews, force push
- [ ] C-27-03 CI secrets: scope, access from fork PRs, printing to logs
- [ ] C-27-04 Injection in CI workflows (`${{ github.event.* }}` inside shell steps), `pull_request_target`
- [ ] C-27-05 Keys and accounts with deploy power; two-factor authentication (ask the user; mark blocked if no answer)
- [ ] C-27-06 Does the preview environment use the live database/keys
- [ ] C-27-07 AI tool files (`.claude/`, `.cursor/`, `.mcp.json`, `CLAUDE.md`, `AGENTS.md`): tokens, broad permissions, instructions open to injection
- [ ] C-27-08 `.gitignore` coverage: env, keys, database dumps, build output
- [ ] C-27-09 Large binaries, database dumps or user data in the repo
- [ ] C-27-10 Access of former contributors, deploy keys
- [ ] C-27-11 Do tests and lint run in CI, and can a failing build still be merged
- [ ] C-27-12 Version tagging, rollback path, and knowing which commit is live
- [ ] C-27-13 Are third-party GitHub Actions pinned to a commit SHA or trusted owner and given minimal `permissions:` for the workflow token (cross-reference area 10 for supply chain)
- [ ] C-27-14 Does CI deploy from branches or tags that anyone with write access can push, with no approval gate for production
- [ ] C-27-15 Are there self-hosted runners, long-lived cloud credentials in CI instead of short-lived OIDC federation, or deploy tokens with broader scope than the job needs
- [ ] C-27-16 Does the repo contain a security contact or process (`SECURITY.md`), automated dependency/secret scanning enabled (Dependabot, secret scanning, push protection), and a `CODEOWNERS` for sensitive paths
- [ ] C-27-17 Are secrets, tokens or personal data present in commit messages, pull request descriptions, issues or build artifacts attached to CI runs (cross-reference area 01 for history scanning)

## Suspicious patterns
- `pull_request_target`
- `\$\{\{[[:space:]]*github\.(event\.(issue|pull_request|comment|head_commit|review|workflow_run)[A-Za-z_.]*(title|body|message|ref|label|name)|head_ref|event\.inputs)`
- `uses:[[:space:]]*[A-Za-z0-9_./-]+@(main|master|latest|v[0-9]+)[[:space:]]*$`
- `permissions:[[:space:]]*(write-all|\{\})|contents:[[:space:]]*write|id-token:[[:space:]]*write`
- `(enableAllProjectMcpServers|dangerously-skip-permissions|bypassPermissions|"Bash\(\*\)"|"allow"[[:space:]]*:[[:space:]]*\[[[:space:]]*"\*")`
- `(--no-verify|git push[^#]*--force|continue-on-error:[[:space:]]*true)`

## Live checks
- None

## Not a finding
- A public repository whose content is meant to be open source and contains no secrets, private data or internal-only documents
- Branch protection that is absent on a solo-developer hobby repository with no deploy automation, noted as info at most
- `pull_request_target` workflows that never check out or execute code from the pull request and use no secrets
- Actions pinned to a version tag from the repository's own organization or a first-party vendor
- Permission allowlists in AI tool settings that are narrow and contain no tokens
