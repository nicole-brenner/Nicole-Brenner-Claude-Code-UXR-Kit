-- ============================================================
-- Smoke test — verify data warehouse access
-- ============================================================
-- Run this first if you've never queried your data warehouse
-- from Claude Code before. Verifies that the connection works
-- and the events table is reachable.
--
-- Replace [YOUR_EVENTS_TABLE] with your actual table name.
-- ============================================================

SELECT
    MIN(event_date) AS earliest_event,
    MAX(event_date) AS latest_event,
    COUNT(*)        AS sample_row_count
FROM [YOUR_EVENTS_TABLE]
WHERE event_date >= DATEADD('day', -7, CURRENT_DATE)
  AND is_internal_user = FALSE
LIMIT 1;

-- Expected: returns 1 row with recent dates and a row count > 0.
-- If 0 rows: check your data warehouse connection and access permissions.
-- If error: check the table name in references/canonical-tables.md.
