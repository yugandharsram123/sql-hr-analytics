-- Reusable reporting views. Run after 01_schema.sql and 02_seed_data.sql.

CREATE OR REPLACE VIEW hr.v_employee_directory AS
SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.email,
    e.job_title,
    e.hire_date,
    e.termination_date,
    CASE
        WHEN e.termination_date IS NULL OR e.termination_date >= CURRENT_DATE
            THEN 'ACTIVE'
        ELSE 'TERMINATED'
    END AS employment_status,
    t.team_id,
    t.team_name,
    d.department_id,
    d.department_name,
    e.manager_id,
    mgr.first_name || ' ' || mgr.last_name AS manager_name
FROM hr.employees AS e
JOIN hr.teams AS t
  ON t.team_id = e.team_id
JOIN hr.departments AS d
  ON d.department_id = t.department_id
LEFT JOIN hr.employees AS mgr
  ON mgr.employee_id = e.manager_id;

CREATE OR REPLACE VIEW hr.v_current_employee_compensation AS
SELECT
    e.employee_id,
    e.employee_name,
    e.email,
    e.job_title,
    e.hire_date,
    e.team_id,
    e.team_name,
    e.department_id,
    e.department_name,
    s.annual_salary,
    s.currency_code,
    s.effective_start AS salary_effective_start
FROM hr.v_employee_directory AS e
JOIN hr.salaries AS s
  ON s.employee_id = e.employee_id
 AND s.effective_start <= CURRENT_DATE
 AND (s.effective_end IS NULL OR CURRENT_DATE < s.effective_end)
WHERE e.employment_status = 'ACTIVE';

CREATE OR REPLACE VIEW hr.v_department_headcount AS
SELECT
    d.department_id,
    d.department_name,
    COUNT(e.employee_id) AS total_employees,
    COUNT(e.employee_id) FILTER (
        WHERE e.termination_date IS NULL OR e.termination_date >= CURRENT_DATE
    ) AS active_employees,
    COUNT(e.employee_id) FILTER (
        WHERE e.termination_date < CURRENT_DATE
    ) AS former_employees
FROM hr.departments AS d
LEFT JOIN hr.teams AS t
  ON t.department_id = d.department_id
LEFT JOIN hr.employees AS e
  ON e.team_id = t.team_id
GROUP BY d.department_id, d.department_name;

CREATE OR REPLACE VIEW hr.v_monthly_attendance_summary AS
SELECT
    a.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    DATE_TRUNC('month', a.attendance_date)::date AS attendance_month,
    COUNT(*) FILTER (WHERE a.attendance_status = 'PRESENT') AS present_days,
    COUNT(*) FILTER (WHERE a.attendance_status = 'REMOTE') AS remote_days,
    COUNT(*) FILTER (WHERE a.attendance_status = 'ABSENT') AS absent_days,
    COUNT(*) FILTER (WHERE a.attendance_status = 'LEAVE') AS leave_days,
    COUNT(*) FILTER (WHERE a.attendance_status IN ('PRESENT', 'REMOTE')) AS days_attended,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE a.attendance_status IN ('PRESENT', 'REMOTE'))
        / NULLIF(COUNT(*) FILTER (WHERE a.attendance_status IN ('PRESENT', 'REMOTE', 'ABSENT')), 0),
        2
    ) AS attendance_rate_pct,
    SUM(a.hours_worked) AS total_hours_worked
FROM hr.attendance AS a
JOIN hr.employees AS e
  ON e.employee_id = a.employee_id
GROUP BY a.employee_id, e.first_name, e.last_name,
         DATE_TRUNC('month', a.attendance_date)::date;
