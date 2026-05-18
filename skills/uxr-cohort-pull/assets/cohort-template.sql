-- ============================================================
-- UXR cohort template — minimum viable
-- ============================================================
-- Produces a behavioral cohort of product users for research
-- recruiting. Adapt the table names, column names, and
-- seat/role filter to match your data warehouse schema.
-- See references/canonical-tables.md for the schema setup guide.
--
-- This is the BASE template. It does NOT pre-stratify. Default
-- assumption: a screener will qualify participants downstream.
-- For pre-screener stratification (heavy / light / non-adopter),
-- see references/stratification-patterns.md.
--
-- Adapt the placeholders marked <CUSTOMIZE>:
--   1. The lookback window — set after running the time-horizon check
--   2. The focal event type(s) — exact name from your event schema
--   3. The audience seat/role filter
--
-- Workflow assumed (see SKILL.md):
--   step 1: discover event names in your event schema
--   step 2: check MIN(event_date) for the focal event before fixing lookback
--   step 3: run the COUNT(*) version of this query first to size the pool
--   step 4: only then run the full SELECT and extract to CSV
--
-- Performance:
--   - Partition on event_date — always range-filter
--   - Use exact event prefixes in filters to avoid adjacent-namespace matches
-- ============================================================

WITH focal_behavior AS (
    SELECT
        user_id,
        account_id,
        SUM(event_count)                                                                    AS focal_events_lifetime,
        SUM(CASE WHEN event_date >= DATEADD('day', -90, CURRENT_DATE) THEN event_count ELSE 0 END) AS focal_events_90d,
        SUM(CASE WHEN event_date >= DATEADD('day', -30, CURRENT_DATE) THEN event_count ELSE 0 END) AS focal_events_30d,
        MIN(event_date)                                                                     AS first_focal_date,
        MAX(event_date)                                                                     AS last_focal_date,
        COUNT(DISTINCT event_date)                                                          AS focal_active_days_lifetime
    FROM [YOUR_EVENTS_TABLE]                                                                -- <CUSTOMIZE: your table name>
    WHERE event_date >= '<CUSTOMIZE 1: lookback_start>'                                     -- e.g. '2024-11-01' or DATEADD('day', -180, CURRENT_DATE)
      AND is_internal_user = FALSE                                                          -- <CUSTOMIZE: your internal-user filter>
      AND event_type = '<CUSTOMIZE 2: exact_focal_event_name>'                             -- exact event name from your schema
    GROUP BY 1, 2
),

audience_users AS (
    -- <CUSTOMIZE 3>: tune seat/role flags to the audience.
    --   Sales reps:    has_sales_seat = TRUE
    --   Service reps:  has_service_seat = TRUE
    --   Admins:        is_admin = TRUE
    --   Any user:      no seat filter (rare for research)
    SELECT
        user_id,
        account_id,
        recruiting_identifier,                                                              -- <CUSTOMIZE: the column your recruiting platform imports>
        seat_type,                                                                          -- <CUSTOMIZE: relevant seat/role columns>
        is_admin,
        region
    FROM [YOUR_USERS_TABLE]                                                                 -- <CUSTOMIZE: your users table>
    WHERE is_current = TRUE
      AND seat_type IN ('<CUSTOMIZE 3: your audience seat values>')                        -- <CUSTOMIZE 3>
      -- Add exclusions here (partner seats, view-only seats, etc.)
),

customer_accounts AS (
    SELECT
        account_id,
        account_name,
        employee_size,
        subscription_tier,
        lifecycle_stage,
        first_purchase_date,
        company_id                                                                          -- join key to company/firmographics table
    FROM [YOUR_ACCOUNTS_TABLE]                                                             -- <CUSTOMIZE: your accounts table>
    WHERE is_current = TRUE
      AND account_type IN ('Customer', 'Free')                                             -- <CUSTOMIZE: your active account type values>
      AND COALESCE(is_inactive, FALSE) = FALSE
),

account_country AS (
    SELECT company_id, country
    FROM [YOUR_COMPANY_TABLE]                                                              -- <CUSTOMIZE: your company/firmographics table, if separate>
    WHERE is_current = TRUE
)

SELECT
    -- Composite identifier (useful as a primary key in the working file)
    u.user_id || '-' || u.account_id                                                       AS user_account_id,

    -- Recruiting identifier — this is what your platform imports
    u.recruiting_identifier,

    -- Identifiers
    u.user_id,
    u.account_id,

    -- Account context for sanity-checking
    a.account_name,
    a.employee_size,
    a.subscription_tier,
    a.lifecycle_stage,
    a.first_purchase_date,
    u.region,
    ac.country,

    -- Seat context
    u.seat_type,
    u.is_admin,

    -- Behavior measurement
    f.focal_events_lifetime,
    f.focal_events_90d,
    f.focal_events_30d,
    f.focal_active_days_lifetime,
    f.first_focal_date,
    f.last_focal_date

FROM      audience_users    u
JOIN      customer_accounts a  ON a.account_id  = u.account_id
LEFT JOIN account_country   ac ON ac.company_id = a.company_id
JOIN      focal_behavior    f  ON f.user_id     = u.user_id
                               AND f.account_id  = u.account_id

ORDER BY f.focal_events_lifetime DESC NULLS LAST;

-- ============================================================
-- SIZING QUERY — run this FIRST to confirm input pool size
-- ============================================================
-- Replace the final SELECT with:
--
-- SELECT COUNT(*) AS pool_size
-- FROM ( ... the entire query above as a subquery ... ) sub;
--
-- Suppression typically shrinks the pool dramatically (opt-out periods,
-- country restrictions, partner exclusions, etc. — see
-- references/recruiting-handoff.md). If pool_size looks small for
-- your target completion count, widen the lookback, relax the seat
-- filter, or add adjacent events.
-- ============================================================
