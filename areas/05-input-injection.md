---
area: 5
title: Input and injection
model: sonnet
double_check: false
quick_mode: false
---
# 05 — Input and injection

## Purpose
Verifies that data coming from users or the outside world is validated and never interpreted as code, markup, a query, a path or a URL. Injection flaws let attackers run scripts in other users' browsers, read or destroy data, or make the server call internal systems.

## Where to look
- Every place that renders user-controlled text (components, templates, markdown, emails, PDFs)
- API routes, server actions and form handlers that read request bodies, queries, headers and cookies
- Database query code (ORM raw calls, string-built SQL, NoSQL filters)
- File upload and file path handling
- Code that fetches URLs on behalf of the user (previews, webhooks, image fetch, import by URL)
- Redirect handling and shell/process execution

## Checks
- [ ] C-05-01 Places where user input is rendered into HTML without escaping (`dangerouslySetInnerHTML`, `v-html`, `innerHTML`, markdown renderer)
- [ ] C-05-02 SQL/NoSQL injection: string-built queries, passing the request body directly into a filter object
- [ ] C-05-03 SSRF: server-side requests to a URL supplied by the user (preview, webhook, image fetch)
- [ ] C-05-04 Path traversal: file name or path taken from input
- [ ] C-05-05 Command injection: `exec`, `spawn`, `eval`, `Function`, raw input to a template engine
- [ ] C-05-06 CSRF: protection on state-changing endpoints authenticated by cookies
- [ ] C-05-07 Open redirect: `next`, `redirect`, `returnTo`, `callbackUrl` parameters
- [ ] C-05-08 Is server-side schema validation (zod etc.) present on every endpoint; type, length, range
- [ ] C-05-09 Unsafe deserialization, prototype pollution, `Object.assign(target, body)`
- [ ] C-05-10 Header injection and CRLF (writing input into a response header)
- [ ] C-05-11 Regex denial of service (regex built from user input, catastrophic backtracking)
- [ ] C-05-12 Mass assignment: the whole body is written to the database
- [ ] C-05-13 Is untrusted markdown or HTML (comments, profiles, AI output) sanitized with an allow-list sanitizer, and are `javascript:` and `data:` URLs blocked in links and images
- [ ] C-05-14 For SSRF fixes: is private/loopback/link-local/metadata address access (127.0.0.0/8, 10.0.0.0/8, 169.254.169.254) blocked after DNS resolution and redirects
- [ ] C-05-15 File upload input: is content type checked by content and not only by extension or the client-provided header, and is the file name sanitized
- [ ] C-05-16 Is user input placed into email headers, subjects or HTML email bodies, SMS text, or log lines in a way that allows injection or log forging
- [ ] C-05-17 Is user input used in `postMessage` handlers, `window.open`, `location` assignment, `eval`-like timers, or iframe `srcdoc` on the client
- [ ] C-05-18 For LLM features: is user-controlled text concatenated into prompts that have tool or data access (prompt injection reaching actions)

## Suspicious patterns
- `dangerouslySetInnerHTML|v-html|\.innerHTML\s*=|insertAdjacentHTML`
- `\beval\s*\(|new Function\s*\(|child_process|\bexec(Sync)?\s*\(|\bspawn(Sync)?\s*\(`
- `(query|execute|raw|\$queryRaw|\$executeRaw|\.raw)\s*\(.*(\$\{|\+\s*[a-zA-Z_]|%s|f['"])`
- `(fetch|axios\.(get|post)|requests\.(get|post)|urlopen|http\.get)\(\s*(req|body|params|query|input|url|data)`
- `(readFile|createReadStream|sendFile|open)\(.*(req|body|params|query|input)`
- `(redirect|res\.redirect|NextResponse\.redirect|location(\.href)?\s*=)\s*[(]?\s*(req|searchParams|query|params|next|returnTo|callbackUrl)`
- `new RegExp\(\s*(req|body|params|query|input|search)`
- `Object\.assign\(|\.\.\.(req\.body|body|input)|__proto__|constructor\.prototype`
- `pickle\.loads|yaml\.load\(|unserialize\(`
- `res\.(setHeader|header)\(.*(req|body|query|params)`

## Live checks
None

## Not a finding
- `dangerouslySetInnerHTML` used with static, developer-authored strings or with output of a sanitizer that you verified (e.g. DOMPurify with a safe config)
- Parameterized queries and ORM query builders that bind values, even when the query text is built from a fixed column allow-list
- Redirect targets that are validated against an allow-list or restricted to relative paths on the same origin
- Server-side fetches of fixed, developer-chosen URLs
- An image or link address written by the client, when every place that renders it filters it (scheme and host allow-list): info, not a vulnerability
