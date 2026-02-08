-- Business KPI Queries — Urban.ai
-- Used by: dashboards/business-kpis.json (PostgreSQL data source)
-- Target: Neon Postgres read replica
-- Reference: System-Monitor-Architecture.md §3.4
--
-- These queries run on a schedule (not real-time) to minimize production load.
-- Each query is labeled with its recommended refresh interval.

-- ==========================================================================
-- 1. Active Societies (refresh: 5 min)
-- ==========================================================================
SELECT COUNT(*) AS active_societies
FROM societies
WHERE deleted_at IS NULL;

-- ==========================================================================
-- 2. Total Units Managed (refresh: 5 min)
-- ==========================================================================
SELECT COUNT(*) AS total_units
FROM units
WHERE deleted_at IS NULL;

-- ==========================================================================
-- 3. Monthly Revenue — Current Month (refresh: 15 min)
-- ==========================================================================
SELECT
  COALESCE(SUM(amount), 0) AS monthly_revenue
FROM payments
WHERE status = 'captured'
  AND created_at >= date_trunc('month', CURRENT_DATE)
  AND created_at < date_trunc('month', CURRENT_DATE) + INTERVAL '1 month';

-- ==========================================================================
-- 4. Outstanding Dues — Total Unpaid (refresh: 15 min)
-- ==========================================================================
SELECT
  COALESCE(SUM(balance_due), 0) AS outstanding_dues
FROM invoices
WHERE status IN ('sent', 'partially_paid', 'overdue')
  AND deleted_at IS NULL;

-- ==========================================================================
-- 5. Payment Collection Rate (refresh: 5 min)
-- ==========================================================================
SELECT
  CASE
    WHEN SUM(total_amount) = 0 THEN 0
    ELSE ROUND(SUM(amount_paid)::numeric / SUM(total_amount)::numeric * 100, 1)
  END AS collection_rate_pct
FROM invoices
WHERE billing_period_start >= date_trunc('month', CURRENT_DATE)
  AND deleted_at IS NULL;

-- ==========================================================================
-- 6. Helpdesk SLA Compliance (refresh: 15 min)
-- Percentage of tickets resolved within the SLA window defined by their category
-- ==========================================================================
SELECT
  CASE
    WHEN COUNT(*) = 0 THEN 100.0
    ELSE ROUND(
      COUNT(*) FILTER (
        WHERE t.resolved_at IS NOT NULL
          AND t.resolved_at <= t.created_at + (tc.sla_hours * INTERVAL '1 hour')
      )::numeric / COUNT(*)::numeric * 100,
      1
    )
  END AS sla_compliance_pct
FROM tickets t
JOIN ticket_categories tc ON tc.id = t.category_id
WHERE t.created_at >= CURRENT_DATE - INTERVAL '30 days'
  AND t.status IN ('resolved', 'closed');

-- ==========================================================================
-- 7. Active Visitors Today (refresh: 1 min)
-- ==========================================================================
SELECT COUNT(*) AS active_visitors
FROM visitors
WHERE status = 'checked_in'
  AND check_in_at >= CURRENT_DATE;

-- ==========================================================================
-- 8. DAU — Daily Active Users (refresh: 15 min)
-- Users who have authenticated (have a refresh token) in the last 24 hours
-- ==========================================================================
SELECT COUNT(DISTINCT user_id) AS dau
FROM refresh_tokens
WHERE created_at >= CURRENT_DATE;

-- ==========================================================================
-- 9. WAU — Weekly Active Users (refresh: 15 min)
-- ==========================================================================
SELECT COUNT(DISTINCT user_id) AS wau
FROM refresh_tokens
WHERE created_at >= CURRENT_DATE - INTERVAL '7 days';

-- ==========================================================================
-- 10. MAU — Monthly Active Users (refresh: 15 min)
-- ==========================================================================
SELECT COUNT(DISTINCT user_id) AS mau
FROM refresh_tokens
WHERE created_at >= CURRENT_DATE - INTERVAL '30 days';

-- ==========================================================================
-- 11. Top Societies by Activity (refresh: 15 min)
-- Most active societies by login count in the last 7 days
-- ==========================================================================
SELECT
  s.name AS society_name,
  COUNT(DISTINCT rt.user_id) AS active_users,
  COUNT(rt.id) AS login_count
FROM refresh_tokens rt
JOIN society_memberships sm ON sm.user_id = rt.user_id
JOIN societies s ON s.id = sm.society_id
WHERE rt.created_at >= CURRENT_DATE - INTERVAL '7 days'
GROUP BY s.id, s.name
ORDER BY active_users DESC
LIMIT 10;
