---
name: uxr-cohort-pull
description: Build a behavioral cohort of product users from a data warehouse for UX research recruiting. Use when a researcher, designer, product analyst, or ops partner needs to pull a list of customer users matching a behavior (e.g. "find users who use [feature]", "build a cohort of [audience] who do [behavior]", "SQL query for research participants", "build a list of customers using [feature]") to hand off to a recruiting platform for screener distribution. Produces a recruiting-platform import-ready CSV (identifier column) plus a working file with stratification context. Works regardless of whether the user has import permissions. Skip for marketing/sales target lists, generic SQL questions, or analysis of already-recruited cohort responses.
---

# UXR cohort pull from a data warehouse

Builds a behavioral cohort of product users for research recruiting. Output is a recruiting-platform import-ready CSV plus a working file with stratification context for sanity-checking before handoff.

Audience: UX researchers, product designers, product analysts, ops partners, or anyone supporting research recruiting. Recruiting platform import permissions are often narrowly granted — researchers (after training) may self-serve; designers and most other roles cannot. See `references/recruiting-handoff.md` for the permission map. The skill produces the cohort artifact regardless of who does the eventual upload.

> **Setup required:** This skill is a template. Before using it, fill in the placeholders in `references/canonical-tables.md` with your data warehouse's actual table names, column names, and recruiting platform details. The SQL patterns are valid once the schema is mapped.

## When to use this skill

The data warehouse path is one of several ways to build a research cohort. Pick based on cohort complexity and access:

- **Skip this skill** if you can build the cohort in **your analytics tool's UI directly**. Many analytics platforms can sync cohorts straight to a recruiting platform via integration. Use the UI when the cohort is one or two events with no firmographic logic — it's the fastest path.
- **Use this skill** when you need to combine product behavior with **account/firmographic data** (employee size, country, paid vs. free, seat type), express **event combinations or time horizons that are awkward in the UI**, or **pre-stratify** before sending.
- **Skip this skill** for **hand-picked cohorts <75 contacts** — 1:1 outreach is appropriate in those cases, no cohort SQL needed.
- **Skip this skill** if the question is about **analyzing already-recruited responses** — wrong tool.

If this is your first time running cohort SQL on your data warehouse, run `assets/smoke-test.sql` first to verify access. If it returns 0 rows or errors, troubleshoot access before debugging cohort logic.

## Inputs to gather

Before writing SQL, confirm:

1. **Research brief / cohort definition.** Audience, behavior, target completion count.
2. **Audience type.** Sales reps? Service reps? Admins? Decision-makers? Sets the seat/role filter on the users table.
3. **Focal behavior.** What product action? Becomes the `EVENT_TYPE` filter. Verify the event name in your event schema before assuming.
4. **Existing cohort sheet, if any.** If a stakeholder shared a sample (even a suppressed-down or rejected one), match its column names so the recruiting team's downstream import is one-click.
5. **Recruiting handoff.** Who's importing — the user, research ops, marketing ops? See `references/recruiting-handoff.md` for the permission map.

### Firmographic refinement prompts (offer when the brief is vague)

