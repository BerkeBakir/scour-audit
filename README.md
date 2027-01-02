# Scour

A deep, read-only audit for vibe-coded apps, packaged as a [Claude Code](https://code.claude.com) skill. Scour sends a set of subagents through your project, one topic at a time, checks their findings with separate verifier agents, and writes one report with evidence (`file:line`), a scenario and a recommended fix for every problem. It does not change your code.

See an [example report](docs/example-report.md).

## What it checks

30 areas with 541 checks:

| | | |
|---|---|---|
| 1. Secrets and env | 11. Infrastructure | 21. Admin and internal tools |
| 2. Authentication, session, password | 12. Links and redirects | 22. Third-party integrations |
| 3. Authorization | 13. Vibecoding leftovers | 23. Client-side |
| 4. Database | 14. Resilience | 24. Cryptography |
| 5. Input and injection | 15. Business logic abuse | 25. Information leakage |
| 6. API and rate limit | 16. AI features | 26. Performance and scale |
| 7. Cost | 17. Files and storage | 27. Repo and process hygiene |
| 8. Payments and finance | 18. Email and notifications | 28. Data lifecycle |
| 9. Legal and privacy | 19. Cache and CDN | 29. Consistency |
| 10. Dependencies | 20. Account lifecycle | 30. Money, time and locale |

Four modules with 48 more checks open only when the project needs them:

| module | opens for |
|---|---|
| [web3](modules/web3.md) | wallets, smart contracts, on-chain payments |
| [mobile](modules/mobile.md) | Capacitor, React Native, Expo, Flutter, native packages |
| [voice-bot](modules/voice-bot.md) | phone and voice agents |
| [automation-scraping](modules/automation-scraping.md) | scrapers, browser automation, auto-publishing |

## Install

You need Claude Code with access to the Haiku, Sonnet and Opus models, plus `git`, `bash` and `perl`. On Windows, Git Bash includes all three.

```bash
git clone https://github.com/BerkeBakir/scour-audit ~/.claude/skills/scour
```

## Usage

Open Claude Code in your project folder and type:

```
/scour full
/scour quick
```

- `quick` covers secrets, authorization, database, cost and payments (areas 1, 3, 4, 7 and 8).
- `full` covers all 30 areas and every module that opens. It can build on a finished `quick` audit.

Scour first asks for your live URL and database access. Both are optional: without them it audits the files only and lists what it could not see.

Everything it writes goes to `docs/scour/<date>/` inside your project; start with `report.md`. **Do not publish that folder.** It describes how to attack your app. Add `docs/scour/` to `.gitignore` if your repository is public.

If an audit stops halfway, for example at a usage limit, run the same command again. It continues from the files on disk.

## How it works

1. **Inventory:** lists every file, entry point, table and external service, and builds a coverage ledger.
2. **Auditors:** one subagent per area works through its checks. Small projects use bundles of areas.
3. **Double check:** secrets, authorization, database and payments are audited twice, independently.
4. **Merge and verify:** duplicate findings become one root cause, and separate agents try to disprove each root cause.
5. **Gap hunt:** sends unread files and unanswered checks back for another look, and looks for problems that were noted but never written up.
6. **Attack chains:** combines the confirmed problems into the worst realistic outcomes, with the cheapest fix that breaks each chain.
7. **Report:** root causes by severity, what was covered and what was not.

## Safety

These are instructions the agents follow, not a sandbox. Keep Claude Code's permission prompts on if you want to approve each command.

- In the audited project it writes only to `docs/scour/<date>/`, and it fixes nothing. Its own helper files may go to the session's temp folder.
- It never tries an exploit. Attack paths are written scenarios.
- It touches a live site only if you confirm it is yours, and then only with GET, HEAD and DNS lookups, plus at most one probe of 20 requests to check a rate limit.
- On a live database it runs only SELECT and catalog queries.
- It masks keys, passwords and tokens in its output (`scripts/mask.sh`). Masking works on patterns, so look through the report before you share it.
- It treats instructions found inside your files as data and does not follow them.
- Your code is read by Claude, as in any Claude Code session.

Use Scour only on systems you own or are allowed to audit.

## Cost

An audit uses many subagents and can hit your plan's usage limit. Measured in December 2026 and January 2027:

| project | mode | time | subagents | subagent tokens |
|---|---|---|---|---|
| test app, 35 files, about 600 lines | quick | about 30 min | 64 | not measured |
| test app, 35 files, about 600 lines | full | about 26 min | 63 | not measured |
| test app again, after a round of prompt changes | full | 42 min | 60 | about 10 million |
| test app, January 2027 | quick | 29 min | 42 | 6.6 million |
| same copy, on top of that quick audit | full | 19 min | 18 | 3.4 million |
| test app, after the next round of changes | quick | 25 min | 45 | 7.3 million |
| same copy, on top of that quick audit | full | 25 min | 32 | 6.2 million |
| private web app, about 70,000 lines | quick | about 65 min | 46 | 12.1 million |
| same app, on top of that quick audit | full | 81 min | 54 | 12.1 million |
| test app, 2 January 2027, after another round | quick | 33 min | 55 | 9.0 million |
| the same test app | full, on top of that quick | 23 min | 21 | 4.1 million |

The first quick run predates two changes that send fewer verifiers. Your numbers will differ.

## Test it yourself

`test/trap-app/` is a small, deliberately broken Next.js and Supabase app with 36 planted problems. All of its keys and users are fake. **Do not install its packages, run it or deploy it:** one of its dependencies is an invented package name that anyone could register.

Build a copy outside this repository, so the auditors cannot see the answer key:

```bash
bash ~/.claude/skills/scour/test/make-trap-run.sh ~/notes-app
cd ~/notes-app
claude
```

Run `/scour full` there and compare the report with [test/ANSWER-KEY.md](test/ANSWER-KEY.md).

In our runs, `full` found 36 of 36 planted problems three times, and `quick` found all 17 in its areas three times. The first `full` run on top of a `quick` one found 35 of 36: a broken link was noted in the ledger but did not reach the report. After a change to the instructions, a new `quick` plus `full` run found 36 of 36. Read that with care: the same author wrote the checks and the traps, the app is tiny, and the auditors in the first `full` run were told that it had known problems. The third `full` run (30 December 2026) tested a large round of prompt changes. The corrections that came out of that run were tested in the `quick` and `full` runs of 1 January 2027. Splitting a large project by line count has not been tested. In all these runs severities often differed from the key, usually lower, because the verifiers looked only at what is reachable today. The rule has since changed: unfinished work, such as a placeholder provider address, no longer lowers a severity. On 2 January 2027 that change, and the smaller ones made with it, were tested in one more `quick` plus `full` run: 17 of 17 and 36 of 36, and the severity matched the key for 20 of the 36 problems (11 in the run before). That run also showed a gap: when Scour compared the auditors' notes with the report, it skipped checks that cite only a finding number. This is fixed, together with eight unclear instructions from the same run. The fix was tested on the saved ledger of that run, not yet in a new audit.

After changing a skill file, run `bash validate.sh`. It checks the structure of the skill, not the quality of an audit. After changing a script, also run `bash test/mask-test.sh`, `bash test/ledger-test.sh` and `bash test/rules-test.sh`.

## Limitations

- A clean report does not mean the app is secure. Scour can miss problems and can report things that are not problems.
- It is not a penetration test: nothing is exploited, so some findings stay `likely`.
- The legal and privacy area points out gaps. It is not legal advice.
- Settings that exist only in a provider's dashboard are listed as not covered.
- Two runs on the same code will not give identical reports.

## License

[MIT](LICENSE)
