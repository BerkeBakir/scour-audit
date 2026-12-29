---
area: 23
title: Client-side
model: sonnet
double_check: false
quick_mode: false
---
# 23 — Client-side

## Purpose
Verifies what the browser holds and runs: stored tokens, third-party scripts, DOM-based injection, data embedded in pages, bundles and source maps. Everything delivered to the client is readable and modifiable by the user, so secrets, trust decisions and validation that live only there fail.

## Where to look
- Front-end source (components, pages, hooks, stores) and the built bundles (`.next/static`, `dist/`, `build/`)
- Layouts and HTML templates: script tags, iframes, meta tags, forms
- Service worker files and registration code
- `postMessage` senders and listeners
- Server-to-client data paths: props, `__NEXT_DATA__`, inline JSON, hydration payloads, loader output
- Source map files and build configuration

## Checks
- [ ] C-23-01 Tokens or sensitive data in `localStorage`/`sessionStorage`/IndexedDB
- [ ] C-23-02 Clickjacking protection (together with the area 11 headers)
- [ ] C-23-03 External scripts: source, version, integrity, and what they can access on the page
- [ ] C-23-04 Origin check in `postMessage` receivers
- [ ] C-23-05 Extra secret fields in data passed from server to client (props, embedded JSON, hydration)
- [ ] C-23-06 Client-side redirects and DOM-based XSS (`location`, `document.write`, `eval`)
- [ ] C-23-07 Service worker scope and update behavior
- [ ] C-23-08 Autofill and password-field settings in forms
- [ ] C-23-09 Internal endpoints, admin paths, feature flags or comments leaking in the client bundle
- [ ] C-23-10 Are source maps published in production
- [ ] C-23-11 Third-party iframes/embeds and their permissions
- [ ] C-23-12 Validations done on the client and not repeated on the server (cross-record under areas 03 and 15)
- [ ] C-23-13 Is user content rendered through raw-HTML sinks (`dangerouslySetInnerHTML`, `v-html`, `innerHTML`, `{@html}`) without sanitization (cross-reference area 05 for server-side injection)
- [ ] C-23-14 Are user-controlled URLs used in `href`, `src`, `window.open` or redirect targets without scheme/host checks (`javascript:` URLs, open redirects)
- [ ] C-23-15 Do `target="_blank"` links to outside sites set `rel="noopener noreferrer"`, and do outbound links or referrers leak sensitive URL parameters (tokens in query strings)
- [ ] C-23-16 Does the service worker or any client cache store authenticated responses or personal data that survives logout or is exposed on a shared device
- [ ] C-23-17 Are decisions about price, role, entitlement or ownership read from client-controlled state (hidden fields, local state, unsigned cookies) instead of being recomputed on the server

## Suspicious patterns
- `(localStorage|sessionStorage|indexedDB)\.(setItem|getItem)\([[:space:]]*['"][^'"]*(token|jwt|auth|session|secret|key|password)`
- `(dangerouslySetInnerHTML|v-html|innerHTML|outerHTML|insertAdjacentHTML|document\.write|\{@html)`
- `(addEventListener\([[:space:]]*['"]message['"]|onmessage[[:space:]]*=|postMessage\()`
- `` (eval|new Function)\([[:space:]]*[^)'"[:space:]]|(setTimeout|setInterval)\([[:space:]]*["'`] ``
- `(location\.(href|assign|replace)|window\.open)[[:space:]]*(=|\()[^;]*(query|search|hash|param|url|redirect|next|return)`
- `sourceMappingURL=|productionBrowserSourceMaps|devtool[[:space:]]*:[[:space:]]*['"](source-map|eval)`

## Live checks
- On the confirmed site address, request the home page's main JS file with `.map` appended once (GET/HEAD only) and record only the status code, never the body
- Static only: note whether the HTML response sets framing protection; never submit forms or alter client state

## Not a finding
- Non-sensitive preferences (theme, language, UI state) in `localStorage`
- Publishable/public keys in the client bundle that are meant to be public (cross-check restrictions under area 22)
- `innerHTML` or `dangerouslySetInnerHTML` fed only with constants or content sanitized by a maintained sanitizer
- Source maps that are generated but not deployed or are served only to authenticated developers
- `postMessage` with a strict, explicit origin check on both send and receive
- An element that looks exposed or misleading, when the condition under which it is rendered already excludes that case; read the condition first
