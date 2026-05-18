# Recruiting handoff

What happens after the cohort CSV exists.

> **Setup required:** The platform names, team names, ceilings, and form links in this file are placeholders. Replace them with your organization's actual recruiting platform, research ops team, and compliance thresholds before using.

## Sizing the input pool

Suppression dramatically shrinks the pool. Standard suppressions include opt-out periods from prior research outreach, country restrictions for incentivized studies, partner-managed account exclusions, and marketing suppression lists. The official guidance is usually "expect a huge reduction" — there's no universal rate-of-thumb.

Working frame for sizing:

```
Required pre-suppression pool ≈
   target completions
 ÷ no-show rate
 ÷ response rate
 ÷ screener qualification rate
 ÷ post-suppression survival rate
```

Each rate is a judgment call based on the audience and incentive. The post-suppression survival rate is the one without published guidance — ask peers, or do a small dry run if you have time.

**Hard ceilings to fill in for your stack:**
- `[YOUR_RECRUITING_PLATFORM]` list cap: **[X]** contacts (check your platform's limits)
- Marketing compliance log required at: **[X]** contacts
- 1:1 outreach threshold: **[<75]** contacts (below this, direct outreach is usually more appropriate than bulk email)

If your math says you need a pool above the platform cap, the answer is usually: tighten the audience, raise the incentive, or split the study.

## Output format

Two artifacts, separate purposes:

1. **`cohort_full.csv`** — the working file. Includes the user identifier, account name, employee size, country, focal-event counts, and any stratification bucket. Use this to sanity-check the cohort before importing — eyeball the country distribution, size split, and event-volume tail.
2. **`cohort_import.csv`** — the import-ready file for `[YOUR_RECRUITING_PLATFORM]`. Single column titled with the identifier your platform requires (e.g., `Record ID`, `Contact ID`), deduped, named per your research ops team's convention.

Don't import the full file. Recruiting platforms typically want only the identifier column. Email addresses as the identifier increase compliance risk and may require your marketing ops team to do the import on your behalf.

## Who imports the list

Recruiting platform import permissions are often granted narrowly. The skill's job is to produce the artifact; who actually imports depends on the user's role and permissions:

| User role | Import path |
|---|---|
| Researcher with full permissions | Self-serve import |
| Researcher without permissions (new hire, training pending) | Hand off to research ops or a peer |
| Designer / PM / Product Analyst / Ops | Usually cannot import directly — route through research ops or marketing ops |
| Anyone above compliance threshold | May require a compliance log or approval before import |

Adapt this table to your organization's actual permission structure.

## Non-platform recruiting paths

Not every cohort goes through the recruiting platform. Some teams recruit via direct email, partner/CSM warm intros, community channels, or external panels — these bypass the platform entirely. The full working file (`cohort_full.csv`) is still useful as a targeting list or for sharing with a partner team who handles outreach.

## Common shrink patterns

When the post-suppression list comes back small, the usual culprits in rough order:

1. **Opt-out suppression** — anyone who received a research email recently may be suppressed
2. **Country restrictions on incentivized studies** — incentive eligibility excludes certain countries
3. **Partner / partner-managed account exclusions**
4. **Subscription opt-outs and manual unsubscribes**
5. **Marketing suppression lists**

If suppression takes the audience under a recruiting-viable size: extend the lookback, broaden the seat filter, add adjacent behaviors as inclusion criteria, or escalate to research ops for guidance.
