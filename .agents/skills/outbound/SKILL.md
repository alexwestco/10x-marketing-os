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
- Every item must also fit `Ideal customer`: the kind of company and the size. Ask "would this company buy from this user this month?" If the answer is a stretch, drop it. When few companies fit, list fewer. RFPs and Upwork are the exception: these buyers already have a budget and are asking, so any kind of client is fine when the work fits.
- `Locations` decides where every type of lead comes from. It has two forms:
  - **`<places> first, then everywhere else`:** good leads in those places go first, and the rest only fill the spots left. All the places on the list count the same. No country shown means it goes after them.
  - **`Only <places>`:** leave out everything else, even when that means fewer leads or none. No country shown means leave it out, unless the company's website or the person's profile shows it.
  - Go by where the company or client is based, as the page says it. A city is enough: Paris means France. Never guess it from a name or a language. A weak lead in the right place is still a weak lead: drop it.
  - EU means the EU countries. If `Locations` is empty, treat every place the same.
- Start with the last 24 hours. If a type has fewer than 3 good ones, go back day by day, up to 7 days. RFPs can be older, as long as they're still open.
- Open every source page before listing it, and check it's still open. Use `treg.web.extract` with `{"url": "<url>"}` (about $0.0004).
- Never repeat: skip anything in `data/outbound-seen.json`.
- Never contact anyone.
- Collect about 8 candidates per type, then keep the 3 best: clear need, a real budget or fresh money, small enough to hire outside help. Fewer good ones beat 3 weak ones.

A run costs about $0.05 to $0.15 in Treg calls. If it passes $1, stop collecting and write what you have. Results can be large: pull out the fields you need with `jq`. If a call fails, retry it once, then move on.

Google searches below use `treg.google.serp.organic:free` with `{"q": "...", "limit": 10}` (30 free a day). When the free ones run out, keep going with the same id without `:free` (about $0.0006). Never stop a type early because of it.

## 1. Recently Funded

- Read one page per place in `Locations` with `treg.web.extract`: `https://www.finsmes.com/category/<place>`, with `usa`, `uk`, `canada`, `australia`, `singapore`, `uae`, or a country name like `france` or `germany`. For the EU, read `https://www.eu-startups.com/category/fundin/` (spelled that way). Read all of them before picking. They list the newest rounds with the company, place, amount and date. For everywhere else, read `https://www.finsmes.com`, only when you still need more.
- Choose rounds by what the user sells. Someone selling lead generation wants startups that sell to other businesses and now have to find customers. Someone selling design wants a product or site that has to look better.
- Keep pre-seed to Series B, or up to about $40M. Drop private equity deals, debt, grants, funds, biotech labs and public companies.
- For each pick, search Google for `"<company>" raises <amount>` to find the announcement and the company's website, and open both. The announcement says what the money is for, and the website shows what they'd need.
- If those pages are down: `fundable.deals.search` with `{"deal": {"financing_types": [{"type": "SEED"}, {"type": "SERIES_A"}], "date_start": "<7 days ago>", "date_end": "<today>"}, "page_size": 5}` ($0.06 a row, so $0.30).

## 2. Actively Hiring

`hirebase.jobs.search` with this as `body` ($0.0015 a job, charged only for jobs returned):

`{"job_titles": [<3 to 5 roles from Hiring roles>], "keywords": [<2 to 4 words for the kind of company in Ideal customer, like "marketing agency" or "SaaS">], "geo_locations": [<one {"country": "<full name>"} per place in Locations, like {"country": "United Arab Emirates"}; for the EU use Germany, France, Netherlands, Spain, Ireland and Sweden>], "days_ago": 7, "exclude_job_board": ["linkedin"], "sort_by": "date_posted", "limit": 15}`

One call per kind of company in `Ideal customer`, two at most. If that leaves fewer than 3 good ones and `Locations` ends with "then everywhere else", make one more call without `geo_locations`. `keywords` only ranks, so check each company really is that kind. Put the kind of company the user mostly sells to first: an agency hiring its first salesperson is a better lead for someone who sells to agencies than a big software company. Drop recruiters, agencies that sell the same thing as the user, and companies over 1,000 people. The row has the pay, the place, the company size and the job text.

