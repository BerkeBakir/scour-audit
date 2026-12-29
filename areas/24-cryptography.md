---
area: 24
title: Cryptography
model: sonnet
double_check: false
quick_mode: false
---
# 24 — Cryptography

## Purpose
Verifies that randomness, hashing, encryption, signing and token schemes are used correctly: strong primitives, secure random sources, unpredictable identifiers, validated certificates and protected keys. Crypto errors are silent: the app works perfectly while an attacker forges tokens, guesses codes or reads encrypted data.

## Where to look
- Imports of `crypto`, `bcrypt`, `argon2`, `jsonwebtoken`, `jose`, `cryptography`, `hashlib`, `openssl`, `CryptoJS`
- Token, session, invite, reset and verification code generation
- JWT creation and verification code
- Signed URL/cookie code and their secret configuration
- TLS/HTTPS client configuration and HTTP client options
- Database schema: id types, columns holding sensitive data
- Key management: env variables, config, rotation notes

## Checks
- [ ] C-24-01 `Math.random`/`random.random` used for security purposes (tokens, codes, ids)
- [ ] C-24-02 Weak hash or cipher: MD5, SHA1, DES, ECB mode
- [ ] C-24-03 Home-made encryption or signing scheme
- [ ] C-24-04 Fixed IV/nonce/salt; encryption key embedded in code
- [ ] C-24-05 JWT: `none` algorithm, symmetric/asymmetric confusion, weak secret
- [ ] C-24-06 Non-constant-time comparison (signatures, tokens, API keys)
- [ ] C-24-07 Predictable identifiers (access by incrementing id, short codes)
- [ ] C-24-08 Length and attempt limits of verification/invite codes
- [ ] C-24-09 TLS verification disabled (`rejectUnauthorized: false`, `verify=False`)
- [ ] C-24-10 Encryption of sensitive data at rest
- [ ] C-24-11 Key rotation and invalidation of old keys
- [ ] C-24-12 Strength and sharing of signed-URL/cookie secrets
- [ ] C-24-13 Are passwords hashed with a slow, salted algorithm (argon2id, bcrypt, scrypt) with sensible cost settings, not a fast hash or reversible encryption (cross-reference area 02 for the login flow)
- [ ] C-24-14 Does JWT verification pin the accepted algorithm(s) and check `exp`, `iss` and `aud`, rather than trusting the token header or only decoding without verifying
- [ ] C-24-15 Is encryption authenticated (AES-GCM, ChaCha20-Poly1305, an AEAD library) rather than unauthenticated CBC/CTR with no integrity check
- [ ] C-24-16 Are keys derived from low-entropy input (a short string, a name, a timestamp, a password without a key-derivation function) or reused for several purposes (signing and encryption with the same key)
- [ ] C-24-17 Are webhook, callback and cookie signatures verified over the raw bytes and the exact fields intended, with a timestamp and replay window where relevant (cross-reference area 22 for webhooks)

## Suspicious patterns
- `Math\.random\(|random\.random\(|[^a-z_]rand\(\)|mt_rand\(`
- `(createHash|hashlib\.|MessageDigest\.getInstance|CryptoJS\.)[A-Za-z0-9_.(]*['"]?(md5|sha1|MD5|SHA1)`
- `aes-[0-9]+-ecb|AES/ECB|MODE_ECB|createCipher\(|DES-|des-ede`
- `` (algorithms?|alg)[[:space:]]*[:=][[:space:]]*[[`'"]*none|jwt\.decode\(|ignoreExpiration[[:space:]]*:[[:space:]]*true|verify_signature['"]?[[:space:]]*[:=][[:space:]]*[Ff]alse ``
- `rejectUnauthorized[[:space:]]*:[[:space:]]*false|verify[[:space:]]*=[[:space:]]*False|NODE_TLS_REJECT_UNAUTHORIZED|InsecureSkipVerify|CURLOPT_SSL_VERIFYPEER`
- `(iv|nonce|salt)[[:space:]]*[:=][[:space:]]*(['"][^'"]{4,}['"]|(Buffer\.)?alloc\(|Buffer\.from\([[:space:]]*['"0])`

## Live checks
- None

## Not a finding
- `Math.random` used only for non-security purposes (UI animation, jitter in retry delays, shuffling a public list)
- MD5/SHA1 used only for non-security purposes such as cache keys, ETags, deduplication of non-secret data or checksums of public files
- A JWT library used with a pinned algorithm and a strong secret loaded from the environment
- Disabled TLS verification that is limited to a local development script and cannot reach production
- Sequential database ids that are never exposed or are always protected by an ownership check (cross-reference area 03)
