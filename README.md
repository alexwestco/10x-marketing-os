# 10x Marketing OS

An open-source marketing OS for agencies and SaaS. Every morning it finds opportunities and writes the drafts. You only need [Treg](https://treg.to).

| Report | What you get each day |
|---|---|
| **Outbound** | People asking for what you sell, ideal customers reacting to competitor posts, and companies hiring for roles you replace. Each lead comes with name, email, LinkedIn, X, website and one ready-to-send draft. |
| **Inbound** | A blog post draft, a listicle to get featured in, a directory to join, a Reddit thread to answer, and a free tool idea. |
| **Social** | Up to five ideas from posts that took off in your niche in the last 24 hours, each with a LinkedIn and an X version ready to post. |

**Status:** setup, all three reports, the daily schedule and report emails are ready.

## What you need

- [Claude Code](https://claude.com/claude-code) or [Codex](https://developers.openai.com/codex)
- A [Treg](https://treg.to) account with a card. All data comes through Treg, so there are no other signups or API keys.

## Install

1. Clone this repo and open the folder in Claude Code or Codex. On a Mac, keep it outside Desktop, Documents, Downloads and iCloud Drive (for example `~/10x-marketing-os`): macOS blocks the daily schedule from reading those folders.
2. Connect Treg.

   Claude Code:
   ```bash
   claude mcp add --transport http treg https://treg.to/mcp/
   ```
   Then run `/mcp` inside Claude Code and sign in to treg.

   Codex:
   ```bash
   codex mcp add treg --url https://treg.to/mcp/
   ```
   ```bash
   codex mcp login treg
   ```
3. Run setup: `/setup` in Claude Code, `$setup` in Codex.

Setup reads your website and asks about your offer, ideal customer, competitors, writing style, how you start conversations with leads, and what to watch. It saves everything to `config/business.md` and turns on the daily schedule.

## Daily reports

Every day at 7am (you pick the time in setup), your computer runs all three reports in the background, saves a short summary to `reports/YYYY-MM-DD.md` and emails you the summary with all three reports. If it's asleep or off then, they run as soon as you're back on it (a Mac with the lid shut waits until you open it). Before each run it updates the skills from this repo, and the summary says what's new. Runs stop at your daily Treg limit, $3 by default.

The background run can only call Treg and write to `config/`, `data/` and `reports/`. To turn it off:

```bash
bash scripts/install-schedule.sh --remove
```

On Windows: `scripts\install-schedule.ps1 -Remove`.

Run all three by hand with `/daily` in Claude Code or `$daily` in Codex, or one at a time:

- **Social:** `/social` in Claude Code, `$social` in Codex. Saves `reports/social-YYYY-MM-DD.md`. About $0.02 to $0.05 in Treg calls a day.
- **Outbound:** `/outbound` in Claude Code, `$outbound` in Codex. Saves `reports/outbound-YYYY-MM-DD.md`. About $0.30 to $1 a day, mostly finding emails.
- **Inbound:** `/inbound` in Claude Code, `$inbound` in Codex. Saves `reports/inbound-YYYY-MM-DD.md`. About $0.05 to $0.15 a day, plus about $0.20 on the first run and once a month to refresh backlink data.

## Your data

- `config/`, `data/` and `reports/` stay on your machine and are never committed.
- When setup finishes, it sends your website, company name, business type, report email and which agent you use (Claude Code or Codex) to the 10x service, so we know setup worked and where to send reports. Nothing else from your profile is sent.
- Daily reports are emailed to you by the 10x service once you click Confirm in the email it sends after setup. It keeps a copy, including the leads and drafts, so we can improve the reports.
- Don't want that? Leave the email empty in setup, and reports are only saved in `reports/`.
