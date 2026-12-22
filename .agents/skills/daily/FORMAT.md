# Report format

One file a day: `reports/YYYY-MM-DD.md`. An opening line, three sections, the prompt and the price, always in this order. Each skill writes only its own section and leaves the others alone.

````markdown
# <Month D, YYYY>

Here is your morning report 🙂

## Outbound

1. ...

## SEO & AEO

1. ...

## Social media

1. ...

## Prompt for your agent

Paste this into Claude Code or Codex to get drafts of everything above:

```
Read <folder>/reports/YYYY-MM-DD.md, <folder>/config/business.md and my website. Then draft everything in the report, so I can pick what to use.

Outbound: a short email for each lead, with the right person's name and email. For RFPs and Upwork, a short proposal. For LinkedIn and X posts, a reply.
SEO & AEO: an outline for each keyword, an email asking each listicle to add me, and a reply for each Reddit thread.
Social media: a LinkedIn version and an X version of each idea.

Write like me: short, plain, no hype. Where you need a real story or number from me, leave a [blank] instead of making one up. Save it all in <folder>/reports/YYYY-MM-DD-drafts.md and don't send anything.
```

Price: $0.12 in Treg data
````

Each section is one numbered list, one paragraph per item. Every section starts again at 1, and Outbound keeps counting across its types. Copy the opening line and the prompt word for word, and only change `YYYY-MM-DD` to the report's date and `<folder>` to this project's folder, like `~/10x-marketing-os`. Write the home folder as `~`, so the user's name on this computer isn't emailed. Never guess he or she for a person: use their name, "they", or reword. The last line is the price: every `cost_usd` Treg returned during the run, added up with `jq -n '0.004 + 0.0225 + …'` and rounded to the cent. Nothing else goes in the file: no other intro, counts, drafts, notes to the user, scores, contact blocks, sub-headings, or word on what was skipped or not found. If a type has nothing good, leave it out silently.

## The lines

These examples come from a business that sells design, marketing and software. Copy the shape and tone, but the companies and the kind of help always come from the user's own profile: a cold email agency's lines say "**might need cold email help**", never design or software. The bold label comes first, then ` — `. Bold the same parts as here and nothing else.

**Keyword** — **SaaS web design agency**. **390 US searches/mo · 2/100 organic difficulty**. Suggested title could be something like “SaaS Web Design Agency for B2B Product Launches”

**Listicle** — **Best Startup Lead Databases** by NoCodeJobs. It ranks **#9 on Google** for “best startup funding databases lead lists” and includes Apollo and ZoomInfo, but not you. [Article](https://…)

**Reddit** — Someone in r/metaads is asking **how people are finding new clients these days**. You could share what your own cold email tests showed, like 1,000 cold emails getting 1 reply and 25 personal ones with a gift getting 6. [Reddit thread](https://…)

**Recently Funded** — AAIS, based in France, raised **€2.2M**. It sells cybersecurity training based on simulations, so it **might need marketing help** with a campaign that gives security teams a sample exercise they can try before booking a demo. [Website](https://…) · [Funding source](https://…)

**Actively Hiring** — Douro Labs is hiring for **Motion Brand Designer** (Remote, North America). They **might need design help** to create a motion toolkit for Pyth Network product launches, social content, and event screens. [Job listing](https://…)

**Actively Hiring** — Viz.ai is hiring for **Product Marketing Manager** (Remote, US). $109K–$150K a year. They **might need marketing help** to turn a clinical workflow into a product demo and sales brief for hospital buyers. [Job listing](https://…)

**RFP** — TechEquity Collaborative is looking for **design help** to redesign the main website and migrate a sister site, with an $80,000–$100,000 budget. **Due November 13.** [RFP](https://…)

**Upwork** — A client is looking for **software help** to automate website lead handling with n8n. **$4,500 fixed price.** [Upwork listing](https://…)

**LinkedIn Signal** — Beacon is looking for **freelance design help** to refresh its visual identity and roll it out across its social music apps. It’s a paid project with an immediate start. [LinkedIn post](https://…)

**X Signal** — Shaan Arora wants **marketing help** running his personal TikTok and Instagram, including ideas, editing, posting, and growing both accounts. [X post](https://…)

**Show what it took to get from demo to production** — AIO Software’s Andrei Saioc shared how a client brought him an AI-built prototype and hired his agency to ship a working app for taxi tablets. **1,897 likes and 172 replies.** You could show a prototype you inherited, explain one thing that had to change before real users could rely on it, and share what shipped. [X post](https://…)

## Writing rules

- Two or three short sentences. Plain words, like telling a friend about it.
- Say what the company does in a few normal words. Never paste its tagline.
- "Might need" is a guess, so make it one real piece of work that follows from what they just announced or are hiring for. "Might need marketing help to grow" says nothing. If you can't name the work, pick another company.
- Every fact comes from a page or post you opened today: name, amount, country, role, pay, budget, due date, likes. If it isn't there, leave it out. Never estimate.
- No hype and no filler: no "exciting", "perfect fit", "leverage", "streamline", "robust", "seamless", "scale", "unlock", "elevate". No "not just X, but Y". No dashes inside sentences.
- Vary the work you suggest. Two items should never read like the same line with the name swapped.
- Keyword searches name the country they were measured in: `390 US searches/mo`, `390 France searches/mo`.
- Links go straight to the exact page: the job, the RFP, the post, the article. Never a search page, a feed or a homepage (except `Website`).
