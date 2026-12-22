---
name: outbound
description: Daily outbound opportunities for 10x Marketing OS. Finds companies that just raised money, companies hiring for work the user does, open RFPs, Upwork projects, and people on LinkedIn and X asking for help, and lists up to 3 of each in one short line with a link. Use when the user runs outbound, asks for today's leads or opportunities, or when the daily schedule runs it.
---

# Outbound

Find up to 18 opportunities, 3 of each type, and write them as the `## Outbound` section of `reports/YYYY-MM-DD.md`.

Read `.agents/skills/daily/FORMAT.md` first and follow it exactly.

## Rules

- Read `config/business.md` first. If it's missing, tell the user to run setup (`/setup` in Claude Code, `$setup` in Codex) and stop.
- `Services` under `## Outbound` is what the user sells, in plain words like design, marketing or software. If it's empty, take it from the offer. Every item must be work the user could do, named with one of these services: "might need cold email help", not "marketing help", when they sell cold email.
- Every item must also fit `Ideal customer`: the kind of company, the size, the place. Ask "would this company buy from this user this month?" If the answer is a stretch, drop it. When few companies fit, list fewer.
- Start with the last 24 hours. If a type has fewer than 3 good ones, go back day by day, up to 7 days. RFPs can be older, as long as they're still open.
- Open every source page before listing it, and check it's still open. Use `treg.web.extract` with `{"url": "<url>"}` (about $0.0004).
- Never repeat: skip anything in `data/outbound-seen.json`.
- Never contact anyone.
- Collect about 8 candidates per type, then keep the 3 best: clear need, a real budget or fresh money, small enough to hire outside help. Fewer good ones beat 3 weak ones.

A run costs about $0.05 to $0.15 in Treg calls. If it passes $1, stop collecting and write what you have. Results can be large: pull out the fields you need with `jq`. If a call fails, retry it once, then move on.

Google searches below use `treg.google.serp.organic:free` with `{"q": "...", "limit": 10}` (30 free a day). When the free ones run out, keep going with the same id without `:free` (about $0.0006). Never stop a type early because of it.

## 1. Recently Funded

- Read `https://www.finsmes.com/category/usa` and `https://www.finsmes.com/category/uk` with `treg.web.extract`. They list the newest rounds with the company, place, amount and date. For more, read `https://www.eu-startups.com/category/funding/`.
- Choose rounds by what the user sells. Someone selling lead generation wants startups that sell to other businesses and now have to find customers. Someone selling design wants a product or site that has to look better.
- Keep pre-seed to Series B, or up to about $40M. Drop private equity deals, debt, grants, funds, biotech labs and public companies.
- For each pick, search Google for `"<company>" raises <amount>` to find the announcement and the company's website, and open both. The announcement says what the money is for, and the website shows what they'd need.
- If those pages are down: `fundable.deals.search` with `{"deal": {"financing_types": [{"type": "SEED"}, {"type": "SERIES_A"}], "date_start": "<7 days ago>", "date_end": "<today>"}, "page_size": 5}` ($0.06 a row, so $0.30).

## 2. Actively Hiring

`hirebase.jobs.search` with this as `body` ($0.0015 a job, charged only for jobs returned):

`{"job_titles": [<3 to 5 roles from Hiring roles>], "keywords": [<2 to 4 words for the kind of company in Ideal customer, like "marketing agency" or "SaaS">], "geo_locations": [<every main country in Ideal customer; for Europe use the UK, Ireland, Germany, France, Netherlands, Spain, Switzerland and Sweden>], "days_ago": 7, "exclude_job_board": ["linkedin"], "sort_by": "date_posted", "limit": 15}`

One call per kind of company in `Ideal customer`, two at most. `keywords` only ranks, so check each company really is that kind. Put the kind of company the user mostly sells to first: an agency hiring its first salesperson is a better lead for someone who sells to agencies than a big software company. Drop recruiters, agencies that sell the same thing as the user, and companies over 1,000 people. The row has the pay, the place, the company size and the job text.

## 3. RFP

Only if the user sells services that organizations buy this way. If one search shows nothing real, skip this type. Search Google for `"request for proposals" <service> "proposals due" after:<30 days ago>`, once per service, with words like website redesign, branding, marketing services, web application or app development. Open the organization's own page and link to that one, not to a paid bid site. Keep it only if the due date is at least 5 days away. Skip PDFs you can't read.

## 4. Upwork

Only if the user sells services. Search Google for `site:upwork.com/freelance-jobs/apply <service words> after:<7 days ago>`, once per service. Open each one for the budget and what they want. Search twice with different words for the service. Skip jobs that are closed, pay far less than the user charges, pay only commission, already have a hire, or already have 50+ proposals. If the user is an agency, skip jobs that say no agencies.

## 5. LinkedIn Signal

`treg.linkedin.search.posts` with `{"q": "\"<phrase>\"", "date_posted": "last-week", "sort": "date"}` (about $0.004), one phrase per call. Never join phrases with OR: it hides most results. Use the full words people write, like "lead generation agency" and not "lead gen agency". Search each of `Buying phrases`, and for phrases built from `Services`, like `"looking for" "<service> agency"`, `"recommend a <service> agency"`, `"looking for a <service> freelancer"`. Make at least 5 of these searches. Prefer the newest posts.

About 1 post in 20 is a real buyer, so read every post before deciding there are none. "We're looking for a <service> agency to partner with" is a buyer when they pay for the work. So is a "we're hiring" post that says agencies or freelancers are welcome. Keep only posts where the author wants to pay someone for work the user does. Drop people selling, job seekers, recruiters, commission-only or revenue-share offers, and full-time jobs.

## 6. X Signal

`treg.x.search.posts` with `{"q": "(\"looking for a <role>\" OR \"need a <role>\" OR \"recommend a <role>\") since:<date> -filter:replies lang:en"}` (about $0.001), once per service, with the words a buyer of that service would use. Same filter as LinkedIn. Most results are designers and developers advertising themselves: drop them.

## 7. Save

Order: Recently Funded, Actively Hiring, RFP, Upwork, LinkedIn Signal, X Signal.

Then add each item to `data/outbound-seen.json`, creating it if needed: `companies` for company domains, `posts` for RFP, Upwork, LinkedIn and X links. Each entry is `{"item": "...", "date": "YYYY-MM-DD"}`. Leave other lists in the file as they are.

Reply with the section as written and what it cost. Nothing else.
