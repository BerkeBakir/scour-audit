---
area: 11
title: Infrastructure
model: sonnet
double_check: false
quick_mode: false
---
# 11 — Infrastructure

## Purpose
Verifies the layer around the code: HTTP security headers, HTTPS, DNS, hosting configuration, exposed files and services, environment separation and runtime versions. Vibe-coded apps are often deployed with platform defaults, and a missing header, an abandoned subdomain or a public bucket can undo careful application code.

## Where to look
- Hosting and build configuration: `vercel.json`, `netlify.toml`, `next.config.*`, `firebase.json`, `fly.toml`, `render.yaml`, `Dockerfile`, `docker-compose*.yml`
- Middleware/proxy files that set headers or redirects
- Infrastructure-as-code (`*.tf`, `serverless.yml`, `wrangler.toml`)
- CI/CD workflow files and deployment settings noted in docs
- DNS records of the confirmed domain (lookups only)
- Runtime version declarations (`engines`, `.nvmrc`, `runtime.txt`, `Dockerfile` `FROM`)

## Checks
- [ ] C-11-01 Security headers: CSP, HSTS, `X-Frame-Options`/`frame-ancestors`, `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`
- [ ] C-11-02 Is HTTPS enforced, does HTTP redirect to HTTPS, is there mixed content
- [ ] C-11-03 DNS: SPF, DKIM and DMARC records; exposure to e-mail spoofing
- [ ] C-11-04 Dangling subdomains (a CNAME pointing to a service that was deleted)
- [ ] C-11-05 Are preview/staging deployments protected, and are they connected to live data
- [ ] C-11-06 Hosting configuration (`vercel.json`, `netlify.toml`, `next.config.*`): rewrites, headers, image domain allowlist
- [ ] C-11-07 Publicly reachable buckets, dashboards and database ports
- [ ] C-11-08 `/.git/`, `/.env`, backup files and directory listing on the live site
- [ ] C-11-09 Environment separation: do development and production use the same database or key
- [ ] C-11-10 Docker/Compose: root user, exposed ports, embedded secrets
- [ ] C-11-11 Domain and certificate renewal, and the security of the registrar account (ask the user)
- [ ] C-11-12 Is the server/runtime version still within its support window
- [ ] C-11-13 Do hosting/proxy settings allow `Access-Control-Allow-Origin: *` together with credentials, or reflect any origin (see area 06 for application-level CORS)
- [ ] C-11-14 Are default platform pages, debug/status endpoints or dev tooling reachable in production (`/__debug__`, `/actuator`, `/server-status`, `/phpinfo.php`, Swagger UI, GraphQL playground)
- [ ] C-11-15 Do the `Server`/`X-Powered-By` headers or error pages reveal framework versions or internal host names (see area 25 for leakage in application errors)
- [ ] C-11-16 Do CI/CD workflows run untrusted pull-request code with secrets or use unpinned third-party actions and long-lived deploy tokens (see area 27 for repository process)

## Suspicious patterns
- `Access-Control-Allow-Origin['"]?\s*[:,=]\s*['"]?\*`
- `^\s*USER\s+root\b`
- `^\s*-\s*['"]?[0-9]{2,5}:[0-9]{2,5}['"]?\s*$`
- `ignoreBuildErrors\s*:\s*true|ignoreDuringBuilds\s*:\s*true`
- `remotePatterns|images\s*:\s*\{\s*domains`
- `X-Powered-By|poweredByHeader\s*:\s*true`
- `pull_request_target`
- `uses:\s*[A-Za-z0-9_./-]+@(main|master|latest)\b`
- `(0\.0\.0\.0|\*):(5432|3306|27017|6379|9200)\b`
- `^\s*(ENV|ARG)\s+[A-Z_]*(SECRET|TOKEN|PASSWORD|KEY)[A-Z_]*`

## Live checks
- On the confirmed site address, read the response headers of the home page (one HEAD or GET) and list which security headers are present
- Request the `http://` version of the home page once and record whether it redirects to HTTPS (GET only, do not follow beyond the first redirect hop)
- Request `/.git/config`, `/.env`, `/.DS_Store` and `/backup.zip` once each and record the status code (GET only). Record only the status code; never read, store or quote the response body.
- DNS lookups (read-only) for TXT records of the apex domain and `_dmarc.<domain>`, and for CNAME records of discovered subdomains

## Not a finding
- A missing header that the platform or CDN adds at the edge, confirmed by the live response headers
- `X-Frame-Options` absent when `frame-ancestors` in CSP already covers it
- HSTS missing on a localhost-only or intentionally HTTP-only internal service
- Published ports in a Compose file that bind to `127.0.0.1` only
- `Access-Control-Allow-Origin: *` on a public, credential-free, read-only endpoint (e.g. public assets or a public data feed)
