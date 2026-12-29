---
module: automation-scraping
title: Automation and scraping
model: sonnet
trigger: "puppeteer|playwright([^/.]|$)|selenium|scrapy|beautifulsoup|bs4|crawlee|firecrawl|yt-dlp|youtube-dl|pytube|instaloader|instagrapi|tiktok[-_]?(api|upload|bot)|tiktokapi|youtube.*upload"
---
# Module — Automation and scraping

## Purpose
Verifies apps that scrape third-party sites, drive browsers or auto-publish content to social platforms. The risks are mostly legal and operational: terms of service, stored account sessions, copyright of what is published, bans, personal data in scraped content, and the lack of a human brake on automated posting. This module reports risk and gaps; it is not legal advice.

## Where to look
- Scraper and browser automation code (Puppeteer, Playwright, Selenium, Scrapy, BeautifulSoup, Firecrawl, yt-dlp, instagrapi)
- Publishing code and schedulers for TikTok, YouTube, Instagram and similar platforms
- Cookie jars, session or profile directories, `storageState` files, OAuth token files
- Content sources: downloaded or generated media, music, text, voices and images
- Where scraped data is stored and exposed (databases, public pages, APIs)
- Queue/cron configuration controlling rate and volume

## Checks
- [ ] C-AS-01 Do the target platforms' terms of service allow automation or scraping
- [ ] C-AS-02 Where are account cookies and session files stored
- [ ] C-AS-03 Copyright of published content (music, video, text, images, voice)
- [ ] C-AS-04 Speed and volume: risk of blocking or account suspension
- [ ] C-AS-05 Personal data inside scraped data
- [ ] C-AS-06 Human approval in automatic publishing and a brake for faulty content
- [ ] C-AS-07 Labeling obligations for AI-generated content
- [ ] C-AS-08 Republishing someone else's content and attribution
- [ ] C-AS-09 Does the scraper respect `robots.txt`, rate limits and identify itself honestly, or does it evade bot detection (proxy rotation, fingerprint spoofing, CAPTCHA solving)
- [ ] C-AS-10 Is scraped or downloaded content treated as untrusted input (HTML injected into pages without sanitizing, file names from the web, prompt injection when fed to an LLM)
- [ ] C-AS-11 Can a failure loop or retry storm hammer the target or the app's own budget (no backoff, no max retries, no kill switch, runaway proxy or API cost)
- [ ] C-AS-12 Are platform API tokens and cookies scoped, rotated and kept out of logs and out of the repository, and is a revoked or expired session handled without silently re-posting

## Suspicious patterns
- `\b(cookies?[A-Za-z_]*\.(json|txt|pkl)|storageState|user_?data_?dir|userDataDir|cookiejar|session_?id|sessionid|cookies\.txt)\b`
- `\b(puppeteer-extra-plugin-stealth|undetected[_-]?chromedriver|playwright-stealth|2captcha|anticaptcha|capsolver|proxy[_-]?rotat[A-Za-z]*)\b`
- `\b(ROBOTSTXT_OBEY\s*=\s*False|ignore_robots|robots\.txt)\b`
- `\b(setInterval|schedule\.every|cron|asyncio\.gather|Promise\.all|concurrency|DOWNLOAD_DELAY|sleep\()`
- `\b(videos\.insert|upload_video|publish|auto_?publish|post_?video|media_publish|instagrapi|login\()`
- `\b(yt-dlp|youtube_dl|pytube|download_video|ytdl)\b`
- `\b(innerHTML|dangerouslySetInnerHTML|v-html)\b.*(scrap|html|content|page)`
- `\b(email|phone|username|profile|follower)s?\b.*(scrap|crawl|extract)`

## Live checks
- Never log in to a platform, never publish, post, upload, like, follow or message, never run the scraper against a live target.
- If the user confirmed a site address and it is the app's own, request `/robots.txt` once (GET) and record the status code only.
- Do not fetch or replay stored cookies or session files; report only their location and whether they are ignored by version control.

## Not a finding
- Scraping of public data that the site's terms or API explicitly permit, or the app's own pages and data
- Automation used only in tests or CI against the app's own site (a browser driver that is only a test dependency does not open this module)
- Cookie or session files that exist only locally, are listed in `.gitignore` and never committed or uploaded
- Posting flows with a clear human approval step before publish and an option to withdraw
- Royalty-free, licensed or user-owned media with the license recorded
