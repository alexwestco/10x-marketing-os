---
name: social
description: Daily social report for 10x Marketing OS. Finds LinkedIn and X posts from the last 24 hours with over 50 likes, from competitors' founders and the user's keywords, and turns up to 5 of them into ready-to-post LinkedIn and X drafts in the user's voice. Use when the user runs social, asks for today's social ideas or post ideas, or when the daily schedule runs it.
---

# Social report

Find up to 5 posts that took off in the last 24 hours in the user's niche, and write the user's own version of each for LinkedIn and X. Save the report to `reports/social-YYYY-MM-DD.md`.

## Rules

- Read `config/business.md` first. If it's missing, tell the user to run setup (`/setup` in Claude Code, `$setup` in Codex) and stop.
- A post qualifies only if it was posted in the last 24 hours and has more than 50 likes (reactions on LinkedIn). Nothing else.
- Never copy a post. Write the user's own take on the idea, in their voice.
- Never invent facts, numbers or stories about the user. Use only what's in their profile. If an idea needs a number they don't have, write around it or leave a clear `[your number]` gap.
- Never post anything. Drafts only.

## Budget

A normal run costs about $0.02 to $0.05 in Treg calls. Tell the user that before starting. Keep a running total from each call's `cost_usd`.

## Large Treg results

Post lists are large. Keep only these fields per post: url, author name, author handle, posted date, likes, text. If a result is too big to read, extract those fields from the saved file with `jq` or a short script.

Field names differ by provider. Common ones:

| What | LinkedIn | X |
|---|---|---|
| Posted | `posted_at`, `postedAt.date` | `createdAt`, `createdUtc` (Unix seconds) |
| Likes | `reactions`, `engagement.likes` | `likeCount` |
| Link | `url`, `linkedinUrl` | `url` |
| Author | `author_name`, `author.name` | `authorUsername`, `author.userName` |
| Reply | | `isReply` |

## 1. Keywords

Read the keywords under `## Social` in the profile. If there are none, suggest about 5 from the profile (phrases people actually post about, like "cold email"), ask "Accept or edit?", and save them to the profile before going on.

## 2. Collect posts

Run these calls. Calls that fail or come back empty are fine: skip them and carry on.

**Competitors' founders.** For each key person under `## Competitors`:
- LinkedIn profile: `treg.linkedin.user.posts` with `{"linkedin_handle": "<handle from the URL>"}` (about $0.001)
- X profile: `treg.x.user.posts` with `{"username": "<handle>"}` (about $0.0003)

**Keywords.** For each keyword:
- LinkedIn: `treg.linkedin.search.posts` with `{"q": "<keyword>", "date_posted": "last-day", "sort": "relevance"}` (about $0.002 to $0.004)
- X: `treg.x.search.posts` with `{"q": "\"<keyword>\" min_faves:50 -filter:replies lang:en"}` (about $0.003). Keep the keyword in quotes, or X matches the words loosely. If it fails, try `getxapi.x.search.posts` with the same `q` and `"product": "Top"`. X search is often rate-limited: wait 30 seconds and retry once, then skip that keyword.

## 3. Filter

Keep a post only if all of these hold:

- Posted in the last 24 hours from now.
- More than 50 likes.
- Not a reply. A repost counts, but credit the original author and use the original post's date.
- Not by the user (check their own profiles in the profile).
- Its URL is not in `data/social-seen.json`.
- It's actually about the user's topics and would interest their buyers. X searches bring back a lot of off-topic posts (politics, crypto, games), so expect to drop most of them.

## 4. Pick up to 5

Sort by likes. Take the top 5, but skip a post if it makes the same point as one already picked. If fewer than 5 qualify, use what there is. If none qualify, say so in one line in the report and skip to step 6.

## 5. Write the drafts

For each pick:

- **Why it worked:** one line on what made people engage (a number, a strong opinion, a story, a list).
- **LinkedIn version:** a full post the user can paste, following the voice rules in the profile.
- **X version:** shorter and tighter, under 280 characters unless the voice rules say otherwise.

Both versions take the idea, not the words. Bring in the user's own experience from the profile where it fits.

## 6. Save

Write `reports/social-YYYY-MM-DD.md` (today's date):

```markdown
# Social ideas, <Month D, YYYY>

## 1. <Author name>, <likes> likes
<link to the post>

*Why it worked:* <one line>

**LinkedIn version**

<post>

**X version**

<post>

## 2. ...

---
Treg cost: $<total>
```

Then add each picked post's URL and today's date to `data/social-seen.json` (a JSON object of `"url": "YYYY-MM-DD"`). Create the file if it doesn't exist.

## 7. Finish

Tell the user where the report is, how many ideas it has and what it cost. Show the first idea's LinkedIn version in the chat so they can see it right away.
