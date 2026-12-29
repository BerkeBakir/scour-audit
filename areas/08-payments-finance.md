---
area: 8
title: Payments and finance
model: opus
double_check: true
quick_mode: true
---
# 08 — Payments and finance

## Purpose
Verifies that money and entitlements cannot be manipulated: prices are computed on the server, webhooks are authentic and idempotent, balances are updated atomically, and refunds or failed payments revoke access. Flaws here cause direct financial loss and are actively exploited.

## Where to look
- Checkout, pricing, cart, coupon and subscription code
- Payment provider integration (Stripe, PayPal, Paddle, Lemon Squeezy, iyzico and similar) and webhook handlers
- Code that grants plans, credits, products or balances
- Wallet, ledger, withdrawal, transfer and payout code
- Database tables for orders, payments, balances, credits and transactions
- Test-mode flags and keys, and environment configuration

## Checks
- [ ] C-08-01 Does the price/amount/discount come from the client, or is it recalculated on the server
- [ ] C-08-02 Payment webhook: signature verification, processing the same event twice (idempotency)
- [ ] C-08-03 Is the entitlement (plan, credit, product) tied to the payment confirmation, or to a redirect to a success page
- [ ] C-08-04 Race conditions in balance/credit/stock updates (read-check-write, no transaction/lock)
- [ ] C-08-05 Negative, zero, very large and fractional quantities and amounts
- [ ] C-08-06 Coupon/discount: reuse, stacking, expiry
- [ ] C-08-07 Is the entitlement revoked after a refund, cancellation or chargeback
- [ ] C-08-08 Subscription: renewal failure, downgrade/upgrade, repeated trial periods
- [ ] C-08-09 Is a test-mode key/endpoint open in production; can a test card obtain a live entitlement
- [ ] C-08-10 Withdrawal/transfer flows: double spend, unapproved operations, changing the recipient
- [ ] C-08-11 Are financial records kept immutably (ledger, audit trail)
- [ ] C-08-12 Invoice/tax/distance-selling requirements (together with area 9)
- [ ] C-08-13 Is the currency taken from the client or mixed across items, and are amounts handled in integer minor units rather than floating point
- [ ] C-08-14 Does the server verify with the provider (retrieve the session/payment intent) that the payment is paid, for the right amount, currency, product and customer, before granting anything
- [ ] C-08-15 Can an attacker pay for a cheap item and use its payment confirmation or session ID to receive an expensive item or someone else's entitlement (identifier swapping)
- [ ] C-08-16 Is webhook ordering handled (late or out-of-order events, retries after failure) and are webhook failures logged and alerted so paid users are not left without access
- [ ] C-08-17 Are provider secret keys, customer portal links and payout/Connect account IDs protected from users, and can users edit their own `stripe_customer_id` or similar link field
- [ ] C-08-18 Do referral, reward, bonus or free-credit mechanisms allow self-referral, repeated claims or farming with multiple accounts
- [ ] C-08-19 Are reconciliation and alerts in place (provider records versus the app database), and are card data or full PANs ever stored or logged by the app
- [ ] C-08-20 Does starting a payment twice (double click, refresh, retry after a timeout, second tab) charge or order twice: is a stable idempotency key per purchase attempt sent to the provider and enforced on the server, not only a disabled button; after a lost connection does the app show the real payment state instead of inviting the user to pay again

## Suspicious patterns
- `(price|amount|total|discount|unit_amount)\s*[:=]\s*(req|body|data|input|formData|searchParams)`
- `(stripe|paddle|paypal|lemonsqueezy|iyzipay)\b`
- `constructEvent\(|webhooks\.constructEvent|verifyWebhook|signature`
- `sk_test_|pk_test_|sandbox|test[_-]?mode`
- `(balance|credits?|stock|quantity)\s*[-+]?=\s*|UPDATE .*SET .*(balance|credits)`
- `success_url|successUrl|/success|payment_status`
- `parseFloat\(|toFixed\(|Number\(.*(price|amount)`
- `(coupon|promo|discount)[_-]?code`
- `refund|chargeback|dispute|charge\.refunded|customer\.subscription\.deleted`
- `(idempotency[_-]?key|idempotencyKey|Idempotency-Key)` (absence next to a charge, order or checkout creation is the signal)

## Live checks
None

## Not a finding
- Client-side price display used only for rendering, as long as the server recalculates the real amount at checkout
- Test-mode keys in `.env.example`, tests or sandbox environments that are clearly not the production configuration
- Provider-hosted checkout/billing pages where the provider enforces price and amount and the server verifies the result before granting access
- Public (publishable) provider keys used in the client by design
