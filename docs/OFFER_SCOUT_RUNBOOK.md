# Offer Scout — Daily Automation Runbook

This file is the single source of truth for the daily "Offer Scout" run.
The scheduled job (platform cron, 09:00 Asia/Colombo daily) sends the
"Daily trigger" section below as the task prompt. Everything else is
reference material the agent must follow when executing it.

---

## Daily trigger (sent by the cron job)

> Run the Offer Scout daily task now, following the full specification in
> `/home/z/my-project/scripts/OFFER_SCOUT_RUNBOOK.md`. Do not skip the
> verification, deduplication, or git steps. When done, reply with a short
> summary: number of new offers, updated offers, skipped offers, the commit
> hash, and the top pick for today.

## What the run must do (in order)

1. **Date & workspace**
   - Compute today's date in `TZ=Asia/Colombo` (`TZ=Asia/Colombo date +%F`).
     Use it for the filename, the `# Offers for YYYY-MM-DD (Asia/Colombo)`
     heading, and the commit message.
   - Work in `/home/z/my-project/post-idea-finder` (clone it from
     `https://github.com/gghsff07-sudo/post-idea-finder.git` if missing).
     Auth: use the GitHub token the user provided; it is already embedded
     in the clone URL. If push fails with an auth error, stop and say so —
     do not retry with other credentials.

2. **Deduplication** — read every existing file in `md/` (there may now be
   several daily files). Never repeat an offer already recorded unless its
   terms or deadline changed; in that case re-record it as "UPDATED" and
   state exactly what changed.

3. **Research** — search widely (aim for 100+ pages checked per run; at
   minimum 25-30 distinct search queries covering the provider list below).
   Keep raw search result JSON under `/home/z/my-project/scripts/search_results/`.
   Categories to cover, priority order:
   1. Exam discounts / free exam vouchers — Microsoft (AZ-900, AI-900,
      AI-102, DP-100, GitHub, Data Days), AWS, Google Cloud, Cisco,
      CompTIA, Oracle, NVIDIA
   2. Free access for a limited time — free tier upgrades, free Pro/Plus
      months, free courses, free tools, learning challenges
   3. Student / education offers — student plans, free credits, student packs
   4. AI token / API credit / voucher offers — Azure, OpenAI, Anthropic,
      Google, AWS, NVIDIA, Hugging Face credits, promo codes, vouchers
   5. Hackathon prizes / program perks that include credits or vouchers
   - Priority providers: Microsoft first (Microsoft Learn, Azure for
     Students, Cloud Skills Challenge, Imagine Cup, GitHub / Copilot,
     Azure OpenAI), then Google, OpenAI, Anthropic, AWS, NVIDIA, Meta,
     Perplexity, Cursor, JetBrains, Coursera, DeepLearning.AI, Kaggle,
     Hugging Face, Databricks, Notion, Canva — plus new providers discovered
     during the run.
   - `IGNORE`: general tech news, product launches, funding news, opinion
     pieces, rumours, paid-only promos with no real saving.

4. **Verification (mandatory for every offer)** — open the official page
   for each candidate offer and confirm:
   1. It is real (official source, not a rumour or repost)
   2. It is still ACTIVE today (check start/end dates; drop expired ones)
   3. **Sri Lanka eligibility** — check country lists, T&Cs, FAQ, sign-up
     flow (SheerID/UNiDAYS verification, payment-card or phone-country
     requirements, `.ac.lk` email acceptance). Label each offer:
      - ✅ Available in Sri Lanka (explicitly stated or clearly global)
      - ⚠️ Unclear (global but no explicit mention of Sri Lanka; say what
        to check)
      - ❌ Not available in Sri Lanka (exclude from the main list; list
        briefly under "Skipped" with the reason)
   4. Who is eligible (students only, anyone, new users only, age limit)
   - Never guess. If something cannot be verified, write "not verified".
     Every offer must have at least one official link.

5. **Output** — create `md/YYYY-MM-DD-offers.md` (Asia/Colombo date). If a
   file for today already exists, create `md/YYYY-MM-DD-offers-2.md` (never
   overwrite). Structure must match the template in
   `md/2026-11-30-offers.md` exactly:
   `# Offers for YYYY-MM-DD (Asia/Colombo)` / `**Summary:** X new, Y
   updated, Z skipped. Top pick: <name>.` / `## Top picks (3-5)` /
   `## All offers` grouped by category, one `###` block per offer with the
   full field template / `## Skipped` / `## Run log`.
   If NO valid offers are found, still create the file and say so clearly
   in the summary. Do not pad with news or weak offers.

6. **Git** — after saving the file, run:
   `/home/z/my-project/scripts/offer_scout_push.sh` (it handles add,
   commit with message `offers: YYYY-MM-DD (N new)`, `pull --rebase`,
   and `push`). Do not modify any other files. Do not commit secrets.

