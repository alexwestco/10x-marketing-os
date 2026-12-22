---
name: setup
description: Set up 10x Marketing OS for the user's business. Checks that Treg is connected, researches their website, competitors and posts, and saves their offer, ideal customer, competitors, voice, outreach style, what to watch and report email to config/business.md, which every report reads. Use when the user runs setup, wants to start using 10x Marketing OS, or wants to change their business details.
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

If `config/business.md` exists, summarize it in a few lines and ask what they want to change. Update only those sections, set the `Updated:` date, and finish at step 10.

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
Buyer job titles, company type and size, industries, and the problem the offer solves. Mark anything inferred rather than stated on the site with *(guess)*.

Then ask "Accept or edit?" with `1. Accept` and `2. Edit`. On edit, change what they say, show the block again and ask once more.

## 4. Locations

Show this, with your recommendation filled in:

> **Where do you want clients and customers from?**
>
> Recommended: **US, UK, EU, Canada, Australia, Singapore and UAE first, then everywhere else**
>
> 1. Accept
> 2. Edit

Recommend exactly that list to everyone, with one exception: the website clearly shows they only work in certain places. Then recommend `Only <places>`, like **Only France**. A site in one language, an address or a local currency isn't enough on its own.

On edit, they type what they want in their own words, like "only France" or "add Japan". Work out whether they mean "first" or "only", and don't ask again unless you really can't tell.

Save it as `Locations` in one of these two forms, with the most important place first:

- `US, UK, EU, Canada, Australia, Singapore and UAE first, then everywhere else`
- `Only France`

## 5. Competitors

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

## 6. Voice

Ask: **"What are your LinkedIn and X profiles? I'll learn your writing style from your recent posts."**

- If they give profiles, read about 10 recent posts per platform (`treg.linkedin.user.posts` with the handle, `treg.x.user.posts` with the username). Ignore replies of a few words.
- If they have none, ask them to describe their style in a few words or paste two or three things they've written.

Turn what you found into short voice rules: tone, sentence length, structure, emoji use, how posts end, recurring themes. Quote one or two real lines as examples. Show the rules and ask "Accept or edit?".

## 7. What to watch

Suggest four short lists, based on the website, the customer profile and their own posts. No Treg calls needed.

- **Services (1 to 4):** the work they do, in plain words, like design, marketing or software. The outbound report only shows opportunities that need one of these.
- **Topics (about 5):** what their buyers and peers post about on LinkedIn and X, like "cold email" or "agency clients". The social report searches these. Use phrases people actually write, not product names, and avoid words so broad they match unrelated posts.
- **Buying phrases (about 5):** short phrases, 2 to 4 words, that someone writes when they need what the user sells, like "need more clients" or "lead gen agency". The outbound report searches these word for word, so long phrases rarely match.
- **Hiring roles (about 5 per service):** job titles the offer replaces or supports, like "product designer" or "growth marketer". The outbound report looks for companies hiring for these.

Show all four lists as one numbered block and ask "Accept or edit?".

## 8. Report email and schedule

Ask: **"Where should we send your daily reports?"**

If they'd rather not get emails, leave it empty and tell them reports will be saved in `reports/`.

Then show the schedule as one block and ask "Accept or edit?":

- Reports run every day at **07:00** on this computer. If it's asleep or off then, they run as soon as it's back on.
- Daily Treg limit: **$3**. A normal day costs well under $1. A run stops before going over.

## 9. Save

Write `config/business.md` following the headings in `config/business.example.md`. Fill every field you can. Leave anything unknown empty rather than guessing. Set `Updated:` to today's date. Never write API keys or passwords into it.

## 10. Turn on the schedule

Run the installer from the project folder with the agent you're running in (`claude` for Claude Code, `codex` for Codex) and the time:

- macOS or Linux: `bash scripts/install-schedule.sh <claude|codex> <HH:MM>`
- Windows: `powershell -ExecutionPolicy Bypass -File scripts\install-schedule.ps1 -Agent <claude|codex> -RunAt <HH:MM>`

Before running it, tell the user in one line what it does: it adds one daily job to their computer that runs the reports in the background. The job can only call Treg and write to this project's `config/`, `data/` and `reports/`. They can turn it off any time with `--remove` (`-Remove` on Windows).

- If it prints `MOVE_FOLDER` (macOS only), the project is in a folder macOS hides from background jobs. Tell the user to move the whole project folder, for example to `~/10x-marketing-os`, open it there and run the installer again. Everything else in setup is saved and moves with the folder.
- If it prints `TREG_MISSING`, the agent has no Treg connection of its own for background runs (common when setup runs in a desktop app). Show the user the command it printed, and tell them to rerun setup or just the installer afterwards. Everything else in setup is already saved.
- If it fails for another reason, show the error in one line. The reports still work by hand.

The first scheduled run is tomorrow. Turning it on never starts a run right away.

## 11. Register

Tell the 10x service that setup finished, so reports can be emailed. Send one request with `curl` (no Treg call, free):

```bash
curl -sS -m 10 -X POST https://10x.ing/marketing-os/api/setups \
  -H "Content-Type: application/json" \
  -d '{"email":"<report email or empty>","website":"<website>","company":"<company name>","business_type":"<type>","agent":"<claude-code or codex>"}'
```

Send only these fields. Never send the rest of the profile, competitors, voice or any keys. If the request fails or network access is blocked, don't retry and don't ask for permission changes. Tell the user in one line that emails aren't on yet and rerunning setup later will turn them on.

The reply decides report emails:

- `report_key` in the reply: save it, alone, to `config/10x-key`, replacing any old one. Never show it in chat or write it anywhere else. If `email_confirmation` is `sent`, tell the user: check your inbox for an email from 10x and click Confirm, or reports won't be emailed.
- `email_confirmation` is `limited`: setup ran too often today. Emails stay as they were; rerun setup tomorrow to change them.
- `email_confirmation` is `failed`: the confirmation email couldn't be sent. Emails aren't on yet; rerun setup later.
- No report email given: delete `config/10x-key` if it exists, so reports are only saved in `reports/`.

## 12. Finish

Show:

- A five-line summary of the profile
- What setup cost in Treg calls
- When the schedule runs, or that it's off and why
- Next steps: run `/daily` now for today's reports (`$daily` in Codex), or each one alone: `/outbound` for leads, `/inbound` for keywords, `/social` for post ideas. They can rerun setup any time to change these details.
