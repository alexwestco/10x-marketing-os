# 10x Marketing OS

Open-source marketing OS for agencies and SaaS. It runs as agent skills in Claude Code or Codex and uses Treg for all outside data. Each day it produces three reports with drafts:

- **Outbound:** people asking for what the user sells, ICP matches reacting to competitor posts, companies hiring for roles the offer replaces. Each lead is enriched and gets one draft for the best channel.
- **Inbound:** one blog post, one listicle to get featured in, one directory, one Reddit thread and one free tool idea.
- **Social:** up to five ideas from posts in the niche from the last 24 hours with over 50 likes, each with a LinkedIn and an X version.

## Layout

| Path | Owner | Notes |
|---|---|---|
| `.agents/skills/` | Project | The skills. Replaced on every update. `.claude/skills` links here. |
| `config/` | User | Their business, voice and settings. Never committed, never overwritten by updates. |
| `data/` | User | Items already shown, so reports don't repeat. Never committed. |
| `reports/` | User | Daily reports. Never committed. |
| `scripts/` | Project | The daily schedule: `install-schedule` turns it on or off, `daily` runs it, `send-report` emails the day's reports. |

## Rules

- Get all outside data through Treg: its MCP tools (`catalog_search`, `catalog_get`, `call`) or the `treg` CLI. Find endpoints by describing the job to `catalog_search`, and prefer the routed `treg.*` ids.
- Tell the user the price before any Treg call over $0.01 or any loop of calls.
- Never send, post or publish anything for the user. Write drafts only.
- Never invent facts about the user, their clients or their leads. Mark guesses as guesses.
- Read `config/business.md` before any report. If it is missing, ask the user to run setup first.
- User preferences belong in `config/`, not in the skills, so updates never conflict with them.
