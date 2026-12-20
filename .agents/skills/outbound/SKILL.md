---
name: outbound
description: Daily outbound report for 10x Marketing OS. Finds hot leads from three signals (people posting that they need what the user sells, ideal customers reacting to competitor posts, and companies hiring for roles the offer replaces), enriches each one with email, LinkedIn, X and website through Treg, and writes one ready-to-send draft per lead in the user's style. Use when the user runs outbound, asks for today's leads or prospects, or when the daily schedule runs it.
---

# Outbound report

Find today's hot leads, enrich each one, and write one draft per lead in the user's style. Save the report to `reports/outbound-YYYY-MM-DD.md`.

## Rules

- Read `config/business.md` first. If it's missing, tell the user to run setup (`/setup` in Claude Code, `$setup` in Codex) and stop. If the `## Outbound` section is empty, suggest buying phrases and hiring roles from the profile, ask "Accept or edit?", and save them before going on.
- A lead must match the ideal customer in the profile (job titles, company size, industries, locations). When unsure, keep it and say why in one line.
- Never guess contact details. Anything Treg can't find is written as `not found`.
- Never invent facts about the lead or the user. A draft only uses what the signal and enrichment show, plus the user's profile.
- Never contact anyone. Drafts only.
- Never the same person or company twice: check `data/outbound-seen.json` (see step 6) before enriching anyone.
- Skip the user's own team, competitors' teams, other vendors selling something similar, recruiters and job seekers.

## Budget

A normal day costs about $0.30 to $1, mostly enrichment at about $0.01 to $0.02 a lead. Tell the user the expected cost before starting. Keep a running total from each call's `cost_usd`. If the total passes $2, stop collecting, finish the report with what you have, and say so at the top.

## Large Treg results

Results can be large. Keep only the fields you need. If a result is too big to read, extract the fields from the saved file with `jq` or a short script. Field names differ by provider, so check a row before assuming.

## 1. Signal: people asking

For each buying phrase under `## Outbound`:

- LinkedIn: `treg.linkedin.search.posts` with `{"q": "\"<phrase>\"", "date_posted": "last-day", "sort": "date"}` (about $0.002 to $0.004). Keep the phrase in quotes: unquoted, it matches the words loosely and returns mostly noise.
- X: `treg.x.search.posts` with `{"q": "\"<phrase>\" since:<yesterday YYYY-MM-DD> -filter:replies lang:en"}` (about $0.003). X search fails often. If it does, try `getxapi.x.search.posts` with the same `q` and `"product": "Latest"`, wait 30 seconds and retry once, then skip that phrase and say so in the report.

Long phrases rarely match word for word. If a phrase finds nothing, try its 2 or 3 core words in quotes, like `"lead gen agency"`.

Expect few results: most posts with these words are people selling the service, not asking for it.

Keep posts from the last 24 hours where the author is clearly asking for help, a recommendation or a provider for what the user sells, and looks like the ideal customer. Drop people offering the service, job posts and engagement bait. No like threshold and no cap.

## 2. Signal: reactions on competitor posts

**Find new posts.** For each competitor in the profile, read the company page and each founder or key person:

- LinkedIn company page: `treg.linkedin.company.posts` with `{"linkedin_url": "<page URL>"}` (about $0.001 to $0.004).
- LinkedIn person: `treg.linkedin.user.posts` with `{"linkedin_handle": "<handle>"}` (about $0.001).
- X account: `treg.x.user.posts` with `{"username": "<handle>"}` (about $0.0003).

Keep posts published since the last run and not already in `data/outbound-seen.json` under `posts`. On the first run, use the last 24 hours. Set reposts aside for now: some providers mark them with `kind: "repost"` and put the original author in `author`, and their reactions belong to the original post, not the competitor. They're only used as a fallback (see below). Company pages and posts that come back empty are normal: skip them.

**Get the people.**

- LinkedIn likes: `harvestapi.linkedin.post.reactions` with `{"post": "<post URL>"}` (about $0.004 per page of 100). Fetch more pages only while they still contain matches.
- LinkedIn comments: `harvestapi.linkedin.post.comments` with `{"post": "<post URL>"}` (about $0.001). It returns every comment with the commenter's headline; the routed `treg.linkedin.post.comments` can miss most of them.
- X replies: `treg.x.post.comments` with `{"tweet_id": "<id>"}` (about $0.001).
- X quotes: `treg.x.search.posts` with `{"q": "quoted_tweet_id:<id>"}` (about $0.003). If that operator returns nothing for a post you know was quoted, try `{"q": "url:<id>"}`.

**Filter by headline before enriching.** Keep people whose headline or bio fits the ideal customer. A comment is a stronger signal than a like: note which it was and what they said. No cap.

Most people who react to a company's own posts work there. Drop anyone whose headline names the competitor, and after enriching drop anyone whose current company is the competitor or who is its partner or reseller.

