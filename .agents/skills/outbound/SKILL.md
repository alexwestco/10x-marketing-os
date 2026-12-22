---
name: outbound
description: Daily outbound opportunities for 10x Marketing OS. Finds companies that just raised money, companies hiring for work the user does, open RFPs, Upwork projects, and people on LinkedIn and X asking for help, and lists up to 3 of each in one short line with a link. Use when the user runs outbound, asks for today's leads or opportunities, or when the daily schedule runs it.
---

# Outbound

Find up to 18 opportunities, 3 of each type, and write them as the `## Outbound` section of `reports/YYYY-MM-DD.md`.

Read `.agents/skills/daily/FORMAT.md` first and follow it exactly.

## Rules

- Read `config/business.md` first. If it's missing, tell the user to run setup (`/setup` in Claude Code, `$setup` in Codex) and stop.
- `Services` under `## Outbound` is what the user sells, in plain words like design, marketing or software. If it's empty, take it from the offer. Every item must be work the user could do. If they sell more than one, cover all of them across the 3 items of each type.
- Start with the last 24 hours. If a type has fewer than 3 good ones, go back day by day, up to 7 days. RFPs can be older, as long as they're still open.
- Open every source page before listing it, and check it's still open. Use `treg.web.extract` with `{"url": "<url>"}` (about $0.0004).
- Never repeat: skip anything in `data/outbound-seen.json`.
- Never contact anyone.
- Collect about 8 candidates per type, then keep the 3 best: clear need, a real budget or fresh money, small enough to hire outside help. Fewer good ones beat 3 weak ones.

A run costs about $0.05 to $0.15 in Treg calls. If it passes $1, stop collecting and write what you have. Results can be large: pull out the fields you need with `jq`. If a call fails, retry it once, then move on.

Google searches below use `treg.google.serp.organic:free` with `{"q": "...", "limit": 10}` (30 free a day, then the same id without `:free`, about $0.0006).

## 1. Recently Funded

- Read `https://www.finsmes.com/category/usa` and `https://www.finsmes.com/category/uk` with `treg.web.extract`. They list the newest rounds with the company, place, amount and date. For more, read `https://www.eu-startups.com/category/funding/`.
- Keep pre-seed to Series B, or up to about $40M. Drop private equity deals, debt, grants, funds, biotech labs and public companies.
- For each pick, search Google for `"<company>" raises <amount>` to find the announcement and the company's website, and open both. The announcement says what the money is for, and the website shows what they'd need.
- If those pages are down: `fundable.deals.search` with `{"deal": {"financing_types": [{"type": "SEED"}, {"type": "SERIES_A"}], "date_start": "<7 days ago>", "date_end": "<today>"}, "page_size": 5}` ($0.06 a row, so $0.30).

## 2. Actively Hiring

`hirebase.jobs.search` with this as `body` ($0.0015 a job, charged only for jobs returned):

`{"job_titles": [<3 to 5 roles from Hiring roles>], "location_types": ["Remote"], "days_ago": 2, "exclude_job_board": ["linkedin"], "sort_by": "date_posted", "limit": 15}`

One call per service, so each gets its own roles. Raise `days_ago` to 7 if it returns too few. Drop recruiters, agencies that sell the same thing as the user, and companies over 1,000 people. The row has the pay, the place, the company size and the job text.

## 3. RFP

Only if the user sells services. Search Google for `"request for proposals" <service> "proposals due" after:<30 days ago>`, once per service, with words like website redesign, branding, marketing services, web application or app development. Open the organization's own page and link to that one, not to a paid bid site. Keep it only if the due date is at least 5 days away. Skip PDFs you can't read.

## 4. Upwork

Only if the user sells services. Search Google for `site:upwork.com/freelance-jobs/apply <service words> after:<7 days ago>`, once per service. Open each one for the budget and what they want. Skip jobs that are closed, already have a hire, or already have 50+ proposals. If the user is an agency, skip jobs that say no agencies.

## 5. LinkedIn Signal

`treg.linkedin.search.posts` with `{"q": "\"<phrase>\"", "date_posted": "last-day", "sort": "date"}` (about $0.004) for each of `Buying phrases`, and for phrases like `"looking for an agency"`, `"recommend an agency"`, `"looking for a freelance <role>"`. Use `last-week` if there are too few.

About 1 post in 20 is a real buyer. Keep only posts where the author wants to pay someone for work the user does. Drop people selling, job seekers, recruiters, "agency partner" posts and full-time jobs.

## 6. X Signal

`treg.x.search.posts` with `{"q": "(\"looking for a <role>\" OR \"need a <role>\" OR \"recommend a <role>\") since:<date> -filter:replies lang:en"}` (about $0.001), once per service. Same filter as LinkedIn. Most results are designers and developers advertising themselves: drop them.

## 7. Save

Order: Recently Funded, Actively Hiring, RFP, Upwork, LinkedIn Signal, X Signal.

Then add each item to `data/outbound-seen.json`, creating it if needed: `companies` for company domains, `posts` for RFP, Upwork, LinkedIn and X links. Each entry is `{"item": "...", "date": "YYYY-MM-DD"}`. Leave other lists in the file as they are.

Reply with the section as written and what it cost. Nothing else.
