---
area: 30
title: Money, time and locale
model: sonnet
double_check: false
quick_mode: false
---
# 30 — Money, time and locale

## Purpose
Verifies the correctness of the things that look simple and break at the edges: money arithmetic and rounding, currencies, time zones, expiry logic, number and date parsing, case mapping, Unicode and overflow. These bugs rarely crash the app; they quietly lose cents, expire access at the wrong moment or let two "different" users collide.

## Where to look
- Price, tax, discount, invoice and refund calculation code; database money columns
- Date/time handling: stored columns, formatting, parsing, scheduling, expiry comparisons
- Subscription renewal, quota reset, trial and invitation expiry logic
- Cron/scheduled job definitions and their configured time zone
- String comparison, search, slug and username handling
- Input parsing for numbers and dates; locale settings
- Integer types in the schema and in code for counters, amounts and ids

## Checks
- [ ] C-30-01 Are money amounts stored or calculated with floating-point numbers
- [ ] C-30-02 Is the rounding rule in one place and consistent; are cents lost
- [ ] C-30-03 Is the currency stored together with the amount; where does currency conversion happen
- [ ] C-30-04 Order of tax and discount calculation
- [ ] C-30-05 Are dates stored in UTC; where does time zone conversion happen
- [ ] C-30-06 Day boundary, end of month, leap year and daylight-saving edge cases (subscription renewal, daily quota reset)
- [ ] C-30-07 Are expiry comparisons made with the server clock
- [ ] C-30-08 Locale-sensitive case mapping (e.g. Turkish dotted/dotless i) causing comparison and search bugs
- [ ] C-30-09 Parsing of number and date formats (comma/period)
- [ ] C-30-10 Integer overflow and very large values
- [ ] C-30-11 Unicode normalization in sorting and uniqueness (look-alike usernames)
- [ ] C-30-12 Time zone of scheduled jobs
- [ ] C-30-13 Can a client-supplied amount, quantity, currency or price be negative, zero, fractional beyond the currency's decimals, or absurdly large, and is it rejected server-side (cross-reference areas 08 and 15)
- [ ] C-30-14 Are minor-unit conversions correct for currencies with zero or three decimals (JPY, KWD) rather than assuming two decimals everywhere
- [ ] C-30-15 Is the client clock or client-supplied timestamp trusted for expiry, trial, rate-limit, ordering or "created at" decisions
- [ ] C-30-16 Do lowercase/uppercase normalization and trimming happen before uniqueness checks on emails, usernames and slugs, with a matching case-insensitive unique index (cross-reference area 02 for account takeover through email variants)
- [ ] C-30-17 Are date-only values mixed with timestamps (a date shifted by a time zone offset, a `timestamp without time zone` column), or are durations computed by adding a fixed number of seconds across daylight-saving changes
- [ ] C-30-18 Do validation rules and database columns accept real people's data: names with apostrophes, hyphens, spaces, one letter or non-Latin scripts, long names, international phone numbers and addresses without a state or postal code; is it stored and displayed unchanged (no `O&#39;Brien`)

## Suspicious patterns
- `(parseFloat|Number|float|toFixed|Math\.round)\([^)]*(price|amount|total|cost|fee|tax|balance|cents)|(price|amount|total|cost|fee|tax|balance)[A-Za-z_]*\.toFixed\(`
- `(price|amount|total|cost|fee|tax|balance)[A-Za-z_]*[[:space:]]*[:=][[:space:]]*(0\.[0-9]|[0-9]+\.[0-9]{1,2}([^0-9]|$))`
- `(toLowerCase|toUpperCase|toLocaleLowerCase|toLocaleUpperCase|casefold)\(|\.(lower|upper)\(\)`
- `(new Date\(|Date\.now\(|datetime\.now\(|timestamp without time zone|getTimezoneOffset|setHours\()`
- `(timezone|time_zone|TZ|tz)[[:space:]]*[:=][[:space:]]*['"]?[A-Za-z]+/[A-Za-z_]+`
- `(parseInt|Number\.parseInt|int)\([^)]*(,|\.)|(toLocaleString|Intl\.NumberFormat|Intl\.DateTimeFormat)\(`
- `\[[aA]-[zZ](A-Z|a-z)?\]|\^\[A-Za-z` (in name, address or search validation)

## Live checks
- None

## Not a finding
- Floating-point numbers used for display-only values or analytics that never feed a charge, balance or invoice
- Local time used for purely cosmetic display in the user's own browser
- Case conversion on strings that are always ASCII identifiers (enum keys, file extensions) where locale does not matter
- Integer types that comfortably exceed the realistic range of the value (for example a 64-bit counter), with no sign of conversion to a smaller type
- Rounding differences below the smallest currency unit that are applied consistently and documented
- ASCII-only rules on technical identifiers such as slugs and usernames, when stated to the user
