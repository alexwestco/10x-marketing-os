---
name: social
description: Daily social media ideas for 10x Marketing OS. Finds 3 LinkedIn or X posts by people like the user that did well this week, and says in a line or two what they did and how the user could do their own. Use when the user runs social, asks for today's social or post ideas, or when the daily schedule runs it.
---

# Social media

Find 3 posts worth learning from, and write them as the `## Social media` section of `reports/YYYY-MM-DD.md`.

Read `.agents/skills/daily/FORMAT.md` first and follow it exactly.

## Rules

- Read `config/business.md` first. If it's missing, tell the user to run setup (`/setup` in Claude Code, `$setup` in Codex) and stop.
- The author runs or works at a business like the user's: an agency founder for an agency, a SaaS founder for a SaaS. A viral post by someone else doesn't count.
- More than 50 likes, from the last 7 days. Newest first when two are equally good.
- The idea must be something the user could do this week with their own work: a redesign, a before and after, a real project story, a price or process they changed. Skip motivation, hot takes, memes, giveaways, "comment X to get Y" and news.
- Skip posts in `data/social-seen.json`.

A run costs about $0.02 to $0.05. Results can be large: pull out the fields you need with `jq`. If a call fails, retry it once, then move on.

## 1. Collect

- Keywords under `## Social`, plus phrases people like the user write, such as `"our agency"`, `"a client came to us"`, `"we redesigned"` or `"for a client"`:
  - LinkedIn: `treg.linkedin.search.posts` with `{"q": "<keyword>", "date_posted": "last-week", "sort": "relevance"}` (about $0.004)
  - X: `treg.x.search.posts` with `{"q": "\"<keyword>\" min_faves:50 since:<7 days ago> -filter:replies lang:en"}` (about $0.001)
- Founders under `## Competitors`: `treg.linkedin.user.posts` with `{"linkedin_handle": "<handle>"}` and `treg.x.user.posts` with `{"username": "<handle>"}` (about $0.001).

## 2. Write

- **Label:** the move, as an instruction, under 10 words: `Explain how your agency’s services evolved`.
- **Line:** who they are and what they posted, then the likes and replies exactly as the tool returned them, then `You could …` with a concrete version for the user. Leave `You could` out if the label already says it all.

Use 3 different moves, and both platforms when the posts are good enough.

## 3. Save

Write the section, then add each post's URL to `data/social-seen.json` as `"url": "YYYY-MM-DD"`, creating the file if needed.

Reply with the section as written and what it cost. Nothing else.
