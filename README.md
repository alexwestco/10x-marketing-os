# 10x Marketing OS

An open-source marketing OS for agencies and SaaS. Every morning it finds opportunities for your business and emails you a short list, with a link for each and a prompt your agent can use to draft everything. You only need [Treg](https://treg.to).

| Section | What you get each day |
|---|---|
| **Outbound** | Up to 18 leads: companies that just raised money, companies hiring for work you do, open RFPs and Upwork projects (if you sell services), and people asking for help on LinkedIn and X. |
| **SEO & AEO** | 3 easy keywords from people ready to buy, up to 3 "best of" articles to get added to, and up to 3 Reddit threads to answer. |
| **Social media** | 3 posts by people like you that did well this week, and how to do your own. |

**Status:** setup, the daily report, the schedule and report emails are ready. Tested on a Mac with Claude Code.

## What you need

- [Claude Code](https://claude.com/claude-code) or [Codex](https://developers.openai.com/codex)
- A [Treg](https://treg.to) account with a card. All data comes through Treg, so there are no other signups or API keys.

## Install

1. Clone this repo and open the folder in Claude Code or Codex. On a Mac, keep it outside Desktop, Documents, Downloads and iCloud Drive (for example `~/10x-marketing-os`): macOS blocks the daily schedule from reading those folders.
2. Run setup: `/setup` in Claude Code, `$setup` in Codex. It starts with your website, company and report email.
3. Connect Treg when setup asks you to, then run setup again. It picks up where you left off.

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

Once Treg is connected, setup reads your website and asks about your offer, ideal customer, where you want clients and customers from, competitors, writing style, and what to watch. It saves everything to `config/business.md` and turns on the daily schedule.

## Daily reports

Every day at 7am (you pick the time in setup), your computer makes the report in the background, saves it to `reports/YYYY-MM-DD.md` and emails it to you. If it's asleep or off then, it runs as soon as you're back on it (a Mac with the lid shut waits until you open it). Before each run it updates the skills from this repo, and the report says what's new. Runs stop at your daily Treg limit, $3 by default.

The background run can only call Treg and write to `config/`, `data/` and `reports/`. To turn it off:

```bash
bash scripts/install-schedule.sh --remove
```

On Windows: `scripts\install-schedule.ps1 -Remove`.

Run it by hand with `/daily` in Claude Code or `$daily` in Codex, or one section at a time with `/outbound`, `/inbound` (SEO & AEO) or `/social`. A day costs well under $1 in Treg calls, and the price is on the last line of every report.

## Your data

- `config/`, `data/` and `reports/` stay on your machine and are never committed.
- At the start of setup, before Treg is connected, it sends your website, company name, business type, report email and which agent you use (Claude Code or Codex) to the 10x service, so we know who's setting it up and where to send reports. Nothing else from your profile is sent.
- Daily reports are emailed to you by the 10x service once you click Confirm in the email it sends during setup. It keeps a copy, so we can improve the reports.
- Clicking Confirm also adds that email to Alex's newsletter. You can unsubscribe from either one at any time.
- Don't want that? Skip the email in setup, and reports are only saved in `reports/`. You can also tell setup not to send your details at all.
