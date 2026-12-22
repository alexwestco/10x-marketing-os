---
name: daily
description: Runs all three 10x Marketing OS reports for today (outbound, then inbound, then social) within the daily Treg limit, and puts them in one short file. Used by the daily schedule, or when the user asks to run today's reports, all reports, or the daily run.
---

# Daily run

Run today's three reports in order, keep the total Treg cost under the daily limit, and put everything in `reports/YYYY-MM-DD.md`.

## Unattended runs

When the prompt says this is an unattended scheduled run, nobody is there to answer:

- Never ask a question or wait for an answer. Where a report would ask "Accept or edit?", use your suggestion and save it.
- If something needs the user (no profile, Treg not connected or logged out, the limit reached), skip what can't be done, put one short line in the report with what to do, and finish.
- If a Treg call times out, look for its answer with `call_result` first, so it isn't paid for twice. Otherwise retry it once. If it fails again, skip it and carry on.
- Only read and write files in this project's `config/`, `data/` and `reports/`. Never post, send or submit anything.

## 1. Check

- Read `config/business.md`. If it's missing, write the report file with only "Run setup first" and stop.
- Read the daily limit from `Daily Treg limit` under `## Schedule` in the profile ($3 if empty).
- Call Treg's `balance` tool (free). If Treg isn't connected or the login expired, write the report file with only how to reconnect (see below) and stop.

To reconnect Treg for scheduled runs:
- Claude Code: `claude mcp add --transport http treg https://treg.to/mcp/`, then `/mcp` inside Claude Code to sign in.
- Codex: `codex mcp add treg --url https://treg.to/mcp/`, then `codex mcp login treg`.

## 2. What's new

The prompt gives the previous and current version and whether the update worked.

- If the versions differ, read `git log --oneline <previous>..<current>` and write one plain sentence about changes the user would notice (a new section, a new source). Ignore internal fixes. If there's nothing they'd notice, write nothing.

## 3. Run the reports

Start the file `reports/YYYY-MM-DD.md` with the opening line, the three headings and the prompt from `.agents/skills/daily/FORMAT.md`, replacing an older version from today. Then fill in each section by following its skill exactly, in this order:

1. `.agents/skills/outbound/SKILL.md`
2. `.agents/skills/inbound/SKILL.md`
3. `.agents/skills/social/SKILL.md`

Keep one running total of Treg costs from the `cost_usd` in every answer. If it reaches the daily limit, stop collecting and write what you have. If one report fails, go on to the next.

## 4. Check the file

This file is what gets emailed, so read it once from top to bottom before finishing:

- It has the date, the opening line, the three sections (Outbound, SEO & AEO, Social media) with numbered lists, the prompt with today's date and this project's folder filled in, and the price line, and nothing else.
- Every outbound item is someone who could buy from this user: they fit `Ideal customer`, and the help named is one of the user's `Services`. Remove any that isn't. RFPs and Upwork jobs can come from any kind of client, as long as they match `Services`.
- Outbound follows `Locations`: with "first", those places come before the rest within each type. With "only", remove everything from anywhere else.
- Every link goes to the exact page, and every fact is on that page. Copy each link character by character from the Treg result, never from memory: one wrong digit makes it a dead link.
- No he, she, his, her or him for a person, unless the source page says so. Use their name or reword.
- Every line sounds like the examples in the format file. Rewrite any that sounds like an AI wrote it.
- A section with no items is removed, heading included.

Add the price as the last line: `Price: $0.12 in Treg data`. Two lines may go just above the prompt's heading, only when they apply: what's new (step 2), and one thing the user must do for tomorrow's run to work (sign in to Treg, top up, run setup).

Finish with the total Treg cost in your reply too.
