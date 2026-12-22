---
name: inbound
description: Daily SEO and AEO opportunities for 10x Marketing OS. Finds 3 easy keywords that buyers search when they're ready to hire or buy, with US volume, difficulty and a suggested page title. Use when the user runs inbound, asks for today's SEO, AEO or keyword ideas, or when the daily schedule runs it.
---

# SEO & AEO

Find 3 keywords worth a page, and write them as the `## SEO & AEO` section of `reports/YYYY-MM-DD.md`.

Read `.agents/skills/daily/FORMAT.md` first and follow it exactly.

## Rules

- Read `config/business.md` first. If it's missing, tell the user to run setup (`/setup` in Claude Code, `$setup` in Codex) and stop.
- Volume and difficulty always come from a tool. Never estimate them.
- Never repeat: skip keywords under `blog` in `data/inbound-seen.json`.

## 1. The keyword list

Reuse `data/inbound-service-keywords.json`. Rebuild it only when it's missing, older than 30 days, or has fewer than 3 unused keywords left (about $0.05).

1. Write about 40 keywords someone types when they're ready to pay:
   - Agencies and services: `<audience or platform> <service> agency`, `company`, `services` or `consultant`. For example `SaaS web design agency`, `MVP development agency`, `Webflow agency`.
   - SaaS: `<category> software for <audience>`, `<competitor> alternative`, `best <category> tool`.
2. Add more like them: `treg.google.keywords.ideas` with `{"keyword": "<seed>", "limit": 20}` for the 3 best seeds.
3. Get US volume and difficulty for all of them in one call with `serpstat.google.keywords.volume` (check its params with `catalog_get`; the US database is `g_us`; about $0.0005 a keyword).
4. Keep keywords with 20 or more searches a month and difficulty of 20 or less. Drop brand names, jobs, courses and "what is" questions. Save them with volume, difficulty and today's date.

## 2. Pick 3

Best buyers first, then volume, then low difficulty. Make them 3 different services or audiences.

The title names a narrow angle the user can win, not the keyword again: `B2B SaaS SEO Services for Demo and Trial Growth`. Under 60 characters.

## 3. Save

Write the section, then add the 3 keywords to `blog` in `data/inbound-seen.json` as `{"item": "...", "date": "YYYY-MM-DD"}`, creating the file if needed.

Reply with the section as written and what it cost. Nothing else.
