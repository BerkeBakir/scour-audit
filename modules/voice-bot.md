---
module: voice-bot
title: Voice bot
model: sonnet
trigger: "livekit|twilio|verimor|vapi([^d]|$)|retell|telnyx|plivo|vonage|pipecat|deepgram|(^|[^a-z])sip([^a-z]|$)|jssip|openai.*realtime|realtime.*(voice|audio|call)|agents-realtime"
---
# Module — Voice bot

## Purpose
Verifies phone and voice-agent features: who can start a call or session, call cost limits, outbound dialing, recordings, what a caller can make the bot do or reveal, and the telephony provider credentials. A voice bot is a public endpoint that spends money per minute and speaks to anonymous people.

## Where to look
- Inbound webhook handlers and call/session creation endpoints (Twilio, Telnyx, Verimor, Vapi, Retell, LiveKit token and dispatch endpoints, SIP trunk config)
- Agent/worker code: system prompts, tool/function definitions, realtime model configuration
- Outbound call or transfer code (dial, originate, transfer, `SIP REFER`)
- Recording, transcription and storage code; consent announcements and call flow scripts
- Provider dashboards' exported config, `.env` files, dispatch rules, trunk ACLs
- Customer data lookups the bot performs (by phone number, name or ID)

## Checks
- [ ] C-VB-01 Does the inbound call endpoint authenticate requests; can a fake call or session be started
- [ ] C-VB-02 Call duration, concurrent call and daily cost ceilings
- [ ] C-VB-03 If outbound calls are possible: destination number restrictions (premium-rate and international toll fraud)
- [ ] C-VB-04 Call recording and transcripts: consent announcement, storage location and retention, access
- [ ] C-VB-05 Can the caller's words override the bot's instructions; what actions can the bot perform
- [ ] C-VB-06 Trust placed in the caller's number (caller ID spoofing)
- [ ] C-VB-07 Can another customer's information be obtained through the bot
- [ ] C-VB-08 SIP/telephony provider credentials and IP restrictions
- [ ] C-VB-09 Are provider webhooks (status callbacks, recording-ready, transcript events) verified by signature and protected against replay
- [ ] C-VB-10 Are participant/room tokens (LiveKit-style) short-lived, scoped to one room and issued only to authenticated or rate-limited requesters
- [ ] C-VB-11 What happens on failure paths: silence, timeouts, provider outage, model errors (stuck open lines that keep billing, loops, bot reading internal errors aloud)
- [ ] C-VB-12 Is personal data from calls (names, numbers, health or payment details spoken aloud) kept out of logs, analytics and prompts sent to third parties beyond what is disclosed

## Suspicious patterns
- `\b(TWILIO_AUTH_TOKEN|TWILIO_ACCOUNT_SID|LIVEKIT_API_SECRET|VAPI_API_KEY|RETELL_API_KEY|TELNYX_API_KEY|SIP_PASSWORD)\b`
- `\b(validateRequest|validate_request|X-Twilio-Signature|RequestValidator|webhook[_-]?secret|verifyWebhook)\b`
- `\b(AccessToken|createToken|generateToken|VideoGrant|roomJoin|dispatch[A-Za-z]*)\(`
- `\b(calls\.create|createCall|originate|REFER|transfer[_-]?call|outbound[_-]?(trunk|call))\b|\bdial\(`
- `\b(record|recording|recordingUrl|record_audio|transcri(pt|be)|egress)\b`
- `(req\.body\.From|\b(from_number|fromNumber|callerId|caller_id)\b|\bANI\b).*(===?|==|\bin\b|includes)`
- `\b(max_?duration|maxDuration|timeLimit|time_limit|maxCallLength|max_concurrent|concurrency)\b`
- `\b(system_?prompt|instructions|tools|function_?call|tool_?choice)\s*[:=]`

## Live checks
- Never place a call, never start a session, never send an SMS, never trigger a dial or a transfer.
- If a public webhook or token endpoint address is known and the user confirmed the site address, one unauthenticated GET or HEAD request recording the status code only is allowed; never POST a fake call event.
- Do not log in to a provider dashboard or use provider credentials found in the code.

## Not a finding
- Provider account identifiers and public phone numbers (the bot's own published number)
- Webhook endpoints that validate the provider signature, even if they are publicly reachable
- Call recording that is disclosed in an opening announcement, stored with a stated retention period and access control
- Outbound dialing restricted to an allowlist of numbers or countries, or a bot that cannot dial at all
- Caller ID used only for greeting or logging, never for authorization or data disclosure
