---
area: 19
title: Cache and CDN
model: sonnet
double_check: false
quick_mode: false
---
# 19 — Cache and CDN

## Purpose
Verifies that nothing personal or permission-dependent is stored in a cache that other users, other tenants or a later session can read. Caching mistakes in frameworks, CDNs, service workers and in-memory variables show one user's page or data to another, and are invisible in single-user testing.

## Where to look
- Route handlers and pages that read cookies, headers, sessions or user identifiers
- Framework cache usage: `fetch` cache options, `revalidate`, `unstable_cache`, `use cache`, ISR/static generation, `generateStaticParams`
- `Cache-Control`, `Vary`, `s-maxage` and `stale-while-revalidate` settings in code and hosting config
- Service worker files and PWA configuration
- Module-level variables and in-memory caches (`Map`, global objects, LRU caches)
- Image optimization configuration
- Revalidation endpoints and their callers

## Checks
- [ ] C-19-01 `Cache-Control` value on pages/endpoints that return user-specific responses (is it `private`/`no-store`)
- [ ] C-19-02 Is user-specific data embedded in statically generated/ISR pages
- [ ] C-19-03 Does the key of the framework cache (`fetch` cache, `unstable_cache`, `use cache`) include the user identity
- [ ] C-19-04 Is the cache invalidated when permissions change or on logout
- [ ] C-19-05 Headers/parameters that change the response but are not part of the cache key (cache poisoning)
- [ ] C-19-06 API responses cached by the CDN
- [ ] C-19-07 Sensitive data in the service worker cache
- [ ] C-19-08 Are revalidation endpoints (`revalidate`) protected
- [ ] C-19-09 Is the `Vary` header correct
- [ ] C-19-10 After logout, can the back button show a sensitive page
- [ ] C-19-11 Does a shared in-memory cache (module-level variable) leak data between requests
- [ ] C-19-12 Can the image optimization endpoint be used as an open proxy
- [ ] C-19-13 Are authenticated pages protected from caching when the framework silently turns a page static (reading `cookies()`/`headers()` inside a cached function, or fetching with a user token inside a cached scope)
- [ ] C-19-14 Does the cache key depend on a `Host`/`X-Forwarded-Host` or similar header that an attacker can set, so poisoned redirects or absolute URLs get cached
- [ ] C-19-15 Do error responses (401, 403, 500, redirects to login) get cached and then served to other users
- [ ] C-19-16 Are cached objects or tokens kept in browser storage (`localStorage`, `sessionStorage`, IndexedDB) beyond the session, and are they cleared on logout
- [ ] C-19-17 After data is changed, are all cached copies (page, CDN, client query cache) invalidated so the user sees their own write; when a popular entry expires, can every request rebuild it at once (cache stampede)

## Suspicious patterns
- `Cache-Control['"]?\s*[:,=]\s*['"]?[^'"]*(public|s-maxage|max-age=[0-9]{3,}|immutable)`
- `\b(unstable_cache|use cache|cacheTag|cacheLife|revalidate\s*[:=]|revalidatePath|revalidateTag|force-static|generateStaticParams)`
- `cache\s*:\s*['"](force-cache|only-if-cached)['"]`
- `\b(next:\s*\{\s*revalidate|stale-while-revalidate)\b`
- `(let|var|const)\s+[A-Za-z_]*(cache|Cache|store|memo|sessions?|users?)[A-Za-z_]*\s*(:[^=]+)?=\s*(new Map|new WeakMap|\{\}|\[\])`
- `\b(lru-cache|node-cache|memoize|memoizee)\b`
- `\b(caches\.(open|match)|workbox|serviceWorker\.register|registerRoute)\b`
- `\b(X-Forwarded-Host|x-forwarded-host|headers\(\)\.get\(['"]host['"]\))`
- `\b(sessionStorage|localStorage|indexedDB)\.(setItem|put|add)\(`

## Live checks
- On the confirmed site address, request one authenticated-looking page or API path without credentials and read the `Cache-Control`, `Vary` and `Age` response headers (GET only, once)
- Request one public page twice in a row and compare the `Age`/cache-status headers to learn whether it is CDN-cached (GET only, two requests total)

## Not a finding
- Public caching (`public`, `s-maxage`, ISR, static generation) of pages and endpoints that return identical public content to every visitor
- Long-lived immutable caching of hashed static assets
- In-memory caches that hold only global, non-user-specific data (configuration, public lookups) and are keyed accordingly
- `localStorage` entries that hold non-sensitive preferences (theme, language)
- Service worker caches that include only the app shell and static assets
- Short, deliberate staleness on public content where an old value misleads nobody