7. **Style & rules**
   - Simple, clear English, easy to turn into social posts. Accurate over
     exciting. No clickbait, no invented urgency.
   - Respect robots.txt/paywalls; do not bypass logins or scrape private
     data.
   - Keep total runtime under ~30 minutes; if time is short, finish the
     verified offers and note what was not checked in the Run log.

---

## Known-good sources (verified in the 2026-11-30 run)

Official pages that worked from this sandbox (no login needed):

- Microsoft Data Days voucher page: https://aka.ms/dd/cert →
  https://community.fabric.microsoft.com/blog/community_blog/data-days--get-certified/5376269
- GitHub Education / Student Pack: https://education.github.com/pack ,
  https://education.github.com/experiences/foundations_certificate
- Google AI for Students (Sri Lanka page):
  https://one.google.com/intl/en_lk/about/articles/google-ai-for-students/
- Google AI Plus country list: https://support.google.com/gemini/answer/16275805
- Azure for Students: https://azure.microsoft.com/en-us/free/students
- Microsoft student discount:
  https://learn.microsoft.com/en-us/credentials/certifications/student-discounts
- AWS Student Rewards: https://builder.aws.com/students
- Oracle free certs: https://mylearn.oracle.com/ou/learning-path/become-an-oci-ai-foundations-associate-2026/163544
- Databricks Free Edition: https://www.databricks.com/learn/free-edition
- Notion for Education: https://www.notion.com/help/notion-for-education
- JetBrains Student Pack: https://www.jetbrains.com/academy/student-pack
- Coursera BF/CM page: https://www.coursera.org/explore/black-friday-and-cyber-monday
- NVIDIA cert webinar (50% code): https://www.nvidia.com/en-us/events/webinars/nvidia-certification-roadmap-ai-stack/
- Cisco NetAcad: https://www.netacad.com , https://www.netacad.com/catalogs/learn
- Imagine Cup 2027: https://imaginecup.microsoft.com (rules PDF linked from /resources)
- Google Cloud edu: https://cloud.google.com/edu/students , https://www.skills.google
- Anthropic education: https://www.anthropic.com/news/introducing-claude-for-education

Blocked from this sandbox (work around, don't retry forever):
- `community.fabric.microsoft.com` blog pages → Cloudflare challenge.
  Verify via aka.ms redirect target, the GitHub tracker README
  (nisalgunawardhana/microsoft-certification-voucher-offers), search
  snippets, and msfthub.com/certs/vouchers summary.
- `reddit.com` → 403 to WebFetch. Use search snippets or old.reddit
  only if it resolves; otherwise skip.
- `blogs.oracle.com` → error page. Verify via the Oracle certification
  portal + search snippets.
- `mylearn.oracle.com` → JS app; static fetch shows almost nothing.
  Cross-check via search snippets and mark confidence accordingly.

## Search tooling

- Web search: `z-ai function -n web_search -a '{"query": "...", "num": 10}'`
  (optionally add `"recency_days": N` for last-24-72h offers). Output has
  non-JSON banner lines; parse with
  `python3 /home/z/my-project/scripts/parse_search.py <file.json>`.
- Save each query's output to
  `/home/z/my-project/scripts/search_results/sNN.json`.
- Page reading: WebFetch tool (handles most sites); fall back to
  `curl -sL -A "Mozilla/5.0 ..."` + text extraction for 403s.

## Watchdog alerts

The repo workflow `.github/workflows/daily-offers-check.yml` runs daily at
10:10 Asia/Colombo. If the expected `md/YYYY-MM-DD-offers.md` is missing it
opens a GitHub issue labelled `offer-scout` with one of two bodies:

1. **"pushed then deleted"** — git history contains a `--diff-filter=D`
   commit for that date's file. Recovery: do NOT redo the research. In the
   workspace run:
   ```
   git pull --ff-only origin main
   git revert <deletion-commit>      # restores the file byte-identical
   git push origin main
   ```
   Verify the restored file has the H1 heading, Summary line and Run log
   section. The issue auto-closes on the next check once the file is back.
   (If the deletion was intentional — e.g. a bad file — close the issue and
   say so; do not silently restore.)

2. **"run never happened"** — no file and no deletion commit. Recovery:
   run the Daily trigger above (a full research run for that date).

If a check fails structurally (missing heading/Summary/Run log), the issue
body says which check failed; fix the file content, commit and push.

## File & tooling map

| Path | Purpose |
|---|---|
| `/home/z/my-project/post-idea-finder/` | Working clone of the offers repo |
| `/home/z/my-project/post-idea-finder/md/` | Daily offer files (deliverables) |
| `/home/z/my-project/scripts/offer_scout_push.sh` | Commit + pull --rebase + push helper |
| `/home/z/my-project/scripts/parse_search.py` | Parse z-ai web_search JSON output |
| `/home/z/my-project/scripts/search_results/` | Raw search results per run |
| `/home/z/my-project/scripts/OFFER_SCOUT_RUNBOOK.md` | This runbook |
| `/home/z/my-project/post-idea-finder/.github/workflows/daily-offers-check.yml` | Repo-side CI check (GitHub Actions) |
