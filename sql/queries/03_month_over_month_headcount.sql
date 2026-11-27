-- Q3: Department-level month-end headcount and month-over-month movement.
-- The current month uses CURRENT_DATE as its snapshot date; prior months use month-end.

WITH month_starts AS (
    SELECT generate_series(
        DATE_TRUNC('month', CURRENT_DATE) - INTERVAL '11 months',
        DATE_TRUNC('month', CURRENT_DATE),
        INTERVAL '1 month'
    )::date AS month_start
),
month_snapshots AS (
    SELECT
        month_start,
        LEAST(
            (month_start + INTERVAL '1 month - 1 day')::date,
            CURRENT_DATE
        ) AS snapshot_date
    FROM month_starts
),
department_monthly_headcount AS (
    SELECT
        d.department_id,
        d.department_name,
        m.month_start,
        m.snapshot_date,
        COUNT(e.employee_id) AS headcount
    FROM hr.departments AS d
    CROSS JOIN month_snapshots AS m
    LEFT JOIN hr.teams AS t
      ON t.department_id = d.department_id
    LEFT JOIN hr.employees AS e
      ON e.team_id = t.team_id
     AND e.hire_date <= m.snapshot_date
     AND (e.termination_date IS NULL OR e.termination_date >= m.snapshot_date)
    GROUP BY d.department_id, d.department_name, m.month_start, m.snapshot_date
),
with_previous_month AS (
    SELECT
        department_name,
        month_start,
        snapshot_date,
        headcount,
        LAG(headcount) OVER (
            PARTITION BY department_name
            ORDER BY month_start
        ) AS previous_month_headcount
    FROM department_monthly_headcount
)
SELECT
    department_name,
    month_start,
    snapshot_date,
    headcount,
    previous_month_headcount,
    headcount - previous_month_headcount AS mom_headcount_change,
    ROUND(
        100.0 * (headcount - previous_month_headcount)
        / NULLIF(previous_month_headcount, 0),
        2
    ) AS mom_change_pct
FROM with_previous_month
ORDER BY department_name, month_start;
