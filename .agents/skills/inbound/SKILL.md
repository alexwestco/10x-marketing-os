---
name: inbound
description: Daily SEO and AEO opportunities for 10x Marketing OS. Finds 3 easy keywords that buyers search when they're ready to hire or buy, up to 3 "best of" articles the user could get added to, and up to 3 fresh Reddit threads they could answer. Use when the user runs inbound, asks for today's SEO, AEO, keyword, listicle or Reddit ideas, or when the daily schedule runs it.
---

# SEO & AEO

Find 3 keywords worth a page, up to 3 listicles to get added to and up to 3 Reddit threads to answer, and write them as the `## SEO & AEO` section of `reports/YYYY-MM-DD.md`.

Read `.agents/skills/daily/FORMAT.md` first and follow it exactly.

## Rules

- Read `config/business.md` first. If it's missing, tell the user to run setup (`/setup` in Claude Code, `$setup` in Codex) and stop.
- Volume and difficulty always come from a tool. Never estimate them.
- Never repeat: skip anything under `blog`, `listicle` and `reddit` in `data/inbound-seen.json`.
- Never contact anyone or post anything.
- Fewer good ones beat 3 weak ones.

## 1. The keyword list

Reuse `data/inbound-service-keywords.json`. Rebuild it only when it's missing, older than 30 days, made for a different country (no country saved means US), or has fewer than 3 unused keywords left (about $0.05).

The country is the first place in `Locations` (for the EU, its biggest country for this user). If it's empty, use the US. Write the keywords in the language buyers there search in.

1. Write about 40 keywords someone types when they're ready to pay:
   - Agencies and services: `<audience or platform> <service> agency`, `company`, `services` or `consultant`. For example `SaaS web design agency`, `MVP development agency`, `Webflow agency`.
   - SaaS: `<category> software for <audience>`, `<competitor> alternative`, `best <category> tool`.
2. Add more like them: `treg.google.keywords.ideas` with `{"keyword": "<seed>", "limit": 20}` for the 3 best seeds. Outside the US, also pass `country` and `language`, like `"fr"` and `"fr"`.
3. Get volume and difficulty in that country for all of them in one call with `serpstat.google.keywords.volume` (check its params with `catalog_get`; the database is `g_us` for the US, `g_uk` for the UK, `g_fr` for France and so on; about $0.0005 a keyword).
4. Keep keywords with 20 or more searches a month and difficulty of 20 or less. Drop brand names, jobs, courses and "what is" questions. Save them with volume, difficulty, the country and today's date.

## 2. Pick 3 keywords

Best buyers first, then volume, then low difficulty. Make them 3 different services or audiences.

The title names a narrow angle the user can win, not the keyword again: `B2B SaaS SEO Services for Demo and Trial Growth`. Under 60 characters.

## 3. Listicles

"Best of" articles that rank on Google and could add the user. AI answers quote these too.

1. Search Google for 3 or 4 phrases a buyer would type, with `treg.google.serp.organic:free` and `{"q": "...", "limit": 10}` (30 free a day, then the same id without `:free`, about $0.0005). Cover each thing the user is: the tool or service they sell, and the newsletter, community or course if they have one. For example `best lead databases for agencies` and `best newsletters for agency owners`.
2. Keep articles that list several products or companies like the user's. Drop pages by a business that sells the same thing as the user, forums, videos, and lists older than 2 years.
3. Open each pick with `treg.web.extract` (about $0.0004). Check that it's a real list the user would fit on, that the user isn't on it, and which names it does include.
4. Keep up to 3, one per site. Independent sites first, then the highest position on Google.

The line says who runs it, its position for the phrase you searched, one or two names on it, and that the user is missing.

## 4. Reddit threads

Fresh threads where the user's buyers ask about the problem the user solves.

1. `treg.reddit.search.posts` with `{"q": "\"<phrase>\" <word>", "sort": "new"}` (about $0.001), for 3 to 5 phrases from the customer's problems and the social keywords, like `"get clients" agency`. Keep the phrase in quotes.
2. Keep threads from the last 7 days, newest first, in a subreddit where the user's buyers are, where someone asks a real question and a few people already replied. Drop ads, job posts, self-promotion and posts on a user's own profile.
3. Results don't include the text. Read each pick with `treg.reddit.post.detail` and `{"post_id": "t3_<id>"}`. Never open Reddit with `treg.web.extract`. Drop it if it's locked or removed.
4. Keep up to 3, each about a different question.

The line says what the person is asking in plain words, then `You could …` with what the user can answer from their own experience, using a fact or number from the profile when one fits. It never suggests a link or a pitch.

## 5. Save

Order: keywords, listicles, Reddit threads, in one numbered list.

Write the section, then add each item to `data/inbound-seen.json` as `{"item": "...", "date": "YYYY-MM-DD"}`, creating the file if needed: keywords under `blog`, article links under `listicle`, thread links under `reddit`.

Reply with the section as written and what it cost. Nothing else.
