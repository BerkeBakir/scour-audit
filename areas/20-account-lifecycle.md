---
area: 20
title: Account lifecycle
model: sonnet
double_check: false
quick_mode: false
---
# 20 — Account lifecycle

## Purpose
Verifies the whole life of an account: sign-up, verification, e-mail and password changes, social-login linking, two-factor, sessions, invites, deletion and recovery. Login itself may be solid while the edges (pre-hijacking, stale sessions, leftover access after deletion, social-engineerable recovery) let an attacker take over or keep access to an account.

## Where to look
- Sign-up, verification, login, logout and recovery code and their routes
- E-mail change, password change and account settings endpoints
- Social login / OAuth callback handling and account-linking logic
- Account deletion, deactivation and suspension code
- Session, token and API key management
- Two-factor setup, backup code and disable flows
- Invite, team membership and role code
- Support or admin tooling that resets or recovers accounts

## Checks
- [ ] C-20-01 Sign-up: bot protection, e-mail verification, what an unverified account can do
- [ ] C-20-02 Pre-hijacking: creating an account in advance with someone else's e-mail and taking it over later
- [ ] C-20-03 E-mail change: notice to the old address, verification of the new address, re-authentication
- [ ] C-20-04 Password change: is the current password required, are other sessions closed
- [ ] C-20-05 Account deletion: what is deleted, what remains, related content and files
- [ ] C-20-06 Sessions and API keys of a deleted/suspended account
- [ ] C-20-07 Merging a social login with an e-mail/password account
- [ ] C-20-08 Reuse of a username/e-mail (registering with the identity of a deleted account)
- [ ] C-20-09 If two-factor exists: bypass paths, backup codes, disabling it
- [ ] C-20-10 Viewing and closing active sessions
- [ ] C-20-11 Invites and team membership: invites that never expire, access of a member who left
- [ ] C-20-12 Is the account recovery support process open to social engineering
- [ ] C-20-13 Does social login link accounts only when the provider has verified the e-mail address, and is the provider's subject ID (not the e-mail) the stable key
- [ ] C-20-14 Are sessions bound to the account state: does a password reset, e-mail change, role change or "log out everywhere" revoke existing sessions and refresh tokens
- [ ] C-20-15 Does the password reset flow avoid account enumeration, expire quickly, work once, and not log the user in automatically before the new password is set (see area 02 for password and session mechanics)
- [ ] C-20-16 Is re-authentication required for sensitive account actions (delete account, change e-mail, add a payment method, create an API key, disable two-factor)
- [ ] C-20-17 Does deleting an account also cancel subscriptions, revoke third-party tokens and webhooks, and remove the user from teams and shared items (see area 28 for data retention and area 09 for deletion rights)
- [ ] C-20-18 Can the last owner or admin of a team delete their account or leave, leaving an orphaned team or an inaccessible resource
- [ ] C-20-19 Does the app handle social-login accounts whose e-mail is a private relay address (Hide My Email), missing or changed later: no duplicate account, no crash on a null name/e-mail, and app mail still reaches the relay address (registered sender domain)

## Suspicious patterns
- `\b(signUp|signup|sign_up|register|createUser|create_user)\b`
- `\b(email_confirmed|emailVerified|email_verified|isVerified|is_verified|confirmed_at)\b`
- `\b(updateUser|update_user|changeEmail|change_email|updateEmail|updatePassword|change_password|changePassword)\b`
- `\b(deleteUser|delete_user|deleteAccount|delete_account|deactivate|softDelete|soft_delete|deleted_at|is_deleted)\b`
- `\b(linkAccount|link_account|allowDangerousEmailAccountLinking|account_linking|signInWithOAuth)\b`
- `\b(invite|invitation)[A-Za-z_]*(token|code|expires?|expiry)\b`
- `\b(backup_?codes?|recovery_?codes?|totp|two_?factor|mfa|2fa)\b`
- `\b(revokeSession|signOut|logout|invalidate[A-Za-z]*Sessions?|global_?sign_?out|scope\s*:\s*['"]global['"])`
- `allowDangerousEmailAccountLinking\s*:\s*true`
- `privaterelay\.appleid\.com|appleid\.apple\.com|provider\s*[:=]\s*['"]apple['"]`

## Live checks
None

## Not a finding
- E-mail verification not required for an app that has no private data, no cost and no per-account allowance, and whose accounts cannot affect other users
- Soft deletion that is documented, hides the data from all users and is followed by scheduled hard deletion within a stated retention period
- Reusing a username after a deliberate, documented cooling-off period during which the old identity cannot be claimed
- Automatic account linking for a provider that the app controls itself and that always verifies e-mail ownership
- Longer-lived sessions on a low-risk app, provided they are listed, revocable and invalidated on password change
