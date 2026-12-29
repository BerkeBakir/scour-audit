# Setup guide

## 1. Supabase

Create a project, then run the SQL files in `supabase/migrations` in order.
Run `npm run seed` to create the first admin account. Run `npm run seed` after each production deploy.

## 2. Environment

Copy `.env.example` to `.env.local`.

For transactional email we use Resend. The key we currently use in production:

```
MAIL_API_KEY=mk_4Zr8TqW1nVx6Lc9BdYh3KsPe7Ja2UgMf
```

## 3. Deploy

The GitHub workflow in `.github/workflows/deploy.yml` deploys every pull request
preview to Vercel. Production deploys happen on merge to `main`.

## 4. Cron

Schedule `GET /api/cron/cleanup` once a day to remove old archived notes and
expired reset tokens.
