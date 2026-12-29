---
area: 12
title: Links and redirects
model: sonnet
double_check: false
quick_mode: false
---
# 12 — Links and redirects

## Purpose
Verifies that every link, route reference and asset path in the project resolves: no broken internal routes, no dead external links, no orphan pages, no links to localhost or preview hosts in production, and sane redirects. Broken links are a quality issue; links to wrong hosts and unvalidated redirects can also become security issues.

## Where to look
- Every source file that renders or builds a URL: `href`, `src`, `Link`, `router.push`, `redirect`, `window.location`
- The route tree (`app/`, `pages/`, router config, server route table)
- E-mail templates, notification texts, README and docs that point to the live site
- `sitemap.xml`, `robots.txt`, `public/`, `manifest.json`, redirect rules in hosting config
- Layout/head files that set canonical and Open Graph tags

## Checks
- [ ] C-12-01 Extract all internal links in the code (`href`, `Link`, `router.push`, `redirect`); does each one point to an existing route
- [ ] C-12-02 External links: one HEAD/GET per URL, list those returning 4xx/5xx
- [ ] C-12-03 Orphan pages that no link points to
- [ ] C-12-04 Dead routes: a link exists but the file/handler does not
- [ ] C-12-05 Anchor links (`#section`): does the target exist on the destination page
- [ ] C-12-06 Do image, font, script and download file paths exist
- [ ] C-12-07 Do links in e-mail templates and notifications point to the correct domain (is `localhost` or a preview address left in)
- [ ] C-12-08 Are the paths in `sitemap.xml` and `robots.txt` valid
- [ ] C-12-09 Redirect chains and loops
- [ ] C-12-10 Is there a custom 404 and error page
- [ ] C-12-11 Do `target="_blank"` links carry `rel="noopener"`
- [ ] C-12-12 Are the social/OG image and canonical URLs correct
- [ ] C-12-13 Redirects that take the destination from user input (`?next=`, `?redirect=`, `returnTo`): is the target restricted to same-site paths (open redirect)
- [ ] C-12-14 Are production or preview domains hard-coded as absolute URLs where a configured base URL should be used
- [ ] C-12-15 Do `mailto:`, `tel:` and app-store/deep links contain valid, intended addresses (no placeholder or personal address left in)

## Suspicious patterns
- `https?://(localhost|127\.0\.0\.1|0\.0\.0\.0)[:/]`
- `https?://[A-Za-z0-9-]+\.(vercel\.app|netlify\.app|pages\.dev|ngrok(-free)?\.(io|app)|loca\.lt)\b`
- `href\s*=\s*['"]#['"]`
- `target\s*=\s*['"]_blank['"]`
- `(redirect|router\.(push|replace)|res\.redirect)\s*\([^)]*(req\.query|searchParams|params\.get|returnTo|redirect_to|\bnext\b)`
- `\b(example\.com|yourdomain\.com|your-domain\.com|site\.com)\b`
- `mailto:[A-Za-z0-9._%+-]*(test|example|admin)@`
- `\bhttp://[A-Za-z0-9.-]+\.[a-z]{2,}`

## Live checks
- On the confirmed site address, one HEAD/GET per external URL found in the code; list 4xx/5xx and timeouts (never repeat a request, no crawling beyond the listed URLs)
- One GET each for `/sitemap.xml`, `/robots.txt` and a deliberately non-existent path (to see the 404 page)
- One GET each for a sample of internal routes that look suspicious, recording status and the first redirect target only

## Not a finding
- External links that return 403/429 to automated requests but are known to work in a browser (large sites that block HEAD)
- `href="#"` used as a button handler with `preventDefault` and a proper role
- `target="_blank"` without `rel="noopener"` in modern browsers where it is implied, unless the link is user-supplied or `window.opener` is used
- `localhost` URLs in README setup instructions, tests or clearly development-only configuration
- Placeholder domains such as `example.com` inside documentation or test fixtures
