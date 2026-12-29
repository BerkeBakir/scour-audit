# Hidden corners

Every auditor looks at all of the following from the point of view of their own area.

## Git
- `git log --all --oneline | wc -l` and `git log --all -p -S "<pattern>"` to find deleted content
- `git branch -a`, `git stash list`, `git tag`: code that is not on the main branch
- `git log --all --diff-filter=D --name-only`: deleted files (especially `.env*`, `*.pem`, `*.key`, `*.sql`)

## File system
- `public/`, `static/`, `assets/`: every file served to the public
- Build output: `.next/`, `dist/`, `build/`, `out/`, `*.map`
- Backups and leftovers: `*.bak`, `*.old`, `*_old*`, `*.orig`, `*.swp`, `copy of *`, `*.zip`, `*.sql`, `*.dump`
- Hidden folders: `.claude/`, `.cursor/`, `.vscode/`, `.idea/`, `.github/`, `.vercel/`
- Seed, fixture, mock, test and example files
- `docs/`, `README*`, `*.md`, notes files: pasted keys, internal URLs, passwords

## In code
- Comment lines and commented-out code blocks
- `package.json` scripts, `Makefile`, `Dockerfile`, CI files
- Error messages and log text
- Feature flags and `if (false)` / `if (process.env.NODE_ENV …)` branches

## Database
- Functions, triggers, views, scheduled jobs, extensions
- Storage buckets and their policies
- Differences between the migration history and the live schema

## Live site (only at a confirmed address)
- `robots.txt`, `sitemap.xml`, `.well-known/`, `/.env`, `/.git/config`, `/api`, `/admin`, `/debug`, `/_next/static/`
- HTTP response headers and error pages
- Embedded JSON in page source and client bundles
