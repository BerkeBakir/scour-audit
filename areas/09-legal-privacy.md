---
area: 9
title: Legal and privacy
model: sonnet
double_check: false
quick_mode: false
---
# 09 — Legal and privacy

## Purpose
Flags legal and privacy risks that vibe-coded apps commonly ignore: undisclosed personal data collection, missing consent, unclear data sharing with foreign providers, absent deletion paths, and license or copyright problems. This area is not legal advice. It flags risks and lists separate "ask a lawyer" items. Baseline is jurisdiction-neutral, using GDPR and CCPA principles; local laws are noted at the end of the checks.

## Where to look
- Privacy policy, terms of service, cookie banner, consent and sign-up forms
- Code and schema that collect, store, send or log personal data (names, emails, phones, IDs, locations, payment data, user content)
- Third-party SDKs and scripts (analytics, ads, session replay, error tracking, LLM, email providers)
- Account and data deletion/export code, retention jobs, backup configuration
- Dependency license files and manifests, fonts, images, icons, music, datasets
- User-generated content features, reporting and takedown flows
- Marketing emails and signup flows

## Checks
- [ ] C-09-01 List all personal data collected: where it is stored, who it is shared with, why
- [ ] C-09-02 Is there a privacy/disclosure notice and does it match the C-09-01 list
- [ ] C-09-03 For actions that need explicit consent (marketing, cookies, transfers abroad): is consent obtained and recorded
- [ ] C-09-04 Does personal data go to providers abroad (LLM, analytics, email); is it stated in the notice
- [ ] C-09-05 Is there a way to delete the account and data, and does it really delete (backups, logs, third parties)
- [ ] C-09-06 Cookie notice, and non-essential cookies loading before consent
- [ ] C-09-07 Unsubscribe link in marketing emails; commercial message rules
- [ ] C-09-08 Age limit and the data of minors
- [ ] C-09-09 Terms of use, distance-selling, and refund and subscription-cancellation information
- [ ] C-09-10 Dependency licenses (GPL/AGPL contamination), and font, image, icon, music, dataset licenses
- [ ] C-09-11 User-uploaded content: copyright, complaint/takedown process, rights statement
- [ ] C-09-12 Personal data in logs, analytics, error-tracking tools
- [ ] C-09-13 Use of someone else's brand, name, content, or in violation of API terms
- [ ] C-09-14 Are the records needed for a breach notification kept (who, when, what was accessed)
- [ ] C-09-15 Can users export their data (access/portability), and can they correct it; is there a documented contact or process for privacy requests
- [ ] C-09-16 Is data retention defined: are old accounts, logs, uploads and analytics purged on a schedule rather than kept forever
- [ ] C-09-17 Are there session replay, heatmap, fingerprinting or advertising pixels (Meta, Google Ads, TikTok) that collect data without a lawful basis or opt-out (including a "do not sell or share" option where CCPA applies)
- [ ] C-09-18 Is special-category or high-risk data (health, biometrics, precise location, government IDs, children, financial) collected, and is there extra protection and a stated reason
- [ ] C-09-19 Are AI features sending user content or personal data to a model provider, and is training use by the provider disabled or disclosed
- [ ] C-09-20 Is there a data processing agreement or equivalent terms with processors (hosting, email, analytics, LLM), and is a contact/address for the operator shown on the site
- [ ] C-09-23 Are reviews, testimonials, ratings, user counts, customer logos or "as seen in" claims real and traceable to a source, or hard-coded/generated content presented as genuine
- [ ] C-09-24 Is cancelling a subscription as easy as signing up (online, self-service, similar number of steps), or does it require e-mail, a phone call or hidden settings
- [ ] C-09-25 Are price, billing period, automatic renewal and how to cancel stated right next to the purchase button; for free trials that convert to paid, is the user told the charge date up front and reminded before it
- [ ] C-09-26 Do pages load fonts, maps, video embeds or other assets directly from third-party hosts (e.g. Google Fonts), sending visitor IP addresses before consent, where self-hosting or click-to-load would do
- [ ] C-09-27 Where users can upload or publish content: is a copyright contact published, and for services reaching US users is a DMCA agent designated (ask the user; mark as "ask a lawyer")
- Note: this area does not give legal opinions; it flags risks and lists "ask a lawyer" items separately.

### Local law notes
- [ ] C-09-21 KVKK (Turkey): is there a data controller disclosure text (aydinlatma metni), explicit consent where required, a VERBIS registration check if thresholds apply, and a stated basis for transferring personal data abroad
- [ ] C-09-22 Other local laws (e.g. UK GDPR, Brazil LGPD, India DPDP, Canada PIPEDA, Australia Privacy Act, regional e-commerce and distance-selling rules): list the markets the app targets and which of these likely apply; mark each as "ask a lawyer"

## Suspicious patterns
- `(gtag|ga\(|fbq\(|_paq|hotjar|clarity|fullstory|logrocket|mixpanel|segment|posthog|amplitude)`
- `connect\.facebook\.net|googletagmanager\.com|google-analytics\.com|static\.hotjar\.com|analytics\.tiktok\.com`
- `(email|phone|ssn|national_id|passport|birth|address|ip_address|geolocation|\b(lat|lng|latitude|longitude))\b`
- `console\.(log|info|error)\(.*(email|phone|user|name|address)`
- `(license|licence)["']?\s*:\s*["']?(AGPL|GPL|SSPL|CC-BY-NC)`
- `localStorage\.setItem\(\s*['"](consent|cookie|tracking)`
- `(delete|deleteUser|remove_account|deleteAccount)\b`
- `(openai|anthropic|gemini|mistral)\b.*(user|message|content)`
- `fonts\.(googleapis|gstatic)\.com|youtube\.com/embed|google\.com/maps/embed`
- `(testimonials?|reviews?|ratings?|trustedBy|trusted_by|happy customers)[A-Za-z_]*\s*(:[^=]+)?[:=]\s*[[{'"0-9]`

## Live checks
- On the confirmed site address, check that the home page loads a cookie/consent notice and look at the list of third-party hosts requested by the HTML before any consent (GET only, no form submission)
- Check that `/privacy`, `/terms` or equivalent pages exist and return 200 (GET only)

## Not a finding
- Strictly necessary cookies (session, security, load balancing) loading without consent
- Privacy-friendly, cookieless analytics configured not to store personal identifiers, when disclosed
- Standard permissive licenses (MIT, Apache-2.0, BSD, ISC) on dependencies
- A privacy page that is short but accurate for an app that truly collects very little data
- Fonts downloaded at build time and served from the app's own domain (e.g. `next/font/google`)
- Testimonials or figures clearly labelled as examples, or backed by a real source the user can point to
- Example e-mail addresses in documentation, form placeholders or tests that do not belong to a real person
