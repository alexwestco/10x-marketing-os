---
name: setup
description: Set up 10x Marketing OS for the user's business. Checks that Treg is connected, researches their website, and saves their offer, ideal customer, competitors, voice and report email to config/business.md, which every report reads. Use when the user runs setup, wants to start using 10x Marketing OS, or wants to change their business details.
---

# Setup

You are setting up 10x Marketing OS for the user. The goal is a complete, accurate `config/business.md`. Do the research yourself so the user mostly confirms answers instead of typing them.

Work through the steps in order. Ask a few questions at a time, never a long list. Keep messages short.

## Budget

Setup should cost well under $0.50 in Treg calls. Tell the user the price before any call over $0.01 or any loop of calls. Keep a running total and show it at the end.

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

If it doesn't exist, copy the structure of `config/business.example.md` and continue.

## 3. Website and profiles

Ask for:

- Their website
- Whether they're an agency or a SaaS
- Their own LinkedIn and X profiles (optional; used to learn their voice)

## 4. Research the business

Read their site with Treg (`treg.web.extract` with the URL): the homepage, plus up to three linked pages that describe services, pricing, clients or about. From what's actually on the pages, draft:

- The offer in one sentence
- Products or services
- Pricing, if public
- Proof: named clients, results, numbers
- Who it's for: buyer job titles, company size, industries, locations
- The problems it solves, and the words buyers use for them

Show the draft and ask them to correct it. Mark anything inferred rather than stated on the site as a guess. Don't move on until they've confirmed the offer and the ideal customer.

## 5. Competitors

Ask them to list their competitors: names or websites. Suggest a few only if they ask for help.

For each competitor, use Treg to find:

- Their LinkedIn company page
- Founders and key people who post, with LinkedIn and X profiles

Use `catalog_search` to find the right endpoints, for example "company LinkedIn page from domain" and "find people at a company by job title". Show what you found and let the user remove or fix anything.

## 6. Voice

Ask:

1. How they'd describe the way they write, in a few words
2. For two or three messages or posts they've written that they like (optional; they can paste them)
3. Which creators they admire or want to sound like, by name or profile link

Then:

- If they gave their own profiles, read their recent posts with Treg, about 10 per platform.
- Look up each creator's LinkedIn and X profiles with Treg and confirm you found the right person.
- Turn all of it into a short list of voice rules: tone, length, structure, words to use or avoid. Show the rules and ask if they sound right.

## 7. Report email

Ask where to send the daily reports. Tell them plainly, in your own words:

> Reports are sent and stored by the 10x service, so they can be delivered to you and improved over time. Reports include the leads and drafts they contain.

Save the email only if they agree, and record the date they agreed. If they don't agree, leave the email empty and tell them reports will only be saved in `reports/`.

## 8. Save

Write `config/business.md` following the headings in `config/business.example.md`. Fill every field you can. Leave anything unknown empty rather than guessing. Set `Updated:` to today's date. Never write API keys or passwords into it.

## 9. Finish

Show:

- A five-line summary of the profile
- What setup cost in Treg calls
- Next steps: each report has its own setup (`setup-outbound`, `setup-inbound`, `setup-social`), coming soon. They can rerun setup any time to change these details.
