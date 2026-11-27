-- Q4: Calendar-year-to-date attrition by team.
-- Leavers are counted by termination date. Average headcount is the average of
-- monthly snapshots; the current month is sampled as of today.
-- Team attribution uses the team currently stored on the employee row (no transfer history).

WITH parameters AS (
    SELECT
        DATE_TRUNC('year', CURRENT_DATE)::date AS period_start,
        (CURRENT_DATE + 1)::date AS period_end_exclusive
),
month_starts AS (
    SELECT GENERATE_SERIES(
        DATE_TRUNC('month', p.period_start)::date,
        DATE_TRUNC('month', (p.period_end_exclusive - 1))::date,
        INTERVAL '1 month'
    )::date AS month_start
    FROM parameters AS p
),
month_snapshots AS (
    SELECT
        LEAST(
            (m.month_start + INTERVAL '1 month - 1 day')::date,
            p.period_end_exclusive - 1
        ) AS snapshot_date
    FROM month_starts AS m
    CROSS JOIN parameters AS p
),
team_monthly_headcount AS (
    SELECT
        t.team_id,
        t.team_name,
        d.department_name,
        m.snapshot_date,
        COUNT(e.employee_id)::numeric AS headcount
    FROM hr.teams AS t
    JOIN hr.departments AS d
      ON d.department_id = t.department_id
    CROSS JOIN month_snapshots AS m
    LEFT JOIN hr.employees AS e
      ON e.team_id = t.team_id
     AND e.hire_date <= m.snapshot_date
     AND (e.termination_date IS NULL OR e.termination_date >= m.snapshot_date)
    GROUP BY t.team_id, t.team_name, d.department_name, m.snapshot_date
),
average_team_headcount AS (
    SELECT
        team_id,
        team_name,
        department_name,
        AVG(headcount) AS average_monthly_headcount
    FROM team_monthly_headcount
    GROUP BY team_id, team_name, department_name
),
team_leavers AS (
    SELECT
        e.team_id,
        COUNT(*) AS leavers
    FROM hr.employees AS e
    CROSS JOIN parameters AS p
    WHERE e.termination_date >= p.period_start
      AND e.termination_date < p.period_end_exclusive
    GROUP BY e.team_id
)
SELECT
    h.department_name,
    h.team_name,
    COALESCE(l.leavers, 0) AS leavers_ytd,
    ROUND(h.average_monthly_headcount, 2) AS average_monthly_headcount,
    ROUND(
        100.0 * COALESCE(l.leavers, 0)
        / NULLIF(h.average_monthly_headcount, 0),
        2
    ) AS attrition_rate_pct,
    CASE
        WHEN COALESCE(l.leavers, 0) = 0 THEN 'NO LEAVERS'
        WHEN 100.0 * COALESCE(l.leavers, 0)
             / NULLIF(h.average_monthly_headcount, 0) >= 20 THEN 'HIGHER ATTRITION'
        ELSE 'ATTRITION RECORDED'
    END AS attrition_indicator
FROM average_team_headcount AS h
LEFT JOIN team_leavers AS l
  ON l.team_id = h.team_id
ORDER BY h.department_name, h.team_name;
