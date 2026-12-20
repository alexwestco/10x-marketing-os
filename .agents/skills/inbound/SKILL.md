---
name: inbound
description: Daily inbound report for 10x Marketing OS. Finds one blog topic with a full draft, one listicle to get featured in with a pitch, one directory to join with a ready listing, one fresh Reddit thread with a reply, and one free tool idea, all from SEO, backlink and Reddit data through Treg. Use when the user runs inbound, asks for today's SEO, blog, listicle, directory or Reddit ideas, or when the daily schedule runs it.
---

# Inbound report

Give the user five things to do today to get found: a blog post, a listicle to get featured in, a directory to join, a Reddit thread to answer and a free tool idea. Save the report to `reports/inbound-YYYY-MM-DD.md`.

## Rules

- Read `config/business.md` first. If it's missing, tell the user to run setup (`/setup` in Claude Code, `$setup` in Codex) and stop.
- Never invent facts, numbers, clients or results about the user. Use only what's in their profile. Where a draft needs something they haven't told you, leave a clear `[your number]` gap.
- Never send, post or submit anything. Drafts only.
- Nothing repeats. Everything shown goes into `data/inbound-seen.json` (see step 7), and anything already there is skipped.

## Budget

A normal day costs about $0.05 to $0.10 in Treg calls. The first run, and one run a month after that, also rebuilds the stored lists for about $0.25 more. Tell the user the expected cost before starting. Keep a running total from each call's `cost_usd`.

## Large Treg results

Results can be large. Keep only the fields you need. If a result is too big to read, extract the fields from the saved file with `jq` or a short script.

## Stored lists

Two lists are slow to build and change slowly, so they're stored in `data/` and reused:

- `data/inbound-backlinks.json`: for each competitor domain and the user's own domain, the referring domains with their authority, plus the date it was built.
- `data/inbound-keywords.json`: keyword candidates with volume, difficulty and source, plus the date it was built.

Rebuild a list when it's missing, older than 30 days, or has nothing left that isn't in `data/inbound-seen.json`.

## 1. Blog post

**Build the keyword list** (only when it needs a rebuild):

- **Competitor gaps.** For each competitor domain, `spyfu.google.domain.ranked_keywords` with `{"query": "<competitor domain>", "compareDomain": "<user domain>", "pageSize": 20, "keywordDifficulty.max": 40, "rank.max": 10, "excludeHomepageKeywords": true}` (about $0.01 each). Keep rows where the user doesn't rank in the top 20.
- **From the business.** Pick 5 seed phrases from the offer, the customer's problems and the words they use (from the profile). For each, `treg.google.keywords.ideas` with `{"keyword": "<seed>", "limit": 20}` (about $0.001 to $0.015). These come back without volume. Get volume and difficulty for the best 30 in one call with `serpstat.google.keywords.volume` (check its params with `catalog_get`; US database is `g_us`; about $0.0005 per keyword found). Don't use the routed `treg.google.keywords.volume`: it can cost $0.09 a call.

Keep keywords that are a question or problem the user's buyers have, with some search volume and difficulty under 40. Drop brand names, competitor names, jobs and anything off-topic. Save the list.

**Pick today's 3.** Take the 3 best unused keywords from the list: real buyer intent first, then volume, then low difficulty. Mix sources where you can.

**Write the draft** for the best one:

- Look at what ranks now: `treg.google.serp.organic` with `{"q": "<keyword>"}` (about $0.001). Note what the top results cover and what they miss.
- Write 1,000 to 1,500 words in the user's voice. Open with a two or three sentence direct answer, so AI search tools can quote it. Use the keyword in the title and first paragraph. Use short sections with clear headings, a practical example, and an FAQ of 3 questions at the end.
- Mention the user's offer once, where it truly helps, never as a hard sell.

## 2. Listicle

**Find candidates:**

- Search Google for 2 or 3 "best" lists in the user's category, e.g. `"best lead generation services for agencies"`, with `treg.google.serp.organic` (about $0.001 each). Keep articles that rank lists of tools, services or companies, not the competitors' own pages. Searches can return unrelated pages that share words, so check each result is really about the user's category.
- Add pages from the stored backlinks: software vendors' blogs that link to several competitors (e.g. a sales tool linking to 5 agencies) usually have a "best agencies" or "best tools" post.

Many lists are written by a vendor who ranks itself #1. They're still worth pitching, but prefer lists from neutral publishers when there's a choice.

**Pick 1** that doesn't list the user yet and isn't in the seen list. Prefer pages that rank high and list at least one competitor. Read the page with `treg.web.extract` (about $0.001) to check the user isn't on it and to find the author.

**Find the contact:** the author's name from the page. For their email, use `treg.people.email.find` (about $0.001; give it the author's LinkedIn URL if the page links one, otherwise name and site domain). If there's no author, look for the site owner or editor. If no email turns up, give the site's contact page, and name a backup list that has a named author with an email.