**Fallback: reposts.** After all three signals, if the day has fewer than 20 leads in total, go back to the reposts you set aside and get their likes and comments the same way. These people reacted to a post the competitor shared, so the topic is the original post's topic. Label them `reacted to a post <competitor> shared` in the report. Stop once the day reaches 20 leads.

## 3. Signal: companies hiring

For each hiring role under `## Outbound`: `treg.companies.jobs.search:free` with `{"title": "<role>", "posted_within_days": 1, "limit": 25}`. If the profile names one country, add it as `country`; if it names several regions, run once per main country or once without a country. Run these calls one at a time: several at once get rate-limited. When the free calls run out, use `treg.companies.jobs.search` (about $0.002 to $0.04).

Keep companies that fit the ideal customer (size, industry, location). Most rows are recruiters, staffing agencies, job boards and talent platforms posting for clients: skip them. The real employer is often only named in the job description; if it isn't named, skip the job. Rank by fit and keep the top N, where N is `Hiring leads per day` in the profile (20 if empty).

**Find the person who'd hire the user**, not the job poster: the founder or CEO at small companies, the head of sales, marketing or growth at bigger ones. Use `treg.people.search:flash` with `{"company_domain": "<domain>", "title": ["founder", "ceo", "head of sales", "head of marketing", "vp sales", "vp marketing"], "limit": 3}` (about $0.001 to $0.005) and pick the best one. It returns no LinkedIn URL, so find it with `treg.linkedin.search.people` (about $0.001) using the name and company. If the job has no company domain, search the company name instead.

## 4. Enrich every lead

Before enriching, drop anyone already in `data/outbound-seen.json`.

For each lead, fill in name, title, company, website, work email, LinkedIn and X:

- **LinkedIn profile.** Reactions sometimes give an internal profile link instead of a public `/in/` one. Resolve it, and get the current title and company, with `treg.linkedin.user.profile` and `{"linkedin_url": "<url>"}` (about $0.001). For leads from X, find their LinkedIn with `treg.linkedin.search.people` using name and company, and keep it only if the name, company and role clearly match.
- **Website.** The company's domain from the LinkedIn profile, the X bio or the job post. `treg.companies.enrich:free` with `{"domain": "<domain>"}` confirms size and industry for free.
- **Work email.** `treg.people.email.find` with `{"linkedin_url": "<public url>"}`, or `{"domain": "<domain>", "full_name": "<name>"}` (verified; free when nothing is found; pass `max_cost_usd` 0.03). Only use an email the result marks as verified, or whose `_treg.verification.verdict` is `valid`.
- **X.** From the LinkedIn profile, the company website or the signal itself. Never guess a handle from a name.

## 5. Write the drafts

Read the voice rules and `How they start a conversation with a new lead` in the profile. Every draft follows that style.

One draft per lead, for the best channel:

1. **Email** when there's a verified work email: subject line plus 4 to 6 short sentences.
2. **LinkedIn message** when there's no email but there's a LinkedIn profile: under 300 characters if it's a connection note.
3. **X DM** otherwise: 2 or 3 short sentences.

Open with the signal, in a natural way:

- **Asking:** answer what they asked first, then offer help.
- **Reaction:** speak to the topic of the post they engaged with. Never say they liked or commented on a competitor's post, and never name the competitor.
- **Hiring:** mention the role they're hiring for and how the user's offer helps while they fill it, or instead of it.

Keep it personal and specific to them. No `{first_name}`-style templates, no fake compliments, no hard sell.

## 6. Save

Run the repost fallback (end of step 2) before writing, if the day has fewer than 20 leads.

Write `reports/outbound-YYYY-MM-DD.md` (today's date), hottest signal first:

```markdown
# Outbound, <Month D, YYYY>

<number> leads: <n> asking, <n> reacting to competitors, <n> hiring.

## People asking

### <Name>, <title> at <company>
<one line: what they posted, with link>

- Email: <email or not found>
- LinkedIn: <url or not found>
- X: <url or not found>
- Website: <url or not found>

**Draft (<email / LinkedIn / X DM>)**

<draft>

## Reacting to competitors

### <Name>, <title> at <company>
<one line: liked / commented on <competitor>'s post about <topic>, with link; the comment if there was one>

...

## Hiring

### <Name>, <title> at <company>
<one line: hiring a <role>, with job link>

...

---
Treg cost: $<total>
```

If a signal found nothing today, say so in one line under its heading.

Then update `data/outbound-seen.json`, creating it if needed. It's one object with three lists: `people` (LinkedIn URL, X URL or email of every lead shown), `companies` (domains from the hiring signal) and `posts` (URLs of competitor posts already checked). Each entry is `{"item": "...", "date": "YYYY-MM-DD"}`.

## 7. Finish

Tell the user where the report is, how many leads each signal found, how many have a verified email, and what it cost. Show the hottest lead and its draft in the chat.
