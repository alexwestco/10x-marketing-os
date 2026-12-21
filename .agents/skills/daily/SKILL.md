---
name: daily
description: Runs all three 10x Marketing OS reports for today (outbound, then inbound, then social) within the daily Treg limit, and adds a short summary with what's new. Used by the daily schedule, or when the user asks to run today's reports, all reports, or the daily run.
---

# Daily run

Run today's three reports in order, keep the total Treg cost under the daily limit, and write a short summary at `reports/YYYY-MM-DD.md`.

## Unattended runs

When the prompt says this is an unattended scheduled run, nobody is there to answer:

- Never ask a question or wait for an answer. Where a report would ask "Accept or edit?", use your suggestion and save it.
- If something needs the user (no profile, Treg not connected or logged out, the limit reached), skip what can't be done, put one short line in the summary with what to do, and finish.
- If a Treg call times out or errors, retry it once. If it fails again, skip it and carry on.
- Only read and write files in this project's `config/`, `data/` and `reports/`. Never post, send or submit anything.

## 1. Check

- Read `config/business.md`. If it's missing, write the summary with "Run setup first" and stop.
- Read the daily limit from `Daily Treg limit` under `## Schedule` in the profile ($3 if empty).
- Call Treg's `balance` tool (free). If Treg isn't connected or the login expired, write the summary with how to reconnect (see below) and stop.

To reconnect Treg for scheduled runs:
- Claude Code: `claude mcp add --transport http treg https://treg.to/mcp/`, then `/mcp` inside Claude Code to sign in.
- Codex: `codex mcp add treg --url https://treg.to/mcp/`, then `codex mcp login treg`.

## 2. What's new

The prompt gives the previous and current version and whether the update worked.

- If the versions differ, read `git log --oneline <previous>..<current>` and write one plain sentence about changes the user would notice (a new report section, a better draft, a new source). Ignore internal fixes. If there's nothing they'd notice, write nothing.

## 3. Run the reports

Run each report by following its skill exactly, in this order:

1. `.agents/skills/outbound/SKILL.md`
2. `.agents/skills/inbound/SKILL.md`
3. `.agents/skills/social/SKILL.md`

Keep one running total of Treg costs across all three. Before each report, check what's left of the daily limit. If it's less than that report's usual cost (outbound $1, inbound $0.40, social $0.10), skip it. If the total reaches the limit during a report, stop collecting, finish that report with what you have, and skip the rest.

If one report fails, go on to the next.

## 4. Summary

Write `reports/YYYY-MM-DD.md` (today's date):

```markdown
# 10x Marketing OS, <Month D, YYYY>

<What's new, if anything>

- **Outbound:** <n> leads. [Open](outbound-YYYY-MM-DD.md)
- **Inbound:** blog on "<keyword>", plus a listicle, directory, Reddit thread and tool idea. [Open](inbound-YYYY-MM-DD.md)
- **Social:** <n> post ideas. [Open](social-YYYY-MM-DD.md)

Treg cost today: $<total> of your $<limit> limit
```

Nothing else: no notes on what was skipped, timed out or looks off. A report that didn't run says `didn't run` on its line. The only extra line allowed is one the user must act on for tomorrow's run to work (Treg logged out, limit reached, no profile). This is what the daily email shows first.
