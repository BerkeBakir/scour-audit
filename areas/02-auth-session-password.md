---
area: 2
title: Authentication, session, password
model: sonnet
double_check: false
quick_mode: false
---
# 02 — Authentication, session, password

## Purpose
Verifies that users are identified safely: passwords are stored correctly, reset and login flows cannot be abused, and sessions and tokens are issued, protected and revoked properly. A weak point here lets an attacker take over any account.

## Where to look
- Login, signup, logout, password reset, email verification and OTP/magic-link code
- Auth libraries and configuration (NextAuth/Auth.js, Supabase Auth, Firebase Auth, Clerk, Passport, Django auth, custom JWT code)
- Middleware, cookie settings, session stores, token helpers
- OAuth callback handlers and provider configuration
- Server entry points (API routes, server actions, RSC data fetches) that rely on a session

## Checks
- [ ] C-02-01 How are passwords stored (bcrypt/argon2/scrypt, or plain text, MD5, single-pass SHA)
- [ ] C-02-02 Are password rules and a minimum length enforced on the server
- [ ] C-02-03 Password reset token: randomness, expiry, single use, binding to the user
- [ ] C-02-04 Do reset and login responses leak whether a user exists
- [ ] C-02-05 Is there brute-force protection on login, signup, reset and code verification endpoints
- [ ] C-02-06 Session cookies: `HttpOnly`, `Secure`, `SameSite`, lifetime
- [ ] C-02-07 JWT: is the signature verified, is `alg` fixed, is there an expiry, is the secret strong
- [ ] C-02-08 Are the session/token invalidated on the server at logout and on password change
- [ ] C-02-09 OAuth: `state` validation, `redirect_uri` allow-list, merging of accounts with unverified emails
- [ ] C-02-10 Magic link / OTP: expiry, attempt limit, single use
- [ ] C-02-11 Are passwords, tokens or OTPs written to logs or put in URLs
- [ ] C-02-12 Is authentication re-checked on the server at every server entry point (API, server action, RSC data fetch)
- [ ] C-02-13 Is email verification required before sensitive actions, and can an unverified email be used to claim an existing account or accept an invite
- [ ] C-02-14 Are tokens stored in `localStorage`/`sessionStorage`, where XSS can read them, instead of HttpOnly cookies
- [ ] C-02-15 Session fixation and concurrency: is the session ID rotated at login, and can old sessions be listed or revoked
- [ ] C-02-16 Is client-side auth state (Firebase client SDK state, `supabase.auth.getSession()` trusted on the server) used as proof of identity instead of a verified token or `getUser`
- [ ] C-02-17 Are there default, hard-coded or seeded accounts (admin/admin, test users) or a "dev login" bypass that works in production
- [ ] C-02-18 Is MFA available for privileged accounts, and can it be skipped or disabled without re-authentication
- [ ] C-02-19 Is the OAuth/SSO/magic-link callback bound to the browser that started the login (PKCE `code_verifier` or `state`/nonce checked against a cookie), so an attacker's own login or account-linking link opened by a victim is rejected (login CSRF); confirm it also for managed auth SDKs, where the flow type is a setting

## Suspicious patterns
- `(md5|sha1|sha256)\s*\(.{0,40}(password|passwd|pwd)`
- `jwt\.(decode|verify)\s*\(`
- `algorithms?\s*[:=]\s*\[?\s*['"]none['"]`
- `(httpOnly|secure)\s*:\s*false`
- `sameSite\s*:\s*['"]none['"]`
- `(localStorage|sessionStorage)\.(setItem|getItem)\(\s*['"][^'"]*(token|jwt|session|auth)`
- `(password|passwd|pwd)\s*[:=]\s*['"][^'"]+['"]`
- `Math\.random\(\)|random\.random\(\)`
- `console\.(log|info|debug)\(.*(password|token|otp|secret)`
- `(code_verifier|code_challenge|flowType|exchangeCodeForSession|response_type=token)`

## Live checks
- On the confirmed site address, inspect the `Set-Cookie` headers of the home or login page for `HttpOnly`, `Secure`, `SameSite` (GET only; do not log in, submit forms or create accounts)

## Not a finding
- A managed auth provider (Supabase Auth, Clerk, Auth0, Firebase Auth) handling hashing, tokens and cookies with its default secure settings
- `SameSite=Lax` session cookies (the default) where no cross-site POST is needed
- Test passwords in clearly isolated unit tests that never run against real data
- Open public sign-up is a product choice, not a finding by itself
- Missing hand-written `state`/PKCE code when the auth library in use performs the check itself and its default is not overridden
