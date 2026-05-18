# Canonical tables for UXR cohort pulls — setup guide

This file is a **template**. Fill in your actual data warehouse table names, column names, and schema details before using the skill. The SQL patterns and join logic are valid once the schema is mapped.

---

## Setup checklist

Before running cohort SQL, answer these questions and update the sections below:

1. **What is the table that stores product usage events?** (usually one row per user-day, per event type)
2. **What is the column name for "event type" in that table?** Is it namespaced? What's the format?
3. **Is there a separate event schema/registry table** for discovering event names?
4. **What is the table for user/seat data?** (who has what permissions or seat types)
5. **What is the table for account/company data?** (employee size, subscription tier, country)
6. **What identifier does your recruiting platform require?** (VID, Contact ID, Email, etc.)
7. **How do you filter out internal employees?** (a boolean column? an email domain list? a separate table?)

---

## [YOUR_EVENTS_TABLE]

Replace with your product event rollup table. Common examples: `analytics.amplitude_user_daily_rollup`, `dbt.product_events`, `warehouse.user_event_counts`.

Suggested grain: **user + day + event type** with `event_count` aggregated. This allows efficient lookback windows without row-per-event explosion.

### Key columns to map

| Placeholder | Your column name | Notes |
|---|---|---|
| `event_date` | ??? | Partitioned date column — always range-filter |
| `event_type` | ??? | The event name / type string. Note format (e.g., namespaced `[Namespace] Event Name`, snake_case, etc.) |
| `user_id` | ??? | Your user identifier |
| `account_id` | ??? | Your account/portal/company identifier |
| `is_internal_user` | ??? | Boolean or equivalent — filter FALSE for customer research |
| `event_count` | ??? | How many times this event occurred on this day |

### Default filters

```sql
-- Adapt to your column names:
WHERE event_date >= DATEADD('day', -<lookback_days>, CURRENT_DATE)
  AND is_internal_user = FALSE
  AND event_type LIKE '<your event prefix pattern>'
```

### Discovering event names

If you have a separate event registry:

```sql
-- Adapt to your schema:
SELECT namespace, event_name
FROM [YOUR_EVENTS_SCHEMA_TABLE]
WHERE (namespace ILIKE '%<product-name>%' OR event_name ILIKE '%<feature-name>%')
ORDER BY namespace, event_name
```

Or look at what's actually flowing through the data table:

```sql
SELECT event_type, SUM(event_count) AS total_events
FROM [YOUR_EVENTS_TABLE]
WHERE event_date >= DATEADD('day', -7, CURRENT_DATE)
  AND is_internal_user = FALSE
  AND event_type ILIKE '<partial name>%'
GROUP BY 1
ORDER BY total_events DESC
```

---

## [YOUR_USERS_TABLE]

Replace with your user/membership table. Common examples: `warehouse.users`, `dbt.portal_users`, `analytics.user_seats`.

Grain: one row per user (or user + account, if users can belong to multiple accounts).

### Key columns to map

| Placeholder | Your column name | Notes |
|---|---|---|
| `user_id` | ??? | Joins to events table |
| `account_id` | ??? | Account/portal this user belongs to |
| `identifier` | ??? | The column your recruiting platform imports (VID, contact_id, email, etc.) |
| `seat_type` | ??? | Role or product seat — used to target specific audiences |
| `is_admin` | ??? | Admin vs. IC — useful for stratification |
| `is_current` | ??? | Active record — always filter TRUE |

### Default filters

```sql
-- Adapt to your column names:
WHERE is_current = TRUE
  AND seat_type IN (<your audience's seat values>)   -- e.g. 'sales_seat', 'service_seat'
  -- Exclude partner seats, view-only seats, etc. if applicable
```

---

## [YOUR_ACCOUNTS_TABLE]

Replace with your account/company/portal table. Common examples: `warehouse.accounts`, `dbt.portals`, `analytics.companies`.

### Key columns to map

| Placeholder | Your column name | Notes |
|---|---|---|
| `account_id` | ??? | Join key to users and events |
| `company_id` | ??? | Join key to company details if separate |
| `account_name` | ??? | Human-readable name for sanity-checking |
| `domain` | ??? | Web domain |
| `account_type` | ??? | Customer / free / internal / partner |
| `is_customer_or_free` | ??? | Boolean for typical research audience |
| `is_inactive` | ??? | Exclude from research |
| `employee_size` | ??? | Bucketed company size |
| `subscription_tier` | ??? | Free / Starter / Pro / Enterprise or equivalent |
| `total_mrr` | ??? | Revenue for band stratification |
| `lifecycle_stage` | ??? | Onboarding / Year 1 / Year 2+ / Renewal |
| `first_purchase_date` | ??? | Tenure |
| `country` | ??? | May live in a separate company table |
| `is_current` | ??? | Always filter TRUE |

### Default filters

```sql
-- Adapt to your column names:
WHERE is_current = TRUE
  AND account_type IN ('Customer', 'Free')   -- adapt to your values
  AND COALESCE(is_inactive, FALSE) = FALSE
```

---

## [YOUR_COMPANY_TABLE] (if separate from accounts)

Some warehouses split account metadata (subscription info) from company metadata (firmographics like country, industry). If yours does, add the join key and columns here.

---

## Identity-mapping cheat sheet

Fill this in for your stack:

| Identifier | Where it lives | What it joins to |
|---|---|---|
| `user_id` | Events table | Users table |
| `account_id` | Events, Users, Accounts tables | Account metadata |
| `[recruiting platform identifier]` | Users table | Required for import |

---

## When to extend beyond these tables

- **Feature-configuration cohorts**: If the behavior is "has configured X" rather than "has done Y event", you may need CRM property tables instead of event rollups.
- **Churn / health research**: Health score, engagement score, or limit-usage tables if your stack has them.
- **Restricted data**: Some columns (certain CRM fields, external IDs) may require additional data access permissions — check with your data team.
