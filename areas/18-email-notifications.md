---
area: 18
title: Email and notifications
model: sonnet
double_check: false
quick_mode: false
---
# 18 — Email and notifications

## Purpose
Verifies every channel through which the app sends messages to people: e-mail, push, SMS and webhooks. Message senders can be abused for spam, phishing and harassment, can leak other people's data or the existence of accounts, and carry tokens whose handling decides whether account takeover is possible.

## Where to look
- Every call to an e-mail/SMS/push provider (Resend, SendGrid, Postmark, Mailgun, SES, Nodemailer, Twilio, FCM/APNs)
- E-mail and notification templates
- Contact, feedback, invite and "share with a friend" endpoints
- Password reset, verification and magic-link flows
- Webhook sending code and subscription settings
- Provider dashboard settings noted in docs (bounce/complaint handling, sender domain)

## Checks
- [ ] C-18-01 List every endpoint that sends e-mail: do the recipient, subject or body come from the user
- [ ] C-18-02 Header injection (line breaks in recipient/subject fields)
- [ ] C-18-03 Unescaped user data in templates (HTML injection, phishing content)
- [ ] C-18-04 Rate limit and per-recipient limit on send endpoints
- [ ] C-18-05 Tokenized links in e-mail: expiry, single use, correct domain
- [ ] C-18-06 Does a "this e-mail is registered" style response leak user existence
- [ ] C-18-07 Is the sender domain verified (together with area 11)
- [ ] C-18-08 Bounce and complaint handling
- [ ] C-18-09 Does notification content leak someone else's data (wrong recipient, `to` list in bulk sends)
- [ ] C-18-10 Can a contact/feedback form be used as a spam and relay tool
- [ ] C-18-11 The same checks for push/SMS/webhook notifications
- [ ] C-18-12 Unsubscribe link and preference management (together with area 9)
- [ ] C-18-13 Is the "from"/"reply-to" address fixed by the server, or can a user make the app send mail that appears to come from someone else or from the app itself to arbitrary recipients
- [ ] C-18-14 Are reset and verification tokens random, long, stored hashed or at least not logged, and does requesting a new one invalidate the previous one
- [ ] C-18-15 Is the full message content or recipient list written to logs, analytics or error trackers (see area 25 for logging of sensitive data)
- [ ] C-18-16 Are SMS/phone verification flows protected against toll fraud and pumping (premium or international numbers, no per-number and per-IP limits, no cost cap; see area 07)
- [ ] C-18-17 Do outgoing webhooks send to user-supplied URLs (SSRF), and are they signed so receivers can verify the sender

## Suspicious patterns
- `\b(nodemailer|sendgrid|@sendgrid/mail|resend|postmark|mailgun|ses\.send|SendEmail|twilio|sendMail|send_mail|smtplib)\b`
- `\b(to|from|replyTo|reply_to|cc|bcc|subject)\s*:\s*(req|body|data|input|formData|params|query)`
- `\b(html|text)\s*:\s*['"][^'"]*\$\{`
- `\b(html|body)\s*[:=]\s*[^;]*\+\s*(req|body|data|input|name|message)`
- `\b(reset|verify|verification|magic|confirm)[A-Za-z_]*(token|link|url)\b`
- `(already (registered|exists|in use)|e-?mail (is )?(taken|registered)|user (already )?exists)`
- `\b(Math\.random|random\.random)\(`
- `\b(unsubscribe|List-Unsubscribe|bounce|complaint)\b`
- `\b(fcm|apns|webPush|web-push|sendNotification|pushNotification)\b`

## Live checks
None

## Not a finding
- Fixed-recipient notifications to the owner (for example a contact form that always sends to the site owner) with rate limiting and a fixed subject
- "If an account exists, we sent an e-mail" style messages that behave identically for existing and unknown addresses
- Sender domains that are not yet verified in a project that explicitly sends no production e-mail
- Transactional e-mails (receipts, password resets) without an unsubscribe link
- User data in templates that is demonstrably escaped by the template engine's default auto-escaping
