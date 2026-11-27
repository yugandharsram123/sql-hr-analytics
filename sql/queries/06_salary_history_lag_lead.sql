-- Q6: Salary progression for every employee.
-- LAG compares a salary with the previous effective record; LEAD previews the next one.
-- ROW_NUMBER identifies the chronological salary record for each employee.

WITH salary_timeline AS (
    SELECT
        e.employee_id,
        e.first_name || ' ' || e.last_name AS employee_name,
        d.department_name,
        s.annual_salary,
        s.currency_code,
        s.effective_start,
        s.effective_end,
        ROW_NUMBER() OVER (
            PARTITION BY e.employee_id
            ORDER BY s.effective_start
        ) AS salary_record_number,
        LAG(s.annual_salary) OVER (
            PARTITION BY e.employee_id
            ORDER BY s.effective_start
        ) AS previous_salary,
        LEAD(s.annual_salary) OVER (
            PARTITION BY e.employee_id
            ORDER BY s.effective_start
        ) AS next_salary
    FROM hr.salaries AS s
    JOIN hr.employees AS e
      ON e.employee_id = s.employee_id
    JOIN hr.teams AS t
      ON t.team_id = e.team_id
    JOIN hr.departments AS d
      ON d.department_id = t.department_id
)
SELECT
    department_name,
    employee_name,
    salary_record_number,
    effective_start,
    effective_end,
    annual_salary,
    previous_salary,
    annual_salary - previous_salary AS change_from_previous,
    next_salary,
    currency_code
FROM salary_timeline
ORDER BY department_name, employee_name, effective_start;
