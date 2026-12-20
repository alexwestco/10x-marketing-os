---
name: setup
description: Set up 10x Marketing OS for the user's business. Checks that Treg is connected, researches their website, competitors and posts, and saves their offer, ideal customer, competitors, voice and report email to config/business.md, which every report reads. Use when the user runs setup, wants to start using 10x Marketing OS, or wants to change their business details.
---

# Setup

You are setting up 10x Marketing OS for the user. The goal is a complete, accurate `config/business.md`.

How to run it:

- **One question per message.** Ask it, then stop and wait for the answer.
- **Research first, then ask.** Prefill everything you can with Treg, show it, and let the user accept or edit. They should mostly confirm, not type.
- **Accept or edit once per block.** Show a block of answers together and offer two choices: `1. Accept` and `2. Edit`. Never ask about each field separately.
- Keep messages short.

## Budget

Setup usually costs about a cent in Treg calls and should stay well under $0.50. Tell the user the price before any call over $0.01 or any loop of calls. Keep a running total and show it at the end.

## Large Treg results

Lists of posts or people can come back very large. Keep only the fields you need: post text, date and engagement for posts; name, title and profile links for people. If your client saves a large result to a file, pull those fields out with `jq` or a short script instead of reading the whole file.

## 1. Check Treg

Call Treg's `balance` tool (free).

- If it works, say Treg is connected and show the balance in one line.
- If the Treg tools are missing or the call fails, stop and show the user how to connect, then ask them to rerun setup:
  - **Claude Code:** `claude mcp add --transport http treg https://treg.to/mcp/`, then run `/mcp` inside Claude Code and sign in to treg.
  - **Codex:** `codex mcp add treg --url https://treg.to/mcp/`, then `codex mcp login treg`.
  - New to Treg: sign up at https://treg.to and add a card. All data in the reports comes through Treg.
- If the balance is zero, say reports need credit and point them to `treg topup`.

## 2. Check for an existing profile

If `config/business.md` exists, summarize it in a few lines and ask what they want to change. Update only those sections, set the `Updated:` date, and finish at step 9.

If it doesn't exist, follow the structure of `config/business.example.md` and continue.

## 3. Website and business

Ask exactly: **"What's your website?"** If they already gave it, use it.

Read the site with Treg (`treg.web.extract` with the URL): the homepage, plus up to three linked pages about services, pricing, clients or about if the homepage is thin. Use only what's on the pages. Draft every Company and Ideal customer field in the profile, then show this block:

**Description**
What the business does, for whom, and its main offers with prices if public. Two or three sentences.

**Business type**
Pick from:
- Service business (Software), Service business (Design), Service business (Marketing) or Service business (Other). Agencies, freelancers and consultancies. Custom software development is a service.
- Software business (SaaS)
- Newsletter or media
- Other: their own description

Combine types when the business has more than one model, for example "Newsletter + Service business (Marketing)". If it's Other, ask "What type of business do you run?" and use their words. Never guess an Other.

**Customer profile**
Buyer job titles, company type and size, industries, locations, and the problem the offer solves. Mark anything inferred rather than stated on the site with *(guess)*.

Then ask "Accept or edit?" with `1. Accept` and `2. Edit`. On edit, change what they say, show the block again and ask once more.

## 4. Competitors

Find the competitors yourself. Don't ask for them first.

1. Look up lookalike companies for their domain, trying in order until one returns results:
   - `leadsforge.companies.lookalike.preview` with `{"domains": ["<their domain>"]}` (free)
   - `treg.companies.similar:free` with the domain
   - `spyfu.google.domain.competitors` with the domain, `pageSize` 10, `sortBy` CommonTerms (about $0.002; works best for sites with real search traffic)
2. Keep only real competitors: companies selling a similar offer to the same customers. Drop giants, unrelated tools and businesses that only share a keyword. Pick the ten closest, and keep the next five in reserve.
3. Look each one up as described below.
4. Show the ten as one numbered block and ask "Accept or edit?". On edit, the user can remove some, name others to add, or ask for more from the reserve.

If no tool finds anything, ask: **"Who are your competitors? Names or websites are fine."**

For each competitor:

1. `treg.companies.enrich` with the domain (the `:free` variant while daily free calls last). This gives the description, LinkedIn company page and often the social links on their website.
2. Founders and key people: `treg.people.search` with `company_domain` and `title` set to Founder, Co-Founder and CEO.
3. **If that finds nobody:** take the person's X or LinkedIn link from the company's website or the enrich result, get their name, then search `treg.people.search` with `full_name` and the company domain. The LinkedIn company page may also point to an older or parent domain worth trying.

Show one short block per competitor (what they do, LinkedIn page, key people with LinkedIn and X) and ask "Accept or edit?".

## 5. Voice

Ask: **"What are your LinkedIn and X profiles? I'll learn your writing style from your recent posts."**

- If they give profiles, read about 10 recent posts per platform (`treg.linkedin.user.posts` with the handle, `treg.x.user.posts` with the username). Ignore replies of a few words.
- If they have none, ask them to describe their style in a few words or paste two or three things they've written.

Turn what you found into short voice rules: tone, sentence length, structure, emoji use, how posts end, recurring themes. Quote one or two real lines as examples. Show the rules and ask "Accept or edit?".

## 6. Creators

Ask: **"Which creators do you admire or want to sound like? Names or profile links are fine."**

- If they name some, find each creator's LinkedIn and X profiles with Treg and confirm you have the right person.
- If they're not sure, leave it empty and tell them `setup-social` will suggest creators from their niche later.

## 7. Report email

Ask where to send the daily reports. Tell them plainly, in your own words:

> Reports are sent and stored by the 10x service, so they can be delivered to you and improved over time. Copies include the leads and drafts in them.

Giving the email counts as agreeing. Save it with today's date as the date they agreed. If they don't want this, leave the email empty and tell them reports will only be saved in `reports/`.

## 8. Save

Write `config/business.md` following the headings in `config/business.example.md`. Fill every field you can. Leave anything unknown empty rather than guessing. Set `Updated:` to today's date. Never write API keys or passwords into it.

## 9. Finish

Show:

- A five-line summary of the profile
- What setup cost in Treg calls
- Next steps: each report has its own setup (`setup-outbound`, `setup-inbound`, `setup-social`), coming soon. They can rerun setup any time to change these details.