When the initial cohort definition is vague, the pool will be huge, or the brief came from a non-researcher stakeholder, **offer these as optional refinements** before running the query (don't assume — let the user pick which ones matter):

- **Company size** — employee band filter on the accounts/portals table
- **Subscription tier** — free vs. paid, or specific plan tier
- **Products / hubs subscribed** — seat type columns or product-specific subscription indicators
- **Total MRR or revenue band** — stratify by account value
- **Partner relation** — some studies exclude partner-managed accounts; some oversample them
- **Lifecycle stage** — onboarding vs. established vs. renewal window
- **Account tenure** — first purchase date for new-vs-established splits
- **Geography** — country or region from the accounts table

These are especially useful for: vague briefs, huge initial pools, strategic-insight studies, or non-UXR stakeholders who haven't thought through stratification.

### Output columns to include by default

Always include in the **working file** so the recruiting team / researcher can sanity-check participants individually:

- **Account name, domain** — helps the recruiter spot recognizable accounts
- **Subscription tier, MRR** — common stratification dimensions
- **Partner relation** — flag for exclusion if needed
- **Lifecycle stage** — quick read on tenure/maturity bucket
- **Account tenure** — exact age in days or first-purchase date
- **CRM lookup URL** (if your stack has one) — click-through to account context saves recruiters one URL per row

## Workflow

### 1. Discover the event type(s)

Check your event registry or schema table to find the exact event name for the focal behavior. Many data warehouses have a separate event schema table distinct from the data table.

```sql
-- Adapt to your schema:
SELECT namespace, event_name
FROM [YOUR_EVENTS_SCHEMA_TABLE]
WHERE (namespace ILIKE '%<product-name>%' OR event_name ILIKE '%<feature-name>%')
ORDER BY namespace, event_name
```

**Filter gotcha:** use exact event name prefixes or literal strings when filtering — fuzzy matching (e.g., `ILIKE '%voice%'`) can match unintended namespaces (e.g., "Invoices Ui" contains "voice"). False positives silently inflate cohorts.

### 2. Time-horizon sanity check

For features that may have shipped recently, query `MIN(event_date)` before deciding lookback. If the feature is 4 months old, a 90-day window equals a 365-day window — and you can stop expanding.

```sql
SELECT MIN(event_date) AS first_seen, MAX(event_date) AS last_seen
FROM [YOUR_EVENTS_TABLE]
WHERE event_type = '<exact event name>'
```

### 3. Write the cohort query

Start from `assets/cohort-template.sql`. Customize the lookback, focal event, and seat/role filter. The template aggregates focal-behavior counts per user-account, filters to the target audience and to active customer/free accounts, joins country, and outputs identifiers plus context columns.

Schema details, join keys, and column definitions: `references/canonical-tables.md`.

**Default is no pre-stratification** — let the screener qualify participants. For pre-screener stratification (heavy/light/non-adopter buckets), see `references/stratification-patterns.md`. Add stratification only when the input pool is bumping your platform's import ceiling, or when the brief explicitly calls for a quota mix.

### 4. Size the pool before extracting

```sql
SELECT COUNT(*) AS pool_size FROM ( ... your cohort CTE ... ) sub;
```

Suppression typically shrinks pools dramatically. See `references/recruiting-handoff.md` for backward-chained sizing math and the hard ceilings (platform import cap, marketing compliance log thresholds, 1:1 outreach threshold).

If `pool_size` looks small for your target completion count, widen the lookback, relax the seat filter, or add adjacent events.

### 5. Extract to CSV

**From Claude Code**, use your data warehouse MCP tool with:
- A result delivery method that returns a downloadable URL rather than inline rows (avoids token limits)
- An explicit `maxRows` set well above your expected pool (default truncation is common)

Download the result, then produce **two CSVs**:

1. **`cohort_full.csv`** — working file. All columns. Use this to sanity-check distribution (country mix, employee-size split, event-volume tail) before importing.
2. **`cohort_import.csv`** — recruiting-platform import-ready. Single column titled with whatever identifier your platform requires (e.g., `Record ID`, `Contact ID`, `Email`), deduped, named per your ops team's convention.

```python
import json, csv

rows = [json.loads(l) for l in open('cohort.jsonl')]

# full working file
keys = list(rows[0].keys())
with open('cohort_full.csv', 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=keys)
    w.writeheader()
    w.writerows(rows)

# import-ready file — adapt the identifier column name
IDENTIFIER_COLUMN = 'user_id'  # replace with your platform's required column
seen = set()
with open('cohort_import.csv', 'w', newline='') as f:
    w = csv.writer(f)
    w.writerow(['Record ID'])  # replace with your platform's column header
    for r in rows:
        v = r.get(IDENTIFIER_COLUMN) or r.get(IDENTIFIER_COLUMN.upper())
        if v and v not in seen:
            seen.add(v)
            w.writerow([v])
```

**From your analytics tool's UI** (Hex, Mode, Metabase, etc.): paste the SQL, export the cell to CSV, split the import-ready file manually.

**From the data warehouse web UI**: paste, run, Download Results → CSV.

## Common pitfalls

- **Hallucinated tables.** AI tools often invent plausible-sounding schema names. The actual table names are in `references/canonical-tables.md` — verify with `INFORMATION_SCHEMA` before trusting an unfamiliar template.
- **Skipping the internal-user filter.** Forgetting `IS_INTERNAL_USER = FALSE` (or equivalent) puts your own employees in the cohort — wrong for customer research.
- **Recently-shipped features.** A 365-day lookback on a 4-month-old feature returns the same set as 120 days. Always check `MIN(event_date)`.
- **Pulling rows before sizing.** Always run a `COUNT(*)` against the cohort logic before extracting.
- **Default row truncation.** Set `maxRows` (or equivalent) explicitly when extracting via an MCP or API tool — default limits are often 1,000 rows with silent truncation.
- **Importing the wrong file.** Your recruiting platform wants the single-column identifier file, not the full working file.
- **Fuzzy event-name matching.** Use exact prefixes or literal strings in `EVENT_TYPE` filters — fuzzy matching causes adjacent-namespace false positives.

## References

- `assets/cohort-template.sql` — base template (no stratification)
- `assets/smoke-test.sql` — quick data warehouse access check
- `references/canonical-tables.md` — schema setup guide with placeholders for your tables and columns
- `references/stratification-patterns.md` — three patterns for pre-screener stratification
- `references/recruiting-handoff.md` — output format, sizing math, who imports, common shrink patterns
