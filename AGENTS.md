# 10x Marketing OS

Open-source marketing OS for agencies and SaaS. It runs as agent skills in Claude Code or Codex and uses Treg for all outside data. Each day it writes one short list of opportunities, with a link for each. It has no drafts, just a prompt at the bottom that gets them:

- **Outbound:** up to three each of recently funded companies, companies hiring, RFPs, Upwork projects, and people asking on LinkedIn and X.
- **SEO & AEO:** three easy keywords from people ready to buy, up to three listicles to get added to and up to three Reddit threads to answer.
- **Social media:** three posts by people like the user that did well this week, and how to do their own.

The format and writing rules are in `.agents/skills/daily/FORMAT.md`.

## Layout

| Path | Owner | Notes |
|---|---|---|
| `.agents/skills/` | Project | The skills. Replaced on every update. `.claude/skills` links here. |
| `config/` | User | Their business, voice and settings. Never committed, never overwritten by updates. |
| `data/` | User | Items already shown, so reports don't repeat. Never committed. |
| `reports/` | User | Daily reports. Never committed. |
| `scripts/` | Project | The daily schedule: `install-schedule` turns it on or off, `daily` runs it, `send-report` emails the day's report. |

## Rules

- Get all outside data through Treg: its MCP tools (`catalog_search`, `catalog_get`, `call`) or the `treg` CLI. Find endpoints by describing the job to `catalog_search`, and prefer the routed `treg.*` ids.
- Tell the user the price before any Treg call over $0.01 or any loop of calls.
- Never send, post or publish anything for the user.
- Never invent facts about the user, their clients or their leads. Mark guesses as guesses.
- Read `config/business.md` before any report. If it is missing, ask the user to run setup first.
- User preferences belong in `config/`, not in the skills, so updates never conflict with them.
