-- Q2: Compare each active employee's annual salary with their department average.
-- A positive salary_gap means above average; a negative value means below average.

WITH department_pay AS (
    SELECT
        employee_id,
        employee_name,
        department_id,
        department_name,
        team_name,
        annual_salary,
        currency_code,
        AVG(annual_salary) OVER (PARTITION BY department_id) AS department_avg_salary
    FROM hr.v_current_employee_compensation
)
SELECT
    department_name,
    team_name,
    employee_name,
    annual_salary,
    ROUND(department_avg_salary, 2) AS department_avg_salary,
    ROUND(annual_salary - department_avg_salary, 2) AS salary_gap,
    ROUND(
        100.0 * (annual_salary - department_avg_salary)
        / NULLIF(department_avg_salary, 0),
        2
    ) AS gap_pct_of_department_avg,
    CASE
        WHEN annual_salary > department_avg_salary THEN 'ABOVE DEPARTMENT AVERAGE'
        WHEN annual_salary < department_avg_salary THEN 'BELOW DEPARTMENT AVERAGE'
        ELSE 'AT DEPARTMENT AVERAGE'
    END AS salary_position,
    currency_code
FROM department_pay
ORDER BY department_name, salary_gap DESC;
