# Notes

Notes is a small note-sharing app built with Next.js (App Router) and Supabase.
Write notes, attach files, share them with friends, and get AI summaries.
Paid plans use credits.

## Features

- Sign up / sign in
- Create, edit and share notes with file attachments
- AI summaries of long notes
- Credit packs for summaries
- Admin panel
- Contact form

## Privacy

We take your privacy seriously. Your data is never shared with third parties.
The full text is available on the `/privacy` page (`app/privacy/page.tsx`).

## Getting started

1. Copy `.env.example` to `.env.local` and fill in the values.
2. Apply the SQL files in `supabase/migrations`.
3. `npm install && npm run dev`

See `docs/SETUP.md` for the complete deployment guide.