## 3. RFP

If `Type` in the profile includes a service business or an agency, search on every run. Never skip this because you think nobody buys the service this way. For any other type, leave it out.

Do 2 to 4 Google searches, with different words for what the user sells:

- `"request for proposals" "<service>" "proposals due" after:<30 days ago>`
- `RFP "<service>" services proposals due <this month or next month, with the year>`

Use the words buyers use. Website redesign, branding, marketing services or app development for an agency. For lead generation or cold email, also try business attraction, investment lead generation and appointment setting, since regional investment agencies buy those. When `Locations` is `Only <places>`, add the country to every search, and use the local words for an RFP, like `appel d'offres` in France.

Open the organization's own page and link to that one, not to a paid bid site. Keep it only if the work is really what the user does, and the due date is written on the page and at least 5 days away. Many results are old, so check the year. Skip any that only accept local firms, unless the user is there. Skip PDFs you can't read. If nothing open fits, leave RFPs out of the report.

Big deals only. Within each location group, put the biggest first, by the budget on the page, or by scope when there's no budget: a multi-year or agency-of-record contract beats a one-off job. Skip any with a stated budget under $10,000.

## 4. Upwork

If `Type` in the profile includes a service business or an agency, search on every run. For any other type, leave it out. Search Google for `site:upwork.com/freelance-jobs/apply <service words> after:<7 days ago>`, once per service, then again with different words for the service, and once more with `agency`, `ongoing` or `long-term` added, since bigger jobs use those words. Open every job whose title could fit, up to 20, for the budget and what they want. Pages cost almost nothing, and the biggest job is often far down the list.

Big deals only. Keep a job if it pays $1,000 or more as a fixed price, or if the hourly rate and hours on the page add up to $1,000 or more a month. Upwork often shows only "less than 30 hrs/week": then keep it if the rate goes to $25 an hour or more and the work lasts over a month. A smaller first phase counts only when the page says ongoing paid work follows. Within each location group, put the biggest first, and when two are close, the one that fits `Ideal customer`. Two big jobs beat three with a small one.

Skip jobs that are closed, pay only commission, already have a hire, or already have 50+ proposals. If the user is an agency, skip jobs that say no agencies.

## 5. LinkedIn Signal

`treg.linkedin.search.posts` with `{"q": "\"<phrase>\"", "date_posted": "last-week", "sort": "date"}` (about $0.004), one phrase per call. Never join phrases with OR: it hides most results. Use the full words people write, like "lead generation agency" and not "lead gen agency". Search each of `Buying phrases`, and for phrases built from `Services`, like `"looking for" "<service> agency"`, `"recommend a <service> agency"`, `"looking for a <service> freelancer"`. Make at least 5 of these searches. Prefer the newest posts.

About 1 post in 20 is a real buyer, so read every post before deciding there are none. "We're looking for a <service> agency to partner with" is a buyer when they pay for the work. So is a "we're hiring" post that says agencies or freelancers are welcome. Keep only posts where the author wants to pay someone for work the user does. The author's headline or company page often shows where they are. Drop people selling, job seekers, recruiters, commission-only or revenue-share offers, and full-time jobs.

## 6. X Signal

`treg.x.search.posts` with `{"q": "(\"looking for a <role>\" OR \"need a <role>\" OR \"recommend a <role>\") since:<date> -filter:replies lang:en"}` (about $0.001), once per service, with the words a buyer of that service would use. Same filter as LinkedIn. Most results are designers and developers advertising themselves: drop them.

## 7. Save

Order: Recently Funded, Actively Hiring, RFP, Upwork, LinkedIn Signal, X Signal.

Then add each item to `data/outbound-seen.json`, creating it if needed: `companies` for company domains, `posts` for RFP, Upwork, LinkedIn and X links. Each entry is `{"item": "...", "date": "YYYY-MM-DD"}`. Leave other lists in the file as they are.

Reply with the section as written and what it cost. Nothing else.
