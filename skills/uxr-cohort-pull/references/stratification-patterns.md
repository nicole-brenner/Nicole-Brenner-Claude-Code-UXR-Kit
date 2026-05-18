# Stratification patterns

The base template (`assets/cohort-template.sql`) does not pre-stratify. Default practice is to pull a behavioral pool and let a screener qualify participants. Reach for stratification only when the screener can't do the job for you — typically:

- The input pool is bumping your recruiting platform's import ceiling and you need to sample within it before sending
- The brief explicitly calls for a quota mix (e.g., heavy adopters + skeptics + non-adopters)
- Post-suppression sizing math suggests the screener won't have enough qualified responses without pre-narrowing

For most cohorts, skip this file and move on.

If you do need stratification, pick the simplest pattern that fits.

---

## Pattern A — Did vs. Didn't (2 buckets)

**Use when:** the brief is a binary "users who did X" study and you need to over-sample non-adopters as a comparison group, or you want to deliberately mix in users who haven't done the focal behavior.

**Diff to base template:** drop the inner `JOIN focal_behavior` to a `LEFT JOIN` and add a CASE.

```sql
-- In the base template, change:
--   JOIN focal_behavior f ON ...
-- to:
--   LEFT JOIN focal_behavior f ON ...
--
-- And add to the SELECT:

CASE
    WHEN COALESCE(f.focal_events_lifetime, 0) >= 1 THEN 'did_focal'
    ELSE                                                'never_did_focal'
END AS cohort_bucket
```

Sanity-check the split with `SELECT cohort_bucket, COUNT(*) FROM (...) GROUP BY 1` before extracting.

---

## Pattern B — Intensity of focal (3 buckets)

**Use when:** the focal behavior is high-frequency and you want to differentiate users who have *adopted* it from users who *tried* it, with a separate "never" bucket for comparison.

**Diff:** add a recency check to "light" so it captures *current* triers, not users who tried it 18 months ago and churned. Tune the `>= N` threshold based on your event-volume distribution.

```sql
-- Same JOIN change as Pattern A.
-- Add to SELECT:

CASE
    WHEN COALESCE(f.focal_events_lifetime, 0) >= 5
     AND f.last_focal_date >= DATEADD('day', -60, CURRENT_DATE)              THEN 'primary'
    WHEN COALESCE(f.focal_events_lifetime, 0) BETWEEN 1 AND 4
     AND f.last_focal_date >= DATEADD('day', -90, CURRENT_DATE)              THEN 'light'
    WHEN COALESCE(f.focal_events_lifetime, 0) >= 1                           THEN 'lapsed'
    ELSE                                                                          'never_did_focal'
END AS cohort_bucket
```

**Tune the `>= 5` threshold** based on your data. Aim for ~10–25% of focal-behavior users in `primary`. If `>= 5` puts everyone there, raise it; if it puts almost no one there, lower it.

---

## Pattern C — Adjacent layers (4 buckets)

**Use when:** you have *two* adjacent product surfaces — a near-adjacent (where focal-behavior-adjacent users live) and a far-adjacent (where the broader audience lives). This is the shape that fits "user did focal feature in module X, module X sits inside product Y, broader population uses Y."

Examples of this shape:

- **AI feature in a specific workflow.** Focal: the AI action. Near-adjacent: the workflow module the AI lives in. Far-adjacent: the broader product hub containing that workflow.
- **Inbox assistant.** Focal: AI summary or reply suggestion on a ticket. Near-adjacent: Inbox / ticket workspace activity. Far-adjacent: any support product usage.
- **AI writers in editors.** Focal: "Write with AI" in a specific composer. Near-adjacent: any drafting/sending in that editor. Far-adjacent: the broader hub the editor lives in.

If you only have one adjacent surface, fall back to Pattern B — there's no honest way to define a separate "skeptic" bucket without a second adjacency layer.

**Diff:** add two adjacent CTEs (or one if your near and far overlap), `LEFT JOIN` them, and add gating on focal=0 to the relevant CASE branches so users don't double-count.

```sql
-- Add CTEs alongside focal_behavior:

near_adjacent_30d AS (
    SELECT user_id, account_id,
           COUNT(DISTINCT event_date) AS near_active_days_30d
    FROM [YOUR_EVENTS_TABLE]
    WHERE event_date >= DATEADD('day', -30, CURRENT_DATE)
      AND is_internal_user = FALSE
      AND event_type LIKE '<near_adjacent_event_pattern>'
    GROUP BY 1, 2
),

far_adjacent_30d AS (
    SELECT user_id, account_id,
           COUNT(DISTINCT event_date) AS far_active_days_30d
    FROM [YOUR_EVENTS_TABLE]
    WHERE event_date >= DATEADD('day', -30, CURRENT_DATE)
      AND is_internal_user = FALSE
      AND event_type LIKE '<far_adjacent_event_pattern>'
    GROUP BY 1, 2
)

-- LEFT JOIN both, change focal_behavior JOIN to LEFT JOIN.
-- Add to SELECT:

CASE
    WHEN COALESCE(f.focal_events_lifetime, 0) >= 5                                  THEN 'primary'
    WHEN COALESCE(f.focal_events_lifetime, 0) BETWEEN 1 AND 4                       THEN 'light'
    WHEN COALESCE(f.focal_events_lifetime, 0) = 0
     AND COALESCE(na.near_active_days_30d, 0) >= 1                                  THEN 'likely_adopter'
    WHEN COALESCE(f.focal_events_lifetime, 0) = 0
     AND COALESCE(na.near_active_days_30d, 0) = 0
     AND COALESCE(fa.far_active_days_30d, 0) >= 8                                   THEN 'skeptic'
    ELSE                                                                                'low_engagement'
END AS cohort_bucket
```

**Why the explicit `= 0` gates matter:** relying on CASE-statement order to do the gating silently breaks when the order is changed (the skeptic branch becomes unreachable). Explicit gates are more verbose but won't fail silently if someone reorders.

**Tune both thresholds** (`>= 5` for primary, `>= 8` for skeptic active-days) to your data. The `>= 8` is a stand-in for "heavy use of the far-adjacent" — adapt it to what counts as a heavy user of the broader product for your audience.

---

## Validating the bucket split

Whichever pattern you use, run this before extracting:

```sql
SELECT cohort_bucket, COUNT(*) AS n
FROM ( ... your full query as a subquery ... ) sub
GROUP BY 1
ORDER BY n DESC;
```

If a bucket is empty, the CASE order is wrong or a threshold is unreachable. If `primary` is tiny, the threshold is too high or the lookback is too short. If everything is too small, the audience filter is too tight — relax it before adding more stratification logic.