**Write the pitch:** a short, personal email in the user's voice. Lead with a gift that's already theirs (a free month, a lead list, whatever fits the offer), say in one line what makes the user different from the others on the list, and suggest a ready-to-paste blurb. Under 120 words.

## 3. Directory

**Find candidates two ways:**

- From the stored backlinks (build them if needed): for each competitor domain and the user's domain, `seranking.web.linking_domains.list` with `{"target": "<domain>", "mode": "domain", "limit": 100, "order_by": "domain_inlink_rank"}` (about $0.018 each). Without `order_by` it returns the newest domains, not the strongest. A domain that links to 3 or more competitors is a candidate. Most will be vendor blogs, not directories: those go to the listicle section instead.
- From Google: `treg.google.serp.organic` for `"<category> directory"` and `"top <category> companies"`. Directories like Clutch, G2, GoodFirms, Capterra and SaaSHub often show up here and not in the backlinks.

Drop spam: auto-generated "*directory" sites, link shorteners, link farms, casino, adult or foreign-language sites unrelated to the user's market, and anything with very low authority. Drop subdomains of site builders (`*.webflow.io`, `*.notion.site` and similar): they inherit the builder's authority. Drop domains that already link to the user.

**Pick 1** unseen directory with the highest authority that fits the user's business. Open its submit or "add listing" page with `treg.web.extract` to check how to join and whether it's free or paid.

**Write the listing**, ready to paste, from the profile: name, one-line description, a longer description of about 80 words, category and 5 tags.

## 4. Reddit

Search Reddit for fresh posts about the user's problem: `treg.reddit.search.posts` with `{"q": "\"<phrase>\" <word>", "sort": "new"}` (about $0.001 to $0.002) for 3 to 5 phrases taken from the customer's problems and the social keywords, e.g. `"\"cold email\" agency"`. Keep the phrase in quotes: unquoted words match anything and only cover the last half hour.

Search results don't include the post text. Get it for the promising ones with `treg.reddit.post.detail` and `{"post_id": "t3_<id>"}` (the id from the post URL; a URL or a bare id fails). Never read Reddit pages with `treg.web.extract`: it gets a login wall and still charges.

Keep posts that:

- were posted in the last 24 hours,
- ask a question or describe a problem the user can really help with,
- are in a subreddit where the user's buyers hang out, and
- are still open (not locked or removed).

**Pick 1**, the most active (comments and upvotes). If it has comments, read them with `treg.reddit.post.detail`, so the reply doesn't repeat what others said.

**Write the reply** in the user's voice: answer first, practical, with a real number from the profile where it fits. No link and no pitch. Reddit removes promotion fast.

## 5. Free tool idea

Find keywords with tool intent for the user's buyers: `treg.google.keywords.ideas` with seeds like `"<topic> generator"`, `"<topic> calculator"`, `"<topic> checker"`, `"<topic> template"` or `"<topic> list"` (2 or 3 calls). Get volume for the promising ones with `serpstat.google.keywords.volume`. Prefer ideas that lead naturally to the offer over the biggest volume: a huge keyword owned by a competitor's free tool is hard to win and won't bring buyers.

**Pick 1** unseen idea with real volume that leads naturally to the user's offer. Give:

- the tool's name and what it does in one line,
- the keyword it targets and its monthly searches,
- how it leads people to the offer,
- a short build spec: inputs, outputs, and how to build it in a day with Claude Code (say which Treg data it would use, if any).

## 6. Save the report

Write `reports/inbound-YYYY-MM-DD.md` (today's date):

```markdown
# Inbound, <Month D, YYYY>

## Blog post
**Today's pick:** <keyword> (<volume>/mo, difficulty <n>)
Other options: <keyword> (<volume>/mo, difficulty <n>), <keyword> (<volume>/mo, difficulty <n>)

<draft>

## Listicle
**<article title>**, <url>
Author: <name>, <email or contact page>

<pitch>

## Directory
**<site>**, <submit url> (<free or paid, with price>)

<listing>

## Reddit
**<thread title>**, r/<subreddit>, <comments> comments
<url>

<reply>

## Free tool
**<name>**: <one line>
Keyword: <keyword> (<volume>/mo)
<how it leads to the offer>

<build spec>

---
Treg cost: $<total>
```

If a section found nothing today, say so in one line and move on.

## 7. Remember what was shown

Add today's items to `data/inbound-seen.json`, creating it if needed. It's one object with a list per section: `blog` (only the keyword that got a draft; the other two options can come back), `listicle` (URLs), `directory` (domains), `reddit` (URLs) and `tool` (keywords). Each entry is `{"item": "...", "date": "YYYY-MM-DD"}`.

## 8. Finish

Tell the user where the report is, what each section found in one line each, and what it cost.
