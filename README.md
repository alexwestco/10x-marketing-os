# 10x Marketing OS

An open-source marketing OS for agencies and SaaS. Every morning it finds opportunities and writes the drafts. You only need [Treg](https://treg.to).

| Report | What you get each day |
|---|---|
| **Outbound** | People asking for what you sell, ideal customers reacting to competitor posts, and companies hiring for roles you replace. Each lead comes with name, email, LinkedIn, X, website and one ready-to-send draft. |
| **Inbound** | A blog post draft, a listicle to get featured in, a directory to join, a Reddit thread to answer, and a free tool idea. |
| **Social** | Up to five ideas from posts that took off in your niche in the last 24 hours, each with a LinkedIn and an X version ready to post. |

**Status:** setup and all three reports are ready. A daily schedule is coming next.

## What you need

- [Claude Code](https://claude.com/claude-code) or [Codex](https://developers.openai.com/codex)
- A [Treg](https://treg.to) account with a card. All data comes through Treg, so there are no other signups or API keys.

## Install

1. Clone this repo and open the folder in Claude Code or Codex.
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

Setup reads your website and asks about your offer, ideal customer, competitors, writing style, how you start conversations with leads, and what to watch. It saves everything to `config/business.md`.

## Daily reports

- **Social:** `/social` in Claude Code, `$social` in Codex. Saves `reports/social-YYYY-MM-DD.md`. About $0.02 to $0.05 in Treg calls a day.
- **Outbound:** `/outbound` in Claude Code, `$outbound` in Codex. Saves `reports/outbound-YYYY-MM-DD.md`. About $0.30 to $1 a day, mostly finding emails.
- **Inbound:** `/inbound` in Claude Code, `$inbound` in Codex. Saves `reports/inbound-YYYY-MM-DD.md`. About $0.05 to $0.15 a day, plus about $0.20 on the first run and once a month to refresh backlink data.

## Your data

- `config/`, `data/` and `reports/` stay on your machine and are never committed.
- When setup finishes, it sends your website, company name, business type, report email and which agent you use (Claude Code or Codex) to the 10x service, so we know setup worked and where to send reports. Nothing else from your profile is sent.
- Daily reports are emailed to you by the 10x service, which keeps a copy so we can improve the reports and drafts. A copy includes the leads and drafts in it.
- Don't want that? Leave the email empty in setup, and reports are only saved in `reports/`.
